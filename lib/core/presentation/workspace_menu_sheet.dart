import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../i18n/app_strings.dart';
import '../settings/settings_repository.dart';
import '../theme/compozy_theme.dart';
import '../theme/theme_mode_toggle.dart';
import 'compozy_feedback.dart';
import 'settings_route.dart';
import 'workspace_catalog.dart';

/// Modal surface presenting the real workspace identity (and, when several
/// exist, the daemon's workspace list), theme mode, and navigation to Settings.
///
/// Connection status intentionally lives only in the shell header pill.
class WorkspaceMenuSheet extends ConsumerWidget {
  const WorkspaceMenuSheet({super.key});

  /// Presents the [WorkspaceMenuSheet] as a theme-aware modal bottom sheet.
  static Future<void> show(BuildContext context) {
    compozyHaptic();
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const WorkspaceMenuSheet(),
    );
  }

  Future<void> _selectWorkspace(
    BuildContext context,
    WidgetRef ref,
    WorkspaceSummary workspace,
  ) async {
    compozyHaptic();
    await ref.read(settingsProvider.notifier).updateActiveWorkspaceId(workspace.id);
    if (context.mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final strings = context.strings;
    final settings = ref.watch(settingsProvider);
    final activeAsync = ref.watch(activeWorkspaceProvider);
    final active = activeAsync.value;
    final workspaces = active?.available ?? const <WorkspaceSummary>[];

    return Container(
      key: const Key('workspace_menu_sheet'),
      decoration: BoxDecoration(
        color: palette.canvas,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        border: Border(
          top: BorderSide(color: palette.line, width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.9,
          ),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Drag handle affordance
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: palette.lineStrong,
                        borderRadius: CompozyRadius.pill,
                      ),
                    ),
                  ),

                  _buildIdentity(context, activeAsync, active),
                  const SizedBox(height: 16),

                  if (workspaces.length > 1) ...[
                    Divider(height: 1, thickness: 1, color: palette.lineSoft),
                    const SizedBox(height: 14),
                    Text(
                      strings.workspacesLabel,
                      style: TextStyle(
                        color: palette.muted,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Column(
                      key: const Key('workspace_menu_list'),
                      children: [
                        for (final workspace in workspaces) ...[
                          _WorkspaceOption(
                            workspace: workspace,
                            isSelected: workspace.id ==
                                (active?.workspace?.id ??
                                    settings.activeWorkspaceId),
                            onTap: () =>
                                _selectWorkspace(context, ref, workspace),
                          ),
                          if (workspace != workspaces.last)
                            const SizedBox(height: 6),
                        ],
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],

                  Divider(height: 1, thickness: 1, color: palette.lineSoft),
                  const SizedBox(height: 16),

                  // Theme selector
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        strings.appearanceLabel,
                        style: TextStyle(
                          color: palette.muted,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ThemeModeToggle.segmented(
                        labels: ThemeModeLabels(
                          dark: strings.themeDark,
                          light: strings.themeLight,
                          system: strings.themeSystem,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Divider(height: 1, thickness: 1, color: palette.lineSoft),
                  const SizedBox(height: 12),

                  // Settings row that closes the sheet and pushes SettingsScreen
                  Semantics(
                    label: strings.openSettings,
                    button: true,
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        key: const Key('workspace_menu_settings_button'),
                        borderRadius: CompozyRadius.input,
                        onTap: () {
                          compozyHaptic();
                          final navigator = Navigator.of(context);
                          navigator.pop();
                          navigator.push(compozySettingsRoute());
                        },
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 48),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.tune, size: 20, color: palette.fg),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    strings.settingsLabel,
                                    style: TextStyle(
                                      color: palette.fgStrong,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                Icon(
                                  Icons.chevron_right,
                                  size: 20,
                                  color: palette.muted,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIdentity(
    BuildContext context,
    AsyncValue<ActiveWorkspace> activeAsync,
    ActiveWorkspace? active,
  ) {
    final palette = context.palette;
    final strings = context.strings;
    final workspace = active?.workspace;

    final String title;
    final String? subtitle;
    if (activeAsync.isLoading) {
      title = strings.loadingWorkspace;
      subtitle = null;
    } else if (workspace != null) {
      title = workspace.displayName;
      subtitle = workspace.displayName == workspace.id ? null : workspace.id;
    } else if (active?.needsSelection == true) {
      title = strings.selectWorkspaceTitle;
      subtitle = strings.selectWorkspaceSubtitle;
    } else {
      title = strings.noWorkspaceTitle;
      subtitle = strings.noWorkspaceSubtitle;
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: palette.surface2,
            borderRadius: CompozyRadius.input,
            border: Border.all(color: palette.line, width: 1),
          ),
          child: Center(
            child: Icon(
              Icons.workspaces_outlined,
              size: 18,
              color: palette.fgStrong,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                key: const Key('workspace_menu_name'),
                style: TextStyle(
                  color: palette.fgStrong,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.2,
                ),
                overflow: TextOverflow.ellipsis,
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  key: const Key('workspace_menu_id'),
                  style: TextStyle(
                    fontFamily: 'monospace',
                    color: palette.muted,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _WorkspaceOption extends StatelessWidget {
  final WorkspaceSummary workspace;
  final bool isSelected;
  final VoidCallback onTap;

  const _WorkspaceOption({
    required this.workspace,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final strings = context.strings;

    return Semantics(
      button: true,
      selected: isSelected,
      label: strings.useWorkspace(workspace.displayName),
      child: Material(
        color: isSelected ? palette.surface2 : palette.card,
        borderRadius: CompozyRadius.input,
        child: InkWell(
          key: Key('workspace_option_${workspace.id}'),
          onTap: onTap,
          borderRadius: CompozyRadius.input,
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: CompozyRadius.input,
              border: Border.all(
                color: isSelected ? palette.lineStrong : palette.line,
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        workspace.displayName,
                        style: TextStyle(
                          color: palette.fgStrong,
                          fontSize: 13.5,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.w500,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (workspace.displayName != workspace.id) ...[
                        const SizedBox(height: 2),
                        Text(
                          workspace.id,
                          style: TextStyle(
                            fontFamily: 'monospace',
                            color: palette.muted,
                            fontSize: 11,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                if (isSelected)
                  Icon(Icons.check, size: 18, color: palette.fgStrong),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
