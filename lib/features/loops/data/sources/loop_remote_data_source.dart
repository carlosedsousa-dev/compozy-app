import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exceptions.dart';
import '../../../../core/network/compozy_api_client.dart';
import '../../../../core/settings/settings_repository.dart';
import '../../domain/loop_run_result.dart';
import '../models/loop_dto.dart';

/// Riverpod provider for [LoopRemoteDataSource].
final loopRemoteDataSourceProvider = Provider<LoopRemoteDataSource>((ref) {
  final apiClient = ref.watch(compozyApiClientProvider);
  return LoopRemoteDataSourceImpl(
    apiClient: apiClient,
    activeWorkspaceId: () => ref.read(settingsProvider).activeWorkspaceId,
  );
});

/// Thrown when a loop-scoped request cannot pick a workspace to target.
///
/// Loop detail and run operations only exist under
/// `/api/workspaces/{workspaceId}/loops/...` on CompozyOS 0.8.0. Firing the
/// legacy global path would always 404, so this typed error is surfaced
/// instead and the UI can point the user at Settings.
class LoopWorkspaceUnresolvedException implements Exception {
  /// Number of workspaces the daemon reported (0 when none were found).
  final int availableWorkspaces;

  const LoopWorkspaceUnresolvedException({this.availableWorkspaces = 0});

  @override
  String toString() {
    if (availableWorkspaces <= 0) {
      return 'No CompozyOS workspace is available for loops. '
          'Open Settings and set the workspace ID, then try again.';
    }
    return 'This daemon exposes $availableWorkspaces workspaces, so the '
        'workspace for loops cannot be chosen automatically. '
        'Open Settings and select the workspace to use, then try again.';
  }
}

/// Thrown when a loop detail lookup targets a name the daemon does not know.
class LoopNotFoundException implements Exception {
  final String name;
  final String workspaceId;

  const LoopNotFoundException(this.name, {required this.workspaceId});

  @override
  String toString() =>
      'Loop "$name" was not found in workspace $workspaceId.';
}

/// Remote data source contract for communicating with daemon loops endpoint.
abstract class LoopRemoteDataSource {
  Future<List<LoopDto>> getLoops();

  /// Fetches a loop from `/api/workspaces/{workspaceId}/loops/{name}`.
  ///
  /// [workspaceId] overrides the workspace resolved from settings; when omitted
  /// the workspace is resolved automatically. Throws
  /// [LoopWorkspaceUnresolvedException] when it cannot be resolved and
  /// [LoopNotFoundException] when the daemon answers 404.
  Future<LoopDto> getLoopDetails(String name, {String? workspaceId});

  /// Runs a loop through `/api/workspaces/{workspaceId}/loops/{name}/run`.
  Future<LoopRunResult> runLoop(
    String name, {
    String? workspaceId,
    Map<String, dynamic> inputs = const {},
  });
}

/// Implementation of [LoopRemoteDataSource] using [CompozyApiClient].
class LoopRemoteDataSourceImpl implements LoopRemoteDataSource {
  final CompozyApiClient apiClient;

  /// Callback returning the workspace selected in Settings, if any.
  final String? Function()? activeWorkspaceId;

  LoopRemoteDataSourceImpl({
    required this.apiClient,
    this.activeWorkspaceId,
  });

  static String? _nonEmpty(String? value) =>
      (value == null || value.trim().isEmpty) ? null : value.trim();

  @override
  Future<List<LoopDto>> getLoops() async {
    final queryParams = <String, dynamic>{
      'all_workspaces': 'true',
    };

    final response = await apiClient.get(
      '/api/loops',
      queryParameters: queryParams,
    );

    final rawList = response['entries'] ??
        response['loops'] ??
        response['data'] ??
        response['items'];

    if (rawList is List) {
      return rawList
          .whereType<Map>()
          .map((item) => LoopDto.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    }

    return const [];
  }

  @override
  Future<LoopDto> getLoopDetails(String name, {String? workspaceId}) async {
    final wsId = await resolveWorkspaceId(explicit: workspaceId);

    try {
      final response = await apiClient.get(
        '/api/workspaces/$wsId/loops/$name',
      );
      final rawLoop = response['loop'] ?? response;
      if (rawLoop is Map && rawLoop.containsKey('name')) {
        return LoopDto.fromJson(Map<String, dynamic>.from(rawLoop));
      }
      throw FormatException('Unexpected response format for loop $name');
    } on CompozyApiException catch (error) {
      if (error.statusCode == 404) {
        throw LoopNotFoundException(name, workspaceId: wsId);
      }
      rethrow;
    }
  }

  @override
  Future<LoopRunResult> runLoop(
    String name, {
    String? workspaceId,
    Map<String, dynamic> inputs = const {},
  }) async {
    final wsId = await resolveWorkspaceId(explicit: workspaceId);

    final payload = <String, dynamic>{
      if (inputs.isNotEmpty) 'inputs': inputs,
    };

    final response = await apiClient.post(
      '/api/workspaces/$wsId/loops/$name/run',
      data: payload,
    );

    return LoopRunResult.fromJson(response);
  }

  /// Resolves the workspace used by loop detail and run requests.
  ///
  /// Order: 1) the caller-supplied [explicit] id, 2) the id selected in
  /// Settings, 3) the only workspace exposed by `GET /api/workspaces`.
  /// Otherwise throws [LoopWorkspaceUnresolvedException] without firing a
  /// loop-scoped request that is guaranteed to 404.
  Future<String> resolveWorkspaceId({String? explicit}) async {
    final declared = _nonEmpty(explicit) ?? _nonEmpty(activeWorkspaceId?.call());
    if (declared != null) return declared;

    final workspaceIds = await _listWorkspaceIds();
    if (workspaceIds.length == 1) return workspaceIds.single;

    throw LoopWorkspaceUnresolvedException(
      availableWorkspaces: workspaceIds.length,
    );
  }

  Future<List<String>> _listWorkspaceIds() async {
    final response = await apiClient.get('/api/workspaces');
    final rawList = response['workspaces'] ?? response['data'] ?? response['items'];
    if (rawList is! List) return const [];

    final ids = <String>[];
    for (final item in rawList.whereType<Map>()) {
      final id = _nonEmpty(
        item['id']?.toString() ?? item['workspace_id']?.toString(),
      );
      if (id != null && !ids.contains(id)) {
        ids.add(id);
      }
    }
    return ids;
  }
}
