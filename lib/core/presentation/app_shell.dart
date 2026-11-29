import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../i18n/app_strings.dart';
import '../theme/compozy_theme.dart';
import '../theme/theme_mode_toggle.dart';
import '../../features/agents/presentation/agents_screen.dart';
import '../../features/automations/presentation/automations_screen.dart';
import '../../features/connection/presentation/connection_banner.dart';
import '../../features/connection/presentation/connection_status_modal.dart';
import '../../features/loops/presentation/loops_catalog_screen.dart';
import '../../features/sessions/presentation/sessions_list_screen.dart';
import 'compozy_feedback.dart';
import 'workspace_catalog.dart';
import 'workspace_menu_sheet.dart';

/// Responsive application shell adapting between mobile (< 600dp)
/// and tablet/desktop (>= 600dp) environments, strictly mirroring
/// CompozyOS visual guidelines (lockup-dark.png, lockup-light.png, hero.jpg, board.jpg).
///
/// The header carries the single connection affordance (status pill) and the
/// workspace identity resolved from the daemon — never a fabricated name.
class AppNavigationShell extends ConsumerStatefulWidget {
  const AppNavigationShell({super.key});

  @override
  ConsumerState<AppNavigationShell> createState() => _AppNavigationShellState();
}

class _AppNavigationShellState extends ConsumerState<AppNavigationShell>
    with SingleTickerProviderStateMixin {
  static const _tabTransitionDuration = Duration(milliseconds: 220);

  int _selectedIndex = 0;
  final Set<int> _visitedIndices = <int>{0};
  late final AnimationController _tabTransition;
  late final Animation<double> _tabFade;
  late final Animation<Offset> _tabSlide;
  bool _workspacePickerScheduled = false;

  @override
  void initState() {
    super.initState();
    _tabTransition = AnimationController(
      vsync: this,
      duration: _tabTransitionDuration,
      value: 1,
    );
    final curve = CurvedAnimation(
      parent: _tabTransition,
      curve: Curves.easeOutCubic,
    );
    _tabFade = Tween<double>(begin: 0.55, end: 1).animate(curve);
    _tabSlide = Tween<Offset>(
      begin: const Offset(0, 0.012),
      end: Offset.zero,
    ).animate(curve);
  }

  @override
  void dispose() {
    _tabTransition.dispose();
    super.dispose();
  }

  void _onItemTapped(int index) {
    if (index == _selectedIndex) return;
    compozyHaptic();
    setState(() {
      _selectedIndex = index;
      _visitedIndices.add(index);
    });
    _tabTransition.forward(from: 0);
  }

  void _openWorkspaceMenu() {
    compozyHaptic();
    WorkspaceMenuSheet.show(context);
  }

  /// When the daemon reports several workspaces and none is stored, open the
  /// menu with the real list once. Dismissing keeps the neutral header label.
  void _maybePromptWorkspacePicker(ActiveWorkspace? active) {
    if (active?.needsSelection != true) {
      _workspacePickerScheduled = false;
      return;
    }
    if (_workspacePickerScheduled) return;
    _workspacePickerScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      WorkspaceMenuSheet.show(context);
    });
  }

  Widget _buildBody() {
    final screens = <Widget>[
      const SessionsListScreen(),
      const AgentsScreen(),
      const LoopsCatalogScreen(),
      const AutomationsScreen(),
    ];

    // Screens are mounted on first visit and then kept alive, so each tab
    // preserves its scroll position and local state without mounting every
    // daemon-backed screen at launch.
    return IndexedStack(
      index: _selectedIndex,
      children: [
        for (var index = 0; index < screens.length; index++)
          TickerMode(
            enabled: index == _selectedIndex,
            child: _visitedIndices.contains(index)
                ? screens[index]
                : const SizedBox.shrink(),
          ),
      ],
    );
  }

  Widget _buildAnimatedBody() {
    return FadeTransition(
      key: const Key('app_tab_transition'),
      opacity: _tabFade,
      child: SlideTransition(
        position: _tabSlide,
        child: _buildBody(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final overlayStyle = isDark
        ? const SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.light,
            statusBarBrightness: Brightness.dark,
            systemStatusBarContrastEnforced: false,
          )
        : const SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.dark,
            statusBarBrightness: Brightness.light,
            systemStatusBarContrastEnforced: false,
          );

    final activeWorkspace = ref.watch(activeWorkspaceProvider);
    _maybePromptWorkspacePicker(activeWorkspace.value);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 600;

          if (isMobile) {
            return _buildMobileLayout(constraints, activeWorkspace);
          } else {
            return _buildDesktopLayout(activeWorkspace);
          }
        },
      ),
    );
  }

  String _workspaceLabel(
    BuildContext context,
    AsyncValue<ActiveWorkspace> activeWorkspace,
  ) {
    final strings = context.strings;
    return activeWorkspace.when(
      data: (active) {
        final workspace = active.workspace;
        if (workspace != null) return workspace.displayName;
        if (active.needsSelection) return strings.selectWorkspace;
        return strings.noWorkspaceSelected;
      },
      loading: () => strings.loadingWorkspace,
      error: (_, _) => strings.noWorkspaceSelected,
    );
  }

  PreferredSizeWidget _buildTopAppBar(
    AsyncValue<ActiveWorkspace> activeWorkspace,
  ) {
    final palette = context.palette;
    final strings = context.strings;
    final textScaler = MediaQuery.textScalerOf(context);
    final toolbarHeight = textScaler.scale(52.0).clamp(52.0, 72.0);
    final workspaceLabel = _workspaceLabel(context, activeWorkspace);

    return PreferredSize(
      preferredSize: Size.fromHeight(toolbarHeight),
      child: Container(
        decoration: BoxDecoration(
          color: palette.canvas,
          border: Border(
            bottom: BorderSide(color: palette.line, width: 1),
          ),
        ),
        child: AppBar(
          toolbarHeight: toolbarHeight,
          backgroundColor: Colors.transparent,
          elevation: 0,
          titleSpacing: 8,
          title: Semantics(
            label: strings.workspaceMenuSemantics,
            hint: workspaceLabel,
            button: true,
            child: Tooltip(
              message: strings.openWorkspaceMenu,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  key: const Key('app_workspace_menu_button'),
                  borderRadius: CompozyRadius.input,
                  onTap: _openWorkspaceMenu,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: 48,
                      minWidth: 48,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 8,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // CompozyOS Brand Glyph (mirrors lockup-dark.png / lockup-light.png)
                          Image.asset(
                            'assets/brand/compozy_mark.png',
                            width: 22,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) => Container(
                              width: 22,
                              height: 16,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: SweepGradient(
                                  colors: [
                                    Color(0xFF0070F3),
                                    Color(0xFF00DFD8),
                                    Color(0xFF0070F3),
                                  ],
                                ),
                              ),
                              child: Center(
                                child: Container(
                                  width: 9,
                                  height: 9,
                                  decoration: BoxDecoration(
                                    color: palette.canvas,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              workspaceLabel,
                              key: const Key('app_workspace_name'),
                              style: TextStyle(
                                color: palette.fgStrong,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                letterSpacing: -0.2,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.keyboard_arrow_down,
                            size: 16,
                            color: palette.muted,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          actions: [
            ThemeModeToggle(
              key: const Key('app_shell_theme_toggle'),
              labels: ThemeModeLabels(
                dark: strings.themeDark,
                light: strings.themeLight,
                system: strings.themeSystem,
                switchToDark: strings.themeSwitchToDark,
                switchToLight: strings.themeSwitchToLight,
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Center(
                child: ConnectionStatusPill(
                  key: const Key('app_connection_pill'),
                  onTap: () => showConnectionStatusModal(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMobileLayout(
    BoxConstraints constraints,
    AsyncValue<ActiveWorkspace> activeWorkspace,
  ) {
    final palette = context.palette;
    final strings = context.strings;
    final textScaler = MediaQuery.textScalerOf(context);
    final scale = textScaler.scale(1.0);
    final isNarrowOrScaled = constraints.maxWidth <= 340 || scale >= 1.25;
    final double labelFontSize = isNarrowOrScaled ? 9.5 : 11.0;
    final double labelLetterSpacing = isNarrowOrScaled ? -0.4 : 0.1;

    return Scaffold(
      backgroundColor: palette.desk,
      appBar: _buildTopAppBar(activeWorkspace),
      body: _buildAnimatedBody(),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: palette.canvas,
          border: Border(
            top: BorderSide(color: palette.line, width: 1),
          ),
        ),
        child: BottomNavigationBar(
          key: const Key('app_bottom_nav_bar'),
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          backgroundColor: palette.canvas,
          selectedItemColor: palette.fgStrong,
          unselectedItemColor: palette.subtle,
          selectedFontSize: labelFontSize,
          unselectedFontSize: labelFontSize,
          selectedLabelStyle: TextStyle(
            fontWeight: FontWeight.w600,
            letterSpacing: labelLetterSpacing,
          ),
          unselectedLabelStyle: TextStyle(
            fontWeight: FontWeight.w400,
            letterSpacing: labelLetterSpacing,
          ),
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          items: [
            BottomNavigationBarItem(
              icon: const Padding(
                padding: EdgeInsets.only(bottom: 2),
                child: Icon(Icons.chat_bubble_outline, size: 20),
              ),
              activeIcon: const _NavPill(icon: Icons.chat_bubble),
              label: strings.navSessions,
              tooltip: strings.navSessions,
            ),
            BottomNavigationBarItem(
              icon: const Padding(
                padding: EdgeInsets.only(bottom: 2),
                child: Icon(Icons.hub_outlined, size: 20),
              ),
              activeIcon: const _NavPill(icon: Icons.hub),
              label: strings.navAgents,
              tooltip: strings.navAgents,
            ),
            BottomNavigationBarItem(
              icon: const Padding(
                padding: EdgeInsets.only(bottom: 2),
                child: Icon(Icons.all_inclusive, size: 20),
              ),
              activeIcon: const _NavPill(icon: Icons.all_inclusive),
              label: strings.navLoops,
              tooltip: strings.navLoops,
            ),
            BottomNavigationBarItem(
              icon: const Padding(
                padding: EdgeInsets.only(bottom: 2),
                child: Icon(Icons.schedule_outlined, size: 20),
              ),
              activeIcon: const _NavPill(icon: Icons.schedule),
              label: strings.navAutomations,
              tooltip: strings.navAutomations,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDesktopLayout(AsyncValue<ActiveWorkspace> activeWorkspace) {
    final palette = context.palette;
    final strings = context.strings;

    return Scaffold(
      backgroundColor: palette.desk,
      appBar: _buildTopAppBar(activeWorkspace),
      body: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              color: palette.canvas,
              border: Border(
                right: BorderSide(color: palette.line, width: 1),
              ),
            ),
            child: NavigationRail(
              key: const Key('app_navigation_rail'),
              selectedIndex: _selectedIndex,
              onDestinationSelected: _onItemTapped,
              backgroundColor: palette.canvas,
              indicatorColor: palette.elevated,
              minWidth: 64,
              destinations: [
                NavigationRailDestination(
                  icon: const Icon(Icons.chat_bubble_outline),
                  selectedIcon: Icon(Icons.chat_bubble, color: palette.fgStrong),
                  label: Text(strings.navSessions),
                ),
                NavigationRailDestination(
                  icon: const Icon(Icons.hub_outlined),
                  selectedIcon: Icon(Icons.hub, color: palette.fgStrong),
                  label: Text(strings.navAgents),
                ),
                NavigationRailDestination(
                  icon: const Icon(Icons.all_inclusive),
                  selectedIcon: Icon(Icons.all_inclusive, color: palette.fgStrong),
                  label: Text(strings.navLoops),
                ),
                NavigationRailDestination(
                  icon: const Icon(Icons.schedule_outlined),
                  selectedIcon: Icon(Icons.schedule, color: palette.fgStrong),
                  label: Text(strings.navAutomations),
                ),
              ],
            ),
          ),
          Expanded(child: _buildAnimatedBody()),
        ],
      ),
    );
  }
}

/// Navigation indicator pill styling for active bottom navigation items.
class _NavPill extends StatelessWidget {
  final IconData icon;

  const _NavPill({required this.icon});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      margin: const EdgeInsets.only(bottom: 2),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
      decoration: BoxDecoration(
        color: palette.elevated,
        borderRadius: CompozyRadius.pill,
        border: Border.all(color: palette.line, width: 1),
      ),
      child: Icon(
        icon,
        size: 18,
        color: palette.fgStrong,
      ),
    );
  }
}

/// Backward compatibility alias.
typedef AppShell = AppNavigationShell;
