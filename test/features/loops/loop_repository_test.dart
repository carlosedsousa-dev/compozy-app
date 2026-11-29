import 'dart:convert';
import 'dart:typed_data';

import 'package:compozy_app/core/network/compozy_api_client.dart';
import 'package:compozy_app/features/loops/data/loop_repository_impl.dart';
import 'package:compozy_app/features/loops/data/models/loop_dto.dart';
import 'package:compozy_app/features/loops/data/sources/loop_remote_data_source.dart';
import 'package:compozy_app/features/loops/domain/loop_definition.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

ResponseBody _jsonBody(Object body, {int status = 200}) {
  return ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

DioException _badResponse(
  RequestOptions options,
  int status,
  Object body,
) {
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response(
      requestOptions: options,
      statusCode: status,
      data: body,
    ),
  );
}

/// Adapter that answers requests through [responder] and records every
/// [RequestOptions] so tests can assert the exact URLs and body payloads.
class _RecordingHttpClientAdapter implements HttpClientAdapter {
  _RecordingHttpClientAdapter(this.responder);

  final ResponseBody Function(RequestOptions options) responder;
  final List<RequestOptions> requests = [];

  List<String> get paths => requests.map((request) => request.path).toList();

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return responder(options);
  }

  @override
  void close({bool force = false}) {}
}

/// Simple adapter returning one fixed response for every request.
class _MockHttpClientAdapter implements HttpClientAdapter {
  final int statusCode;
  final String responseBody;
  RequestOptions? lastRequestOptions;

  _MockHttpClientAdapter({
    this.statusCode = 200,
    this.responseBody = '{}',
  });

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastRequestOptions = options;

    dynamic decodeBody(String body) {
      try {
        return body.isNotEmpty ? jsonDecode(body) : null;
      } catch (_) {
        return body;
      }
    }

    if (statusCode >= 400) {
      throw _badResponse(options, statusCode, decodeBody(responseBody));
    }

    return ResponseBody.fromString(
      responseBody,
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

CompozyApiClient _clientWith(HttpClientAdapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'http://localhost:2123'))
    ..httpClientAdapter = adapter;
  return CompozyApiClient(dio: dio);
}

Map<String, dynamic> _catalogEntry({
  String name = 'council',
  String? workspaceId,
}) {
  return {
    'name': name,
    'version': 0,
    'description': 'Three independent seats analyze one question',
    'source': {'kind': 'user', 'layer': 'profile'},
    'catalog': {
      'category': 'Engineering',
      'keywords': ['council', 'decision'],
      'use_when': 'You face a critical decision',
    },
    'inputs': {
      'topic': {'type': 'string', 'required': true},
      'question': {'type': 'string', 'required': true},
    },
    'start': [
      {'kind': 'manual'},
      {'kind': 'http'},
    ],
    'contract': {
      'goal': 'Synthesize a single verdict',
      'definition_of_done': 'Three seats returned positions',
      'terminal_states': ['done', 'failed', 'exhausted', 'stalled'],
      'iteration_cap': 3,
      'on_exhausted': 'halt',
    },
    'aggregate_30d': {'runs': 4, 'succeeded': 3, 'failed': 1},
    'success_rate_30d': 0.75,
    'last_run': {
      'id': 'run-9',
      'status': 'exhausted',
      'created_at': '2026-11-20T10:00:00Z',
    },
    'workspace_id': ?workspaceId,
  };
}

void main() {
  group('LoopRepository and RemoteDataSource', () {
    // UT-012 (happy): getLoops parses the 0.8.0 catalog shape.
    test('testGetLoops parses tolerance fields from the 0.8.0 payload', () async {
      final adapter = _RecordingHttpClientAdapter(
        (options) => _jsonBody({
          'entries': [
            _catalogEntry(workspaceId: 'ws-catalog'),
            {
              'name': 'deliver-phases',
              'description': 'Implement all phases in order',
              'category': 'Automation',
              'inputs': {
                'slug': {'type': 'string', 'required': true},
              },
              'contract': {
                'goal': 'Implement phases in order',
                'definition_of_done': 'All phases completed',
              },
            },
          ],
        }),
      );

      final repository = LoopRepositoryImpl(
        remoteDataSource: LoopRemoteDataSourceImpl(apiClient: _clientWith(adapter)),
      );

      final loops = await repository.getLoops();

      expect(loops, hasLength(2));

      final first = loops[0];
      expect(first.name, equals('council'));
      expect(first.description,
          equals('Three independent seats analyze one question'));
      expect(first.category, equals('Engineering'));
      expect(first.categoryDisplay, equals('Engineering'));
      expect(first.goal, equals('Synthesize a single verdict'));
      expect(first.definitionOfDone, equals('Three seats returned positions'));
      expect(first.inputs, containsPair('topic', {'type': 'string', 'required': true}));
      expect(first.source, equals('user'));
      expect(first.lastRunId, equals('run-9'));
      expect(first.lastRunStatus, equals('exhausted'));
      expect(first.lastRunAt, equals(DateTime.utc(2026, 11, 20, 10)));
      expect(first.successRate30d, equals(0.75));
      expect(first.workspaceId, equals('ws-catalog'));
      expect(first.iterationCap, equals(3));
      expect(first.onExhausted, equals('halt'));

      final second = loops[1];
      expect(second.name, equals('deliver-phases'));
      expect(second.category, equals('Automation'));
      expect(second.source, isNull);
      expect(second.lastRunId, isNull);
      expect(second.lastRunStatus, isNull);
      expect(second.successRate30d, isNull);
      expect(second.workspaceId, isNull);
      expect(second.iterationCap, isNull);
      expect(second.onExhausted, isNull);

      // Catalog requests must stay on the working all-workspaces endpoint and
      // must not need workspace resolution.
      expect(adapter.paths, equals(['/api/loops']));
      expect(
        adapter.requests.single.queryParameters,
        containsPair('all_workspaces', 'true'),
      );
    });

    // UT-013 (happy): getLoopDetails targets the workspace-scoped URL.
    test('testGetLoopDetails hits the workspace-scoped endpoint', () async {
      final adapter = _RecordingHttpClientAdapter((options) {
        if (options.path == '/api/workspaces/ws-test/loops/implement-tasks') {
          return _jsonBody({
            'loop': {
              'name': 'implement-tasks',
              'version': 0,
              'description': 'Implement pending CompozyOS task files',
              'source': 'user',
              'catalog': {'category': 'Engineering'},
              'definition': {
                'apiVersion': 'compozy.loop/v1',
                'inputs': {
                  'slug': {'type': 'string', 'required': true},
                  'auto_commit': {'type': 'boolean', 'default': false},
                },
                'contract': {
                  'goal': 'Implement every authored task under .compozy/tasks',
                  'definition_of_done':
                      'Every loaded task completed implementation and verification',
                  'terminal_states': ['done', 'blocked', 'failed'],
                  'iteration_cap': 50,
                  'on_exhausted': 'halt',
                },
              },
            },
          });
        }
        throw _badResponse(options, 404, {'error': 'Not found'});
      });

      final repository = LoopRepositoryImpl(
        remoteDataSource: LoopRemoteDataSourceImpl(
          apiClient: _clientWith(adapter),
          activeWorkspaceId: () => 'ws-test',
        ),
      );

      final loopDetails = await repository.getLoopDetails('implement-tasks');

      expect(adapter.paths,
          equals(['/api/workspaces/ws-test/loops/implement-tasks']));
      expect(loopDetails.name, equals('implement-tasks'));
      expect(loopDetails.category, equals('Engineering'));
      expect(loopDetails.source, equals('user'));
      expect(loopDetails.contract['goal'],
          equals('Implement every authored task under .compozy/tasks'));
      expect(
        loopDetails.definitionOfDone,
        equals('Every loaded task completed implementation and verification'),
      );
      expect(loopDetails.inputs['slug'], equals({'type': 'string', 'required': true}));
      expect(loopDetails.iterationCap, equals(50));
      expect(loopDetails.onExhausted, equals('halt'));
    });

    // UT-014 (boundary): empty catalog.
    test('testEmptyLoops', () async {
      final adapter = _MockHttpClientAdapter(
        statusCode: 200,
        responseBody: jsonEncode({'entries': []}),
      );

      final repository = LoopRepositoryImpl(
        remoteDataSource: LoopRemoteDataSourceImpl(apiClient: _clientWith(adapter)),
      );

      expect(await repository.getLoops(), isEmpty);
    });

    test('getLoopDetails surfaces LoopNotFoundException on 404 without a catalog fallback',
        () async {
      final adapter = _RecordingHttpClientAdapter((options) {
        if (options.path == '/api/loops') {
          // The old implementation silently fell back to this catalog.
          return _jsonBody({'entries': [_catalogEntry()]});
        }
        throw _badResponse(options, 404, {'error': 'loop_not_found'});
      });

      final dataSource = LoopRemoteDataSourceImpl(
        apiClient: _clientWith(adapter),
        activeWorkspaceId: () => 'ws-test',
      );
      final repository = LoopRepositoryImpl(remoteDataSource: dataSource);

      await expectLater(
        repository.getLoopDetails('missing-loop'),
        throwsA(
          isA<LoopNotFoundException>().having(
            (error) => error.name,
            'name',
            'missing-loop',
          ),
        ),
      );

      // Only the workspace-scoped detail request may be fired; the catalog is
      // never consulted as a fallback.
      expect(adapter.paths,
          equals(['/api/workspaces/ws-test/loops/missing-loop']));
    });

    test('runLoop posts to the workspace-scoped URL from Settings', () async {
      final adapter = _RecordingHttpClientAdapter((options) {
        if (options.path ==
            '/api/workspaces/ws-test/loops/implement-tasks/run') {
          return _jsonBody({
            'run': {
              'id': 'run-xyz-777',
              'status': 'queued',
              'loop_name': 'implement-tasks',
              'contract': {'iteration_cap': 50, 'on_exhausted': 'halt'},
            },
          });
        }
        throw _badResponse(options, 404, {'error': 'Not found'});
      });

      final repository = LoopRepositoryImpl(
        remoteDataSource: LoopRemoteDataSourceImpl(
          apiClient: _clientWith(adapter),
          activeWorkspaceId: () => 'ws-test',
        ),
      );

      final result = await repository.runLoop(
        'implement-tasks',
        inputs: {'slug': 'compozy-app-v2', 'auto_commit': true},
      );

      expect(adapter.paths,
          equals(['/api/workspaces/ws-test/loops/implement-tasks/run']));
      expect(adapter.requests.single.method, equals('POST'));

      final sentBody = Map<String, dynamic>.from(
        adapter.requests.single.data as Map,
      );
      expect(sentBody.containsKey('name'), isFalse,
          reason: 'the loop name travels in the path, not the body');
      expect(sentBody.containsKey('loop_name'), isFalse);
      expect(sentBody['inputs'], equals({
        'slug': 'compozy-app-v2',
        'auto_commit': true,
      }));

      expect(result.runId, equals('run-xyz-777'));
      expect(result.status, equals('queued'));
      expect(result.loopName, equals('implement-tasks'));
      expect(result.iterationCap, equals(50));
      expect(result.onExhausted, equals('halt'));
    });

    test('runLoop omits inputs when the submitted set is empty', () async {
      final adapter = _RecordingHttpClientAdapter(
        (options) => _jsonBody({'run': {'id': 'run-1', 'status': 'queued'}}),
      );

      final dataSource = LoopRemoteDataSourceImpl(
        apiClient: _clientWith(adapter),
        activeWorkspaceId: () => 'ws-test',
      );

      await dataSource.runLoop('quick-verify');

      final sentBody = Map<String, dynamic>.from(
        adapter.requests.single.data as Map,
      );
      expect(sentBody.containsKey('inputs'), isFalse);
      expect(adapter.requests.single.path,
          equals('/api/workspaces/ws-test/loops/quick-verify/run'));
    });

    test('runLoop resolves the only workspace when Settings has no workspace id',
        () async {
      final adapter = _RecordingHttpClientAdapter((options) {
        if (options.path == '/api/workspaces') {
          return _jsonBody({
            'workspaces': [
              {
                'id': 'ws-only',
                'name': 'compozy-app',
                'root_dir': '/repo',
              },
            ],
          });
        }
        return _jsonBody({'run': {'id': 'run-1', 'status': 'queued'}});
      });

      final repository = LoopRepositoryImpl(
        remoteDataSource: LoopRemoteDataSourceImpl(apiClient: _clientWith(adapter)),
      );

      final result = await repository.runLoop('council', inputs: {'topic': 'x'});

      expect(result.runId, equals('run-1'));
      expect(adapter.paths, equals([
        '/api/workspaces',
        '/api/workspaces/ws-only/loops/council/run',
      ]));
    });

    test('runLoop throws the typed unresolved-workspace error with several workspaces',
        () async {
      final adapter = _RecordingHttpClientAdapter((options) {
        if (options.path == '/api/workspaces') {
          return _jsonBody({
            'workspaces': [
              {'id': 'ws-a'},
              {'id': 'ws-b'},
              {'id': 'ws-c'},
            ],
          });
        }
        return _jsonBody({'run': {'id': 'should-not-happen', 'status': 'queued'}});
      });

      final repository = LoopRepositoryImpl(
        remoteDataSource: LoopRemoteDataSourceImpl(apiClient: _clientWith(adapter)),
      );

      await expectLater(
        repository.runLoop('council'),
        throwsA(
          isA<LoopWorkspaceUnresolvedException>()
              .having((error) => error.availableWorkspaces, 'workspaces', 3)
              .having(
                (error) => error.toString(),
                'message',
                contains('Settings'),
              ),
        ),
      );

      // No loop-scoped request is fired that would 404.
      expect(adapter.paths, equals(['/api/workspaces']));
    });

    test('getLoopDetails throws the typed error with zero workspaces and fires no detail request',
        () async {
      final adapter = _RecordingHttpClientAdapter((options) {
        if (options.path == '/api/workspaces') {
          return _jsonBody({'workspaces': []});
        }
        return _jsonBody({'loop': {'name': 'council'}});
      });

      final dataSource = LoopRemoteDataSourceImpl(apiClient: _clientWith(adapter));

      await expectLater(
        dataSource.getLoopDetails('council'),
        throwsA(isA<LoopWorkspaceUnresolvedException>()),
      );
      expect(adapter.paths, equals(['/api/workspaces']));
    });

    test('an explicit workspace id bypasses settings and workspace listing', () async {
      final adapter = _RecordingHttpClientAdapter(
        (options) => _jsonBody({'run': {'id': 'run-explicit', 'status': 'queued'}}),
      );

      final dataSource = LoopRemoteDataSourceImpl(apiClient: _clientWith(adapter));

      await dataSource.runLoop('council', workspaceId: 'ws-explicit');

      expect(adapter.paths,
          equals(['/api/workspaces/ws-explicit/loops/council/run']));
    });

    test('Riverpod providers resolve correctly from container', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final remoteSource = container.read(loopRemoteDataSourceProvider);
      final repo = container.read(loopRepositoryProvider);

      expect(remoteSource, isNotNull);
      expect(repo, isNotNull);
      expect(repo, isA<LoopRepositoryImpl>());
    });

    test('LoopDefinition domain model copyWith, equality and toString', () {
      final loop1 = LoopDefinition(
        name: 'loop-a',
        description: 'First loop',
        category: 'Test',
        contract: {'goal': 'Goal A', 'iteration_cap': 4, 'on_exhausted': 'halt'},
        inputs: {'param': 'val'},
        source: 'user',
        lastRunId: 'run-a',
        lastRunStatus: 'stalled',
        lastRunAt: DateTime.utc(2026, 11, 1),
        successRate30d: 0.5,
      );

      final loop2 = loop1.copyWith(description: 'Updated description');
      expect(loop2.description, equals('Updated description'));
      expect(loop2.name, equals('loop-a'));
      expect(loop1 == loop1, isTrue);
      expect(loop1 == loop2, isFalse);
      expect(loop1.hashCode, isNotNull);
      expect(loop1.toString(), contains('loop-a'));
      expect(loop1.categoryDisplay, equals('Test'));
      expect(loop1.iterationCap, equals(4));
      expect(loop1.onExhausted, equals('halt'));

      const loopNoCategory = LoopDefinition(
        name: 'loop-b',
        description: 'No category loop',
      );
      expect(loopNoCategory.category, isNull);
      expect(loopNoCategory.categoryDisplay, equals('General'));
      expect(loopNoCategory.goal, isEmpty);
      expect(loopNoCategory.definitionOfDone, isEmpty);
      expect(loopNoCategory.iterationCap, isNull);
      expect(loopNoCategory.onExhausted, isNull);
    });

    test('LoopDto handles fromJson, toJson and safe defaults', () {
      final dto = LoopDto.fromJson({
        'name': 'custom-loop',
        'description': 'Custom description',
        'catalog': {'category': 'Custom Cat'},
        'contract': {'definitionOfDone': 'Done criterion'},
        'inputs': {'key': 'val'},
      });

      expect(dto.name, equals('custom-loop'));
      expect(dto.description, equals('Custom description'));
      expect(dto.category, equals('Custom Cat'));
      expect(dto.contract, containsPair('definitionOfDone', 'Done criterion'));
      expect(dto.inputs, containsPair('key', 'val'));
      expect(dto.source, isNull);
      expect(dto.lastRun, isNull);
      expect(dto.successRate30d, isNull);
      expect(dto.aggregate30d, isNull);
      expect(dto.workspaceId, isNull);

      final json = dto.toJson();
      expect(json['name'], equals('custom-loop'));
      expect(json['category'], equals('Custom Cat'));

      final domain = dto.toDomain();
      expect(domain.name, equals('custom-loop'));
      expect(domain.definitionOfDone, equals('Done criterion'));

      // Malformed / minimal DTO
      final minimalDto = LoopDto.fromJson({});
      expect(minimalDto.name, equals('Unnamed Loop'));
      expect(minimalDto.description, isEmpty);
      expect(minimalDto.category, isNull);
      expect(minimalDto.contract, isEmpty);
      expect(minimalDto.inputs, isEmpty);
    });

    test('LoopDto tolerates 0.8.0 catalog and detail shapes', () {
      final catalogDto = LoopDto.fromJson(_catalogEntry(
        workspaceId: 'ws-dto',
      ));

      expect(catalogDto.source, equals('user'));
      expect(catalogDto.lastRun?.id, equals('run-9'));
      expect(catalogDto.lastRun?.status, equals('exhausted'));
      expect(catalogDto.lastRun?.createdAt, equals(DateTime.utc(2026, 11, 20, 10)));
      expect(catalogDto.successRate30d, equals(0.75));
      expect(catalogDto.aggregate30d?.runs, equals(4));
      expect(catalogDto.aggregate30d?.succeeded, equals(3));
      expect(catalogDto.aggregate30d?.failed, equals(1));
      expect(catalogDto.workspaceId, equals('ws-dto'));
      expect(catalogDto.iterationCap, equals(3));
      expect(catalogDto.onExhausted, equals('halt'));

      final roundTrip = LoopDto.fromJson(catalogDto.toJson());
      expect(roundTrip.lastRun?.status, equals('exhausted'));
      expect(roundTrip.aggregate30d?.runs, equals(4));
      expect(roundTrip.successRate30d, equals(0.75));

      // Detail responses nest contract/inputs and use a string source.
      final detailDto = LoopDto.fromJson({
        'name': 'council',
        'description': 'Detail shape',
        'source': 'user',
        'catalog': {'category': 'Engineering'},
        'definition': {
          'inputs': {
            'topic': {'type': 'string'},
          },
          'contract': {
            'goal': 'Detail goal',
            'iteration_cap': '7',
            'on_exhausted': 'halt',
          },
        },
      });

      expect(detailDto.source, equals('user'));
      expect(detailDto.category, equals('Engineering'));
      expect(detailDto.inputs, contains('topic'));
      expect(detailDto.contract['goal'], equals('Detail goal'));
      expect(detailDto.iterationCap, equals(7));
      expect(detailDto.onExhausted, equals('halt'));

      // Absent / malformed optional blocks never throw.
      final malformed = LoopDto.fromJson({
        'name': 'weird',
        'source': null,
        'last_run': 'not-a-map',
        'success_rate_30d': 'not-a-number',
        'aggregate_30d': [],
        'workspace_id': '   ',
      });
      expect(malformed.source, isNull);
      expect(malformed.lastRun, isNull);
      expect(malformed.successRate30d, isNull);
      expect(malformed.aggregate30d, isNull);
      expect(malformed.workspaceId, isNull);
    });

    // Status semantics: exhausted and stalled are first-class outcomes.
    test('LoopRunResult maps exhausted and stalled outcomes', () {
      final exhausted = LoopRunResult.fromJson({
        'run': {'id': 'run-ex', 'status': 'exhausted'},
      });
      expect(exhausted.outcome, equals(LoopRunOutcome.exhausted));
      expect(exhausted.displayStatus, equals('exhausted'));
      expect(exhausted.outcome.isTerminal, isTrue);

      final stalled = LoopRunResult.fromJson({
        'run': {'id': 'run-st', 'status': 'Stalled'},
      });
      expect(stalled.outcome, equals(LoopRunOutcome.stalled));
      expect(stalled.displayStatus, equals('stalled'));
      expect(stalled.outcome.isTerminal, isTrue);

      final done = LoopRunResult.fromJson({'status': 'done'});
      expect(done.outcome, equals(LoopRunOutcome.done));
      expect(done.outcome.isTerminal, isTrue);

      final running = LoopRunResult.fromJson({'status': 'running'});
      expect(running.outcome, equals(LoopRunOutcome.running));
      expect(running.outcome.isTerminal, isFalse);

      final custom = LoopRunResult.fromJson({'status': 'paused-by-operator'});
      expect(custom.outcome, equals(LoopRunOutcome.unknown));
      expect(custom.displayStatus, equals('paused-by-operator'));
    });

    test('LoopRunResult handles direct run_id, iteration cap, serialization and equality',
        () {
      final res1 = LoopRunResult.fromJson({
        'run_id': 'run-101',
        'status': 'exhausted',
        'loop_name': 'council',
        'contract': {'iteration_cap': 5, 'on_exhausted': 'halt'},
      });

      expect(res1.runId, equals('run-101'));
      expect(res1.status, equals('exhausted'));
      expect(res1.loopName, equals('council'));
      expect(res1.iterationCap, equals(5));
      expect(res1.onExhausted, equals('halt'));

      final json = res1.toJson();
      expect(json['run_id'], equals('run-101'));
      expect(json['status'], equals('exhausted'));
      expect(json['iteration_cap'], equals(5));

      final res2 = LoopRunResult(
        runId: 'run-101',
        status: 'exhausted',
        loopName: 'council',
        iterationCap: 5,
        onExhausted: 'halt',
      );
      expect(res1, equals(res2));
      expect(res1.hashCode, equals(res2.hashCode));
      expect(res1.toString(), contains('run-101'));
    });
  });
}
