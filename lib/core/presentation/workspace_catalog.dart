import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/compozy_api_client.dart';
import '../settings/settings_repository.dart';

/// One workspace reported by the CompozyOS daemon (`GET /api/workspaces`).
///
/// The daemon is the only source of workspace identity: no name is ever
/// derived from an id or from a hardcoded product label.
class WorkspaceSummary {
  final String id;
  final String? name;
  final String? rootDir;

  const WorkspaceSummary({
    required this.id,
    this.name,
    this.rootDir,
  });

  /// Label to display: the reported name, or the id when the name is unknown.
  String get displayName {
    final reported = name?.trim();
    if (reported != null && reported.isNotEmpty) return reported;
    return id;
  }

  factory WorkspaceSummary.fromMap(Map<String, dynamic> map) {
    final id = map['id']?.toString().trim() ?? '';
    final rawName = map['name']?.toString().trim();
    final rawRootDir = map['root_dir']?.toString().trim();
    return WorkspaceSummary(
      id: id,
      name: rawName == null || rawName.isEmpty ? null : rawName,
      rootDir: rawRootDir == null || rawRootDir.isEmpty ? null : rawRootDir,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WorkspaceSummary &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          rootDir == other.rootDir;

  @override
  int get hashCode => id.hashCode ^ name.hashCode ^ rootDir.hashCode;

  @override
  String toString() => 'WorkspaceSummary(id: $id, name: $name)';
}

/// Loads the real workspace list from the daemon.
final workspaceCatalogProvider = FutureProvider<List<WorkspaceSummary>>((ref) async {
  final client = ref.watch(compozyApiClientProvider);
  final response = await client.get('/api/workspaces');
  final raw = response['workspaces'];
  if (raw is! List) return const <WorkspaceSummary>[];

  final workspaces = <WorkspaceSummary>[];
  for (final entry in raw) {
    if (entry is! Map) continue;
    final workspace = WorkspaceSummary.fromMap(Map<String, dynamic>.from(entry));
    if (workspace.id.isEmpty) continue;
    workspaces.add(workspace);
  }
  return workspaces;
});

/// Resolved workspace for the shell header and connection surfaces.
class ActiveWorkspace {
  /// The workspace in use, when one is known.
  final WorkspaceSummary? workspace;

  /// Every workspace the daemon reported, in daemon order.
  final List<WorkspaceSummary> available;

  /// True when several workspaces exist and the user has not chosen one.
  final bool needsSelection;

  const ActiveWorkspace({
    this.workspace,
    this.available = const <WorkspaceSummary>[],
    this.needsSelection = false,
  });

  static const empty = ActiveWorkspace();

  bool get hasWorkspace => workspace != null;

  /// Neutral header label: never a guessed name.
  String get label {
    if (workspace != null) return workspace!.displayName;
    if (needsSelection) return 'Select workspace';
    return 'No workspace selected';
  }
}

/// Resolution order, per the connection contract:
/// 1. `Settings.activeWorkspaceId` when set (name from the catalog when known,
///    otherwise the id itself);
/// 2. exactly one daemon workspace -> use it;
/// 3. several -> ask the user to pick from the real list;
/// 4. none -> neutral empty state.
///
/// A catalog failure degrades to the stored id (or the neutral empty state)
/// instead of inventing a workspace.
final activeWorkspaceProvider = FutureProvider<ActiveWorkspace>((ref) async {
  final settings = ref.watch(settingsProvider);
  final selectedId = settings.activeWorkspaceId?.trim();

  List<WorkspaceSummary> catalog;
  try {
    catalog = await ref.watch(workspaceCatalogProvider.future);
  } catch (_) {
    catalog = const <WorkspaceSummary>[];
  }

  if (selectedId != null && selectedId.isNotEmpty) {
    WorkspaceSummary? selected;
    for (final workspace in catalog) {
      if (workspace.id == selectedId) {
        selected = workspace;
        break;
      }
    }
    return ActiveWorkspace(
      workspace: selected ?? WorkspaceSummary(id: selectedId),
      available: catalog,
    );
  }

  if (catalog.length == 1) {
    return ActiveWorkspace(workspace: catalog.single, available: catalog);
  }
  if (catalog.length > 1) {
    return ActiveWorkspace(available: catalog, needsSelection: true);
  }
  return const ActiveWorkspace();
});
