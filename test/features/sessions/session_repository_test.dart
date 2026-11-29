import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:compozy_app/core/network/api_exceptions.dart';
import 'package:compozy_app/core/network/compozy_api_client.dart';
import 'package:compozy_app/features/sessions/data/session_repository_impl.dart';
import 'package:compozy_app/features/sessions/data/sources/session_remote_data_source.dart';
import 'package:compozy_app/features/sessions/domain/models/pending_interaction.dart';
import 'package:compozy_app/features/sessions/domain/models/session.dart';
import 'package:compozy_app/features/sessions/domain/models/turn.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _MockHttpClientAdapter implements HttpClientAdapter {
  final int statusCode;
  final String responseBody;
  RequestOptions? lastRequestOptions;
  dynamic lastRequestBody;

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
    lastRequestBody = options.data;

    dynamic decodeBody(String body) {
      try {
        return body.isNotEmpty ? jsonDecode(body) : null;
      } catch (_) {
        return body;
      }
    }

    if (statusCode >= 400) {
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.badResponse,
        response: Response(
          requestOptions: options,
          statusCode: statusCode,
          data: decodeBody(responseBody),
        ),
      );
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

class _RecordedRequest {
  final String method;
  final String path;
  final dynamic data;

  _RecordedRequest({required this.method, required this.path, this.data});
}

ResponseBody _jsonResponse(Object body, {int statusCode = 200}) {
  return ResponseBody.fromString(
    jsonEncode(body),
    statusCode,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

/// Adapter that routes requests by path/method so tests can exercise the
/// workspace-resolution network calls chain (session list -> workspace scope).
class _RoutingHttpClientAdapter implements HttpClientAdapter {
  final FutureOr<ResponseBody> Function(RequestOptions options) handler;
  final List<_RecordedRequest> requests = [];

  _RoutingHttpClientAdapter(this.handler);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(
      _RecordedRequest(
        method: options.method,
        path: options.path,
        data: options.data,
      ),
    );
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  group('SessionRepository and RemoteDataSource', () {
    // UT-005 (happy): getSessions — given valid sessions JSON array from daemon, parses and returns list of Session models.
    test('testGetSessions', () async {
      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:2123'));
      dio.httpClientAdapter = _MockHttpClientAdapter(
        statusCode: 200,
        responseBody: jsonEncode({
          'sessions': [
            {
              'id': 'sess_1',
              'name': 'Main Session',
              'agent_name': 'fixer',
              'state': 'active',
              'created_at': '2026-11-23T00:00:00.000Z',
              'updated_at': '2026-11-23T00:10:00.000Z',
            },
            {
              'id': 'sess_2',
              'name': 'Reviewer Session',
              'agent': 'reviewer',
              'state': 'idle',
              'createdAt': '2026-11-23T00:05:00.000Z',
              'updatedAt': '2026-11-23T00:15:00.000Z',
            },
          ],
        }),
      );

      final apiClient = CompozyApiClient(dio: dio);
      final remoteDataSource = SessionRemoteDataSourceImpl(apiClient: apiClient);
      final repository = SessionRepositoryImpl(remoteDataSource: remoteDataSource);

      final sessions = await repository.getSessions();

      expect(sessions, hasLength(2));

      final first = sessions[0];
      expect(first.id, equals('sess_1'));
      expect(first.name, equals('Main Session'));
      expect(first.agent, equals('fixer'));
      expect(first.state, equals('active'));
      expect(first.createdAt, equals(DateTime.parse('2026-11-23T00:00:00.000Z')));
      expect(first.updatedAt, equals(DateTime.parse('2026-11-23T00:10:00.000Z')));

      final second = sessions[1];
      expect(second.id, equals('sess_2'));
      expect(second.name, equals('Reviewer Session'));
      expect(second.agent, equals('reviewer'));
      expect(second.state, equals('idle'));
      expect(second.createdAt, equals(DateTime.parse('2026-11-23T00:05:00.000Z')));
      expect(second.updatedAt, equals(DateTime.parse('2026-11-23T00:15:00.000Z')));
    });

    // UT-006 (happy): getSession — resolves the session workspace and returns a
    // single Session entity, including the optional computer_id envelope field.
    test('testGetSession', () async {
      final adapter = _RoutingHttpClientAdapter((options) {
        if (options.path == '/api/sessions') {
          return _jsonResponse({
            'sessions': [
              {
                'id': 'sess_alpha',
                'name': 'Alpha Worker',
                'agent_name': 'dispatcher',
                'state': 'active',
                'workspace_id': 'ws_alpha',
                'created_at': '2026-11-23T01:00:00.000Z',
                'updated_at': '2026-11-23T01:30:00.000Z',
              },
            ],
          });
        }
        if (options.path == '/api/workspaces/ws_alpha/sessions/sess_alpha') {
          return _jsonResponse({
            'computer_id': 'computer_local',
            'session': {
              'id': 'sess_alpha',
              'name': 'Alpha Worker',
              'agent_name': 'dispatcher',
              'state': 'active',
              'workspace_id': 'ws_alpha',
              'created_at': '2026-11-23T01:00:00.000Z',
              'updated_at': '2026-11-23T01:30:00.000Z',
            },
          });
        }
        return _jsonResponse({'error': 'Not found: ${options.path}'}, statusCode: 404);
      });

      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:2123'));
      dio.httpClientAdapter = adapter;

      final apiClient = CompozyApiClient(dio: dio);
      final remoteDataSource = SessionRemoteDataSourceImpl(apiClient: apiClient);
      final repository = SessionRepositoryImpl(remoteDataSource: remoteDataSource);

      final session = await repository.getSession('sess_alpha');

      expect(session.id, equals('sess_alpha'));
      expect(session.name, equals('Alpha Worker'));
      expect(session.agent, equals('dispatcher'));
      expect(session.state, equals('active'));
      expect(session.workspaceId, equals('ws_alpha'));
      expect(session.createdAt, equals(DateTime.parse('2026-11-23T01:00:00.000Z')));
      expect(session.updatedAt, equals(DateTime.parse('2026-11-23T01:30:00.000Z')));

      // computer_id is exposed on the DTO (data tolerance only).
      final dto = await remoteDataSource.getSession('sess_alpha');
      expect(dto.computerId, equals('computer_local'));

      // No global session-scoped path is used.
      expect(
        adapter.requests.map((r) => r.path),
        contains('/api/workspaces/ws_alpha/sessions/sess_alpha'),
      );
      expect(
        adapter.requests.where(
          (r) => RegExp(r'^/api/sessions/[^/]+/?$').hasMatch(r.path),
        ),
        isEmpty,
      );
    });

    // UT-007 (boundary): getSessions — given array containing an item missing optional fields, parses valid fields and uses safe defaults.
    test('testMalformedSession', () async {
      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:2123'));
      dio.httpClientAdapter = _MockHttpClientAdapter(
        statusCode: 200,
        responseBody: jsonEncode({
          'sessions': [
            {
              'id': 'sess_minimal',
              // name, agent, state, created_at, updated_at are intentionally omitted
            },
          ],
        }),
      );

      final apiClient = CompozyApiClient(dio: dio);
      final repository = SessionRepositoryImpl(
        remoteDataSource: SessionRemoteDataSourceImpl(apiClient: apiClient),
      );

      final sessions = await repository.getSessions();

      expect(sessions, hasLength(1));
      final s = sessions.first;
      expect(s.id, equals('sess_minimal'));
      expect(s.name, equals('Untitled Session'));
      expect(s.agent, equals('general'));
      expect(s.state, equals('idle'));
      expect(s.createdAt, equals(DateTime.fromMillisecondsSinceEpoch(0)));
      expect(s.updatedAt, equals(DateTime.fromMillisecondsSinceEpoch(0)));
    });

    // UT-008 (happy): getSessionHistory — resolves the workspace and returns the
    // ordered list of Turn models from the workspace-scoped history endpoint.
    test('testGetSessionHistory', () async {
      final adapter = _RoutingHttpClientAdapter((options) {
        if (options.path == '/api/sessions') {
          return _jsonResponse({
            'sessions': [
              {'id': 'sess_1', 'workspace_id': 'ws_main', 'state': 'active'},
            ],
          });
        }
        if (options.path == '/api/workspaces/ws_main/sessions/sess_1/history') {
          return _jsonResponse({
            'history': [
              {
                'turn_id': 'turn_1',
                'user_message': 'Please analyze the code',
                'agent_message': 'I found 2 files.',
                'status': 'completed',
                'tool_calls': ['compozy__tool_search', 'read_file'],
              },
              {
                'turn_id': 'turn_2',
                'user_message': 'Now run the tests',
                'agent_message': 'All tests passed.',
                'status': 'completed',
                'tool_calls': ['run_command'],
              },
            ],
          });
        }
        return _jsonResponse({'error': 'Not found: ${options.path}'}, statusCode: 404);
      });

      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:2123'));
      dio.httpClientAdapter = adapter;

      final apiClient = CompozyApiClient(dio: dio);
      final repository = SessionRepositoryImpl(
        remoteDataSource: SessionRemoteDataSourceImpl(apiClient: apiClient),
      );

      final history = await repository.getSessionHistory('sess_1');

      expect(history, hasLength(2));

      expect(history[0].turnId, equals('turn_1'));
      expect(history[0].userMessage, equals('Please analyze the code'));
      expect(history[0].agentMessage, equals('I found 2 files.'));
      expect(history[0].status, equals('completed'));
      expect(history[0].toolCalls, equals(['compozy__tool_search', 'read_file']));

      expect(history[1].turnId, equals('turn_2'));
      expect(history[1].userMessage, equals('Now run the tests'));
      expect(history[1].agentMessage, equals('All tests passed.'));
      expect(history[1].status, equals('completed'));
      expect(history[1].toolCalls, equals(['run_command']));

      expect(
        adapter.requests.last.path,
        equals('/api/workspaces/ws_main/sessions/sess_1/history'),
      );
      expect(
        adapter.requests.where(
          (r) => r.path == '/api/sessions/sess_1/history',
        ),
        isEmpty,
      );
    });

    // UT-009 (happy): sendPrompt — uses the workspace-scoped prompt endpoint and
    // carries the daemon-required idempotency/message identifiers.
    test('testSendPrompt', () async {
      final mockAdapter = _MockHttpClientAdapter(
        statusCode: 200,
        responseBody: jsonEncode({'status': 'queued', 'turn_id': 't_99'}),
      );
      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:2123'));
      dio.httpClientAdapter = mockAdapter;

      final apiClient = CompozyApiClient(dio: dio);
      final repository = SessionRepositoryImpl(
        remoteDataSource: SessionRemoteDataSourceImpl(apiClient: apiClient),
      );

      await repository.sendPrompt(
        'sess_123',
        'Implement feature X',
        workspaceId: 'ws_main',
      );

      expect(
        mockAdapter.lastRequestOptions?.path,
        equals('/api/workspaces/ws_main/sessions/sess_123/prompt'),
      );
      expect(mockAdapter.lastRequestOptions?.method, equals('POST'));
      final body = mockAdapter.lastRequestBody as Map<String, dynamic>;
      expect(body['message'], equals('Implement feature X'));
      expect(body['idempotency_key'], isNotEmpty);
      expect(body['message_id'], startsWith('msg_'));
    });

    test('workspace resolution prefers the explicit session workspace, then the cached map, then the list lookup', () async {
      var listWorkspaceId = 'ws_from_list';
      final adapter = _RoutingHttpClientAdapter((options) {
        if (options.path == '/api/sessions') {
          return _jsonResponse({
            'sessions': [
              {'id': 'sess_123', 'workspace_id': listWorkspaceId, 'state': 'active'},
              {'id': 'sess_other', 'workspace_id': 'ws_lookup', 'state': 'active'},
            ],
          });
        }
        if (options.path.contains('/sessions/sess_123/prompt') ||
            options.path.contains('/sessions/sess_other/prompt')) {
          return _jsonResponse({'status': 'queued'});
        }
        return _jsonResponse({'error': 'Not found: ${options.path}'}, statusCode: 404);
      });
      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:2123'));
      dio.httpClientAdapter = adapter;

      final repository = SessionRepositoryImpl(
        remoteDataSource: SessionRemoteDataSourceImpl(
          apiClient: CompozyApiClient(dio: dio),
        ),
      );

      // 1. Explicit session workspace wins and is cached.
      await repository.sendPrompt('sess_123', 'one', workspaceId: 'ws_explicit');
      expect(
        adapter.requests.last.path,
        equals('/api/workspaces/ws_explicit/sessions/sess_123/prompt'),
      );

      // 2. Cached map wins over a (now different) list value, with no lookup.
      listWorkspaceId = 'ws_changed';
      final requestsBefore = adapter.requests.length;
      await repository.sendPrompt('sess_123', 'two');
      expect(
        adapter.requests.last.path,
        equals('/api/workspaces/ws_explicit/sessions/sess_123/prompt'),
      );
      expect(adapter.requests.length, equals(requestsBefore + 1));

      // 3. Unknown session falls back to the all-workspaces list lookup.
      await repository.sendPrompt('sess_other', 'three');
      expect(
        adapter.requests.map((r) => r.path),
        containsAllInOrder([
          '/api/sessions',
          '/api/workspaces/ws_lookup/sessions/sess_other/prompt',
        ]),
      );
    });

    test('sendPrompt resolves the workspace from the all-workspaces session list', () async {
      final adapter = _RoutingHttpClientAdapter((options) {
        if (options.path == '/api/sessions') {
          return _jsonResponse({
            'sessions': [
              {'id': 'sess_123', 'workspace_id': 'ws_list', 'state': 'active'},
            ],
          });
        }
        if (options.path == '/api/workspaces/ws_list/sessions/sess_123/prompt') {
          return _jsonResponse({'status': 'queued'});
        }
        return _jsonResponse({'error': 'Not found: ${options.path}'}, statusCode: 404);
      });
      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:2123'));
      dio.httpClientAdapter = adapter;

      final repository = SessionRepositoryImpl(
        remoteDataSource: SessionRemoteDataSourceImpl(
          apiClient: CompozyApiClient(dio: dio),
        ),
      );

      await repository.sendPrompt('sess_123', 'hello');

      expect(
        adapter.requests.map((r) => r.path),
        equals([
          '/api/sessions',
          '/api/workspaces/ws_list/sessions/sess_123/prompt',
        ]),
      );
    });

    test('sendPrompt never fires a global path when the workspace cannot be resolved', () async {
      final adapter = _RoutingHttpClientAdapter((options) {
        if (options.path == '/api/sessions') {
          return _jsonResponse({'sessions': <Object>[]});
        }
        return _jsonResponse({'error': 'Not found: ${options.path}'}, statusCode: 404);
      });
      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:2123'));
      dio.httpClientAdapter = adapter;

      final repository = SessionRepositoryImpl(
        remoteDataSource: SessionRemoteDataSourceImpl(
          apiClient: CompozyApiClient(dio: dio),
        ),
      );

      await expectLater(
        () => repository.sendPrompt('sess_missing', 'hello'),
        throwsA(isA<SessionWorkspaceUnresolvedException>()),
      );

      expect(adapter.requests, hasLength(1));
      expect(adapter.requests.single.path, equals('/api/sessions'));
      expect(
        adapter.requests.where(
          (r) => r.path == '/api/sessions/sess_missing/prompt',
        ),
        isEmpty,
      );
    });

    test('surfaces a typed auth error when the resolution lookup is rejected', () async {
      final adapter = _RoutingHttpClientAdapter((options) {
        return _jsonResponse(
          {'error': 'account sign-in required'},
          statusCode: 401,
        );
      });
      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:2123'));
      dio.httpClientAdapter = adapter;

      final repository = SessionRepositoryImpl(
        remoteDataSource: SessionRemoteDataSourceImpl(
          apiClient: CompozyApiClient(dio: dio),
        ),
      );

      await expectLater(
        () => repository.sendPrompt('sess_missing', 'hello'),
        throwsA(
          isA<CompozyAuthException>().having(
            (e) => e.message.toLowerCase(),
            'message',
            contains('sign-in'),
          ),
        ),
      );
      expect(
        adapter.requests.where(
          (r) => r.path == '/api/sessions/sess_missing/prompt',
        ),
        isEmpty,
      );
    });

    test('respondToApproval posts to the workspace-scoped approve endpoint', () async {
      final mockAdapter = _MockHttpClientAdapter(
        statusCode: 200,
        responseBody: jsonEncode({'status': 'approved'}),
      );
      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:2123'));
      dio.httpClientAdapter = mockAdapter;

      final repository = SessionRepositoryImpl(
        remoteDataSource: SessionRemoteDataSourceImpl(
          apiClient: CompozyApiClient(dio: dio),
        ),
      );

      await repository.respondToApproval(
        'sess_123',
        approved: true,
        approvalId: 'appr-1',
        workspaceId: 'ws_main',
      );

      expect(
        mockAdapter.lastRequestOptions?.path,
        equals('/api/workspaces/ws_main/sessions/sess_123/approve'),
      );
      expect(mockAdapter.lastRequestOptions?.method, equals('POST'));
      final body = mockAdapter.lastRequestBody as Map<String, dynamic>;
      expect(body['approved'], isTrue);
      expect(body['decision'], equals('approve'));
      expect(body['approval_id'], equals('appr-1'));
    });

    test('respondToApproval surfaces the real error without falling back to the global path', () async {
      final adapter = _RoutingHttpClientAdapter((options) {
        if (options.path == '/api/workspaces/ws_main/sessions/sess_123/approve') {
          return _jsonResponse(
            {'error': 'Approval engine unavailable'},
            statusCode: 500,
          );
        }
        return _jsonResponse({'error': 'Not found: ${options.path}'}, statusCode: 404);
      });
      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:2123'));
      dio.httpClientAdapter = adapter;

      final repository = SessionRepositoryImpl(
        remoteDataSource: SessionRemoteDataSourceImpl(
          apiClient: CompozyApiClient(dio: dio),
        ),
      );

      await expectLater(
        () => repository.respondToApproval(
          'sess_123',
          approved: false,
          approvalId: 'appr-2',
          workspaceId: 'ws_main',
        ),
        throwsA(isA<CompozyServerException>()),
      );

      // Exactly one request: the workspace-scoped one. No global retry.
      expect(adapter.requests, hasLength(1));
      expect(
        adapter.requests.single.path,
        equals('/api/workspaces/ws_main/sessions/sess_123/approve'),
      );
      expect(
        adapter.requests.where((r) => r.path.contains('/api/sessions/')),
        isEmpty,
      );
    });

    // UT-010 (boundary): sendPrompt — given empty or whitespace string, rejects immediately without network dispatch.
    test('testBlankPrompt', () async {
      final mockAdapter = _MockHttpClientAdapter(statusCode: 200);
      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:2123'));
      dio.httpClientAdapter = mockAdapter;

      final apiClient = CompozyApiClient(dio: dio);
      final repository = SessionRepositoryImpl(
        remoteDataSource: SessionRemoteDataSourceImpl(apiClient: apiClient),
      );

      // Empty string
      expect(
        () => repository.sendPrompt('sess_1', ''),
        throwsA(isA<ArgumentError>()),
      );

      // Whitespace only
      expect(
        () => repository.sendPrompt('sess_1', '   \t\n  '),
        throwsA(isA<ArgumentError>()),
      );

      // Verify no network call was dispatched
      expect(mockAdapter.lastRequestOptions, isNull);
    });

    // UT-011 (error): sendPrompt — given daemon error 409 (session busy), throws SessionBusyException.
    test('testPromptSessionBusy', () async {
      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:2123'));
      dio.httpClientAdapter = _MockHttpClientAdapter(
        statusCode: 409,
        responseBody: jsonEncode({
          'code': 'session_busy',
          'error': 'Session is currently running a turn',
        }),
      );

      final apiClient = CompozyApiClient(dio: dio);
      final repository = SessionRepositoryImpl(
        remoteDataSource: SessionRemoteDataSourceImpl(apiClient: apiClient),
      );

      expect(
        () => repository.sendPrompt(
          'sess_1',
          'New prompt while busy',
          workspaceId: 'ws_main',
        ),
        throwsA(isA<SessionBusyException>()),
      );
    });

    test('parses pending_interactions into typed interactions without breaking the list', () async {
      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:2123'));
      dio.httpClientAdapter = _MockHttpClientAdapter(
        statusCode: 200,
        responseBody: jsonEncode({
          'sessions': [
            {
              'id': 'sess_pending',
              'name': 'Pending Worker',
              'agent_name': 'designer',
              'state': 'active',
              'workspace_id': 'ws_main',
              'updated_at': '2026-11-23T01:00:00.000Z',
              'pending_interactions': [
                {
                  'interaction_id': 'pi-1',
                  'kind': 'clarification',
                  'status': 'pending',
                  'title': 'Pick a target',
                  'choices': ['staging', 'production'],
                  'decisions': <String>[],
                  'expires_at': '2026-12-01T10:00:00.000Z',
                  'session_id': 'sess_pending',
                  'provider_request_id': 'req-1',
                  'turn_id': 'turn-1',
                },
                {
                  'interaction_id': 'pi-2',
                  'kind': 'approval',
                  'status': 'approved',
                  // title/choices/decisions/expires_at intentionally omitted
                },
                {'interaction_id': '', 'kind': 'clarification', 'status': 'pending'},
                {'kind': 'clarification', 'status': 'pending'},
              ],
            },
            {
              'id': 'sess_resolved',
              'state': 'active',
              'pending_interactions': [
                {
                  'interaction_id': 'pi-3',
                  'kind': 'approval',
                  'status': 'resolved',
                },
              ],
            },
            {
              'id': 'sess_malformed',
              'state': 'active',
              'pending_interactions': 'not-a-list',
            },
          ],
        }),
      );

      final repository = SessionRepositoryImpl(
        remoteDataSource: SessionRemoteDataSourceImpl(
          apiClient: CompozyApiClient(dio: dio),
        ),
      );

      final sessions = await repository.getSessions();
      expect(sessions, hasLength(3));

      final pending = sessions[0];
      // Entries without an id are dropped; optional fields degrade safely.
      expect(pending.pendingInteractions, hasLength(2));
      final clarification = pending.pendingInteractions[0];
      expect(clarification.id, equals('pi-1'));
      expect(
        clarification.kind,
        equals(PendingInteractionKind.clarification),
      );
      expect(clarification.status, equals('pending'));
      expect(clarification.choices, equals(['staging', 'production']));
      expect(
        clarification.expiresAt,
        equals(DateTime.parse('2026-12-01T10:00:00.000Z')),
      );
      expect(clarification.sessionId, equals('sess_pending'));
      expect(clarification.providerRequestId, equals('req-1'));
      expect(clarification.turnId, equals('turn-1'));

      final approval = pending.pendingInteractions[1];
      expect(approval.kind, equals(PendingInteractionKind.approval));
      expect(approval.title, isNull);
      expect(approval.choices, isEmpty);
      expect(approval.expiresAt, isNull);

      expect(pending.hasPendingAttention, isTrue);
      expect(sessions[1].hasPendingAttention, isFalse);
      expect(sessions[2].pendingInteractions, isEmpty);
    });

    test('fetchClarifications parses the workspace-scoped payload', () async {
      final adapter = _RoutingHttpClientAdapter((options) {
        if (options.path == '/api/sessions') {
          return _jsonResponse({
            'sessions': [
              {'id': 'sess_1', 'workspace_id': 'ws_main', 'state': 'active'},
            ],
          });
        }
        if (options.path ==
            '/api/workspaces/ws_main/sessions/sess_1/clarifications') {
          return _jsonResponse({
            'clarifications': [
              {
                'request_id': 'req-1',
                'session_id': 'sess_1',
                'agent_name': 'designer',
                'question': 'Which environment should I deploy to?',
                'choices': ['staging', 'production'],
                'asked_at': '2026-11-23T01:00:00.000Z',
                'deadline': '2026-11-23T01:10:00.000Z',
              },
              {
                'request_id': 'req-2',
                'session_id': 'sess_1',
                'agent_name': 'fixer',
                'question': 'Anything else?',
                'choices': <String>[],
                'asked_at': '2026-11-23T01:01:00.000Z',
                'deadline': null,
              },
              // Unusable entries never crash the list.
              {'request_id': '', 'question': 'dropped'},
              {'request_id': 'req-3', 'question': ''},
            ],
          });
        }
        return _jsonResponse({'error': 'Not found: ${options.path}'}, statusCode: 404);
      });
      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:2123'));
      dio.httpClientAdapter = adapter;

      final repository = SessionRepositoryImpl(
        remoteDataSource: SessionRemoteDataSourceImpl(
          apiClient: CompozyApiClient(dio: dio),
        ),
      );

      final clarifications = await repository.fetchClarifications('sess_1');

      expect(clarifications, hasLength(2));
      expect(clarifications[0].requestId, equals('req-1'));
      expect(clarifications[0].agentName, equals('designer'));
      expect(
        clarifications[0].question,
        equals('Which environment should I deploy to?'),
      );
      expect(clarifications[0].choices, equals(['staging', 'production']));
      expect(
        clarifications[0].deadline,
        equals(DateTime.parse('2026-11-23T01:10:00.000Z')),
      );
      expect(clarifications[1].choices, isEmpty);
      expect(clarifications[1].deadline, isNull);

      expect(
        adapter.requests.map((r) => r.path),
        containsAllInOrder([
          '/api/sessions',
          '/api/workspaces/ws_main/sessions/sess_1/clarifications',
        ]),
      );
      // No global clarification path is ever used.
      expect(
        adapter.requests.where(
          (r) => RegExp(r'^/api/sessions/[^/]+/clarifications').hasMatch(r.path),
        ),
        isEmpty,
      );
    });

    test('fetchClarifications prefers the explicit session workspace', () async {
      final mockAdapter = _MockHttpClientAdapter(
        statusCode: 200,
        responseBody: jsonEncode({'clarifications': <Object>[]}),
      );
      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:2123'));
      dio.httpClientAdapter = mockAdapter;

      final repository = SessionRepositoryImpl(
        remoteDataSource: SessionRemoteDataSourceImpl(
          apiClient: CompozyApiClient(dio: dio),
        ),
      );

      await repository.fetchClarifications(
        'sess_1',
        workspaceId: 'ws_explicit',
      );

      expect(
        mockAdapter.lastRequestOptions?.path,
        equals('/api/workspaces/ws_explicit/sessions/sess_1/clarifications'),
      );
      expect(mockAdapter.lastRequestOptions?.method, equals('GET'));
    });

    test('answerClarification posts choice_index to the workspace-scoped answer endpoint', () async {
      final mockAdapter = _MockHttpClientAdapter(
        statusCode: 200,
        responseBody: jsonEncode({'status': 'accepted'}),
      );
      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:2123'));
      dio.httpClientAdapter = mockAdapter;

      final repository = SessionRepositoryImpl(
        remoteDataSource: SessionRemoteDataSourceImpl(
          apiClient: CompozyApiClient(dio: dio),
        ),
      );

      await repository.answerClarification(
        'sess_1',
        'req-9',
        choiceIndex: 1,
        workspaceId: 'ws_main',
      );

      expect(
        mockAdapter.lastRequestOptions?.path,
        equals(
          '/api/workspaces/ws_main/sessions/sess_1/clarifications/req-9/answer',
        ),
      );
      expect(mockAdapter.lastRequestOptions?.method, equals('POST'));
      expect(
        mockAdapter.lastRequestBody,
        equals(<String, dynamic>{'choice_index': 1}),
      );
    });

    test('answerClarification posts a trimmed text answer', () async {
      final mockAdapter = _MockHttpClientAdapter(
        statusCode: 200,
        responseBody: jsonEncode({'status': 'accepted'}),
      );
      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:2123'));
      dio.httpClientAdapter = mockAdapter;

      final repository = SessionRepositoryImpl(
        remoteDataSource: SessionRemoteDataSourceImpl(
          apiClient: CompozyApiClient(dio: dio),
        ),
      );

      await repository.answerClarification(
        'sess_1',
        'req-10',
        text: '  Use the staging cluster  ',
        workspaceId: 'ws_main',
      );

      expect(
        mockAdapter.lastRequestOptions?.path,
        equals(
          '/api/workspaces/ws_main/sessions/sess_1/clarifications/req-10/answer',
        ),
      );
      expect(
        mockAdapter.lastRequestBody,
        equals(<String, dynamic>{'text': 'Use the staging cluster'}),
      );
    });

    test('answerClarification posts choice_index and text together when both are present', () async {
      final mockAdapter = _MockHttpClientAdapter(
        statusCode: 200,
        responseBody: jsonEncode({'status': 'accepted'}),
      );
      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:2123'));
      dio.httpClientAdapter = mockAdapter;

      final repository = SessionRepositoryImpl(
        remoteDataSource: SessionRemoteDataSourceImpl(
          apiClient: CompozyApiClient(dio: dio),
        ),
      );

      await repository.answerClarification(
        'sess_1',
        'req-13',
        choiceIndex: 0,
        text: '  and the edge case  ',
        workspaceId: 'ws_main',
      );

      expect(
        mockAdapter.lastRequestOptions?.path,
        equals(
          '/api/workspaces/ws_main/sessions/sess_1/clarifications/req-13/answer',
        ),
      );
      expect(mockAdapter.lastRequestOptions?.method, equals('POST'));
      expect(
        mockAdapter.lastRequestBody,
        equals(<String, dynamic>{
          'choice_index': 0,
          'text': 'and the edge case',
        }),
      );
    });

    test('answerClarification rejects empty answers without a network call', () async {
      final mockAdapter = _MockHttpClientAdapter(statusCode: 200);
      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:2123'));
      dio.httpClientAdapter = mockAdapter;

      final repository = SessionRepositoryImpl(
        remoteDataSource: SessionRemoteDataSourceImpl(
          apiClient: CompozyApiClient(dio: dio),
        ),
      );

      await expectLater(
        () => repository.answerClarification(
          'sess_1',
          'req-11',
          workspaceId: 'ws_main',
        ),
        throwsA(isA<ArgumentError>()),
      );
      await expectLater(
        () => repository.answerClarification(
          'sess_1',
          'req-11',
          text: '   ',
          workspaceId: 'ws_main',
        ),
        throwsA(isA<ArgumentError>()),
      );

      expect(mockAdapter.lastRequestOptions, isNull);
    });

    test('answerClarification surfaces failures without falling back to a global path', () async {
      final adapter = _RoutingHttpClientAdapter((options) {
        if (options.path ==
            '/api/workspaces/ws_main/sessions/sess_1/clarifications/req-12/answer') {
          return _jsonResponse(
            {'error': 'Question already expired'},
            statusCode: 409,
          );
        }
        return _jsonResponse({'error': 'Not found: ${options.path}'}, statusCode: 404);
      });
      final dio = Dio(BaseOptions(baseUrl: 'http://localhost:2123'));
      dio.httpClientAdapter = adapter;

      final repository = SessionRepositoryImpl(
        remoteDataSource: SessionRemoteDataSourceImpl(
          apiClient: CompozyApiClient(dio: dio),
        ),
      );

      await expectLater(
        () => repository.answerClarification(
          'sess_1',
          'req-12',
          choiceIndex: 0,
          workspaceId: 'ws_main',
        ),
        throwsA(isA<CompozyApiException>()),
      );

      expect(adapter.requests, hasLength(1));
      expect(
        adapter.requests.single.path,
        equals(
          '/api/workspaces/ws_main/sessions/sess_1/clarifications/req-12/answer',
        ),
      );
      expect(
        adapter.requests.where(
          (r) => r.path.startsWith('/api/sessions/'),
        ),
        isEmpty,
      );
    });

    test('Riverpod providers resolve correctly from container', () {
      final container = ProviderContainer();
      final remoteSource = container.read(sessionRemoteDataSourceProvider);
      final repo = container.read(sessionRepositoryProvider);

      expect(remoteSource, isNotNull);
      expect(repo, isNotNull);
      expect(repo, isA<SessionRepositoryImpl>());

      container.dispose();
    });

    test('Session and Turn domain models copyWith, equality and toString', () {
      final now = DateTime.now();
      final session1 = Session(
        id: 's1',
        name: 'Session 1',
        agent: 'agent1',
        state: 'active',
        createdAt: now,
        updatedAt: now,
      );
      final session2 = session1.copyWith(name: 'Updated Name');
      expect(session2.name, equals('Updated Name'));
      expect(session2.id, equals('s1'));
      expect(session1 == session1, isTrue);
      expect(session1 == session2, isFalse);
      expect(session1.hashCode, isNotNull);
      expect(session1.toString(), contains('Session 1'));

      const turn1 = Turn(
        turnId: 't1',
        userMessage: 'user',
        agentMessage: 'agent',
        status: 'done',
        toolCalls: ['tool1'],
      );
      final turn2 = turn1.copyWith(status: 'in_progress');
      expect(turn2.status, equals('in_progress'));
      expect(turn2.turnId, equals('t1'));
      expect(turn1 == turn1, isTrue);
      expect(turn1 == turn2, isFalse);
      expect(turn1.hashCode, isNotNull);
      expect(turn1.toString(), contains('t1'));
    });
  });
}
