import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/app_strings.dart';
import '../../../core/presentation/widgets/compozy_empty_state.dart';
import '../../../core/presentation/widgets/compozy_error_state.dart';
import '../../../core/presentation/widgets/compozy_skeleton.dart';
import '../../../core/theme/compozy_theme.dart';
import '../data/session_repository_impl.dart';
import '../domain/models/session.dart';
import 'session_chat_screen.dart';
import 'widgets/session_badges.dart';

/// Attention is either the lifecycle state or a pending clarification/approval
/// the daemon attached to the session payload.
bool _sessionNeedsAttention(Session session) =>
    isSessionAwaitingUser(session.state) || session.hasPendingAttention;

/// Screen displaying the list of starting/active/stopping/stopped CompozyOS
/// sessions strictly styled after board.jpg and hero.jpg, with "Needs you"
/// attention triage, search filtering, and theme-aware design tokens.
class SessionsListScreen extends ConsumerStatefulWidget {
  final ValueChanged<Session>? onSessionTap;

  const SessionsListScreen({
    super.key,
    this.onSessionTap,
  });

  @override
  ConsumerState<SessionsListScreen> createState() => _SessionsListScreenState();
}

class _SessionsListScreenState extends ConsumerState<SessionsListScreen> {
  late final TextEditingController _searchController;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final selectedFilter = ref.watch(sessionFilterProvider);
    final sessionsAsync = ref.watch(sessionsProvider);

    return Scaffold(
      backgroundColor: palette.desk,
      body: Column(
        children: [
          // Search Field
          _buildSearchField(palette),

          // Filter row
          _buildFilterRow(context, ref, palette, selectedFilter),

          // Main list area with pull-to-refresh
          Expanded(
            child: RefreshIndicator(
              key: const Key('sessions_refresh_indicator'),
              color: palette.fgStrong,
              backgroundColor: palette.elevated,
              onRefresh: () async {
                ref.invalidate(sessionsProvider);
                await ref.read(sessionsProvider.future);
              },
              child: sessionsAsync.when(
                loading: () => const CompozySkeletonList(
                  itemCount: 5,
                  itemHeight: 96,
                ),
                error: (error, stack) => CompozyErrorState(
                  title: context.strings.sessionsLoadErrorTitle,
                  message: context.strings.sessionsLoadErrorBody,
                  details: error.toString(),
                  onRetry: () => ref.invalidate(sessionsProvider),
                ),
                data: (sessions) {
                  // 1. Filter by category chip
                  final chipFiltered = sessions.where((s) {
                    final normalized = selectedFilter.toLowerCase();
                    if (normalized == 'all') return true;
                    if (normalized == 'needs you' || normalized == 'needs_you') {
                      return _sessionNeedsAttention(s);
                    }
                    return s.state.toLowerCase() == normalized;
                  }).toList();

                  // 2. Filter by search query
                  final query = _searchQuery.trim().toLowerCase();
                  final searchFiltered = query.isEmpty
                      ? chipFiltered
                      : chipFiltered.where((s) {
                          return s.name.toLowerCase().contains(query) ||
                              s.agent.toLowerCase().contains(query) ||
                              s.id.toLowerCase().contains(query);
                        }).toList();

                  // 3. Sort: "Needs you" attention items first, then chronological
                  final sortedSessions = List<Session>.from(searchFiltered);
                  sortedSessions.sort((a, b) {
                    final aNeeds = _sessionNeedsAttention(a);
                    final bNeeds = _sessionNeedsAttention(b);
                    if (aNeeds && !bNeeds) return -1;
                    if (!aNeeds && bNeeds) return 1;
                    return b.updatedAt.compareTo(a.updatedAt);
                  });

                  if (sortedSessions.isEmpty) {
                    return _buildEmptyState(
                      query: query,
                      filter: selectedFilter,
                      hasAnySessions: sessions.isNotEmpty,
                    );
                  }

                  return _buildSessionList(sortedSessions);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField(CompozyPalette palette) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 2),
      child: Container(
        decoration: BoxDecoration(
          color: palette.card,
          borderRadius: CompozyRadius.input,
          border: Border.all(color: palette.line, width: 1),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            Icon(Icons.search, size: 18, color: palette.muted),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                key: const Key('sessions_search_field'),
                controller: _searchController,
                style: TextStyle(color: palette.fg, fontSize: 13),
                cursorColor: palette.fgStrong,
                decoration: InputDecoration(
                  hintText: context.strings.sessionsSearchHint,
                  hintStyle: TextStyle(color: palette.subtle, fontSize: 13),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                ),
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                  });
                },
              ),
            ),
            if (_searchQuery.isNotEmpty)
              Semantics(
                button: true,
                label: context.strings.sessionsSearchClearSemantics,
                child: IconButton(
                  key: const Key('sessions_search_clear_button'),
                  icon: Icon(Icons.clear, size: 16, color: palette.muted),
                  tooltip: context.strings.sessionsClearSearch,
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  onPressed: () {
                    _searchController.clear();
                    setState(() {
                      _searchQuery = '';
                    });
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterRow(
    BuildContext context,
    WidgetRef ref,
    CompozyPalette palette,
    String selectedFilter,
  ) {
    final strings = context.strings;

    // Every chip except the attention-driven "Needs you" maps to a real
    // CompozyOS 0.8.0 lifecycle state: starting|active|stopping|stopped.
    // The value stays canonical (it drives the provider and the widget key);
    // only the label is localized.
    final filters = [
      (value: 'All', label: strings.sessionsFilterAll),
      (value: 'Needs you', label: strings.sessionsFilterNeedsYou),
      (value: 'Active', label: strings.sessionsFilterActive),
      (value: 'Starting', label: strings.sessionsFilterStarting),
      (value: 'Stopping', label: strings.sessionsFilterStopping),
      (value: 'Stopped', label: strings.sessionsFilterStopped),
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: filters.map((filter) {
            final isSelected =
                selectedFilter.toLowerCase() == filter.value.toLowerCase();
            final isNeedsYouChip = filter.value == 'Needs you';

            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                key: Key(
                  'filter_chip_${filter.value.toLowerCase().replaceAll(' ', '_')}',
                ),
                label: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isNeedsYouChip) ...[
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: palette.accent,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                    ],
                    Text(filter.label),
                  ],
                ),
                selected: isSelected,
                selectedColor: isNeedsYouChip
                    ? palette.accent.withValues(alpha: 0.16)
                    : palette.elevated,
                backgroundColor: palette.card,
                side: BorderSide(
                  color: isSelected
                      ? (isNeedsYouChip
                          ? palette.accent.withValues(alpha: 0.5)
                          : palette.lineStrong)
                      : palette.line,
                  width: 1,
                ),
                shape: const RoundedRectangleBorder(
                  borderRadius: CompozyRadius.pill,
                ),
                labelStyle: TextStyle(
                  color: isSelected
                      ? (isNeedsYouChip ? palette.accent : palette.fgStrong)
                      : palette.muted,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  fontSize: 13,
                ),
                onSelected: (selected) {
                  if (selected) {
                    ref.read(sessionFilterProvider.notifier).state =
                        filter.value;
                  }
                },
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildSessionList(List<Session> sessions) {
    return ListView.separated(
      key: const Key('sessions_list_view'),
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      itemCount: sessions.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final session = sessions[index];
        return _SessionCard(
          session: session,
          onTap: () {
            if (widget.onSessionTap != null) {
              widget.onSessionTap!(session);
            } else {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => SessionChatScreen(session: session),
                ),
              );
            }
          },
        );
      },
    );
  }

  Widget _buildEmptyState({
    required String query,
    required String filter,
    required bool hasAnySessions,
  }) {
    if (query.isNotEmpty) {
      final strings = context.strings;
      return CompozyEmptyState(
        icon: Icons.search_off_outlined,
        title: strings.sessionsNoMatchTitle,
        message: strings.sessionsNoMatchBody(query),
        actionLabel: strings.sessionsClearSearch,
        onAction: () {
          _searchController.clear();
          setState(() {
            _searchQuery = '';
          });
        },
      );
    }

    final strings = context.strings;
    if (filter != 'All') {
      return CompozyEmptyState(
        icon: Icons.filter_alt_off_outlined,
        title: strings.sessionsNoSessionsTitle,
        message: strings.sessionsNoSessionsForState(
          _filterLabel(strings, filter),
        ),
        actionLabel: strings.sessionsClearFilter,
        onAction: () {
          ref.read(sessionFilterProvider.notifier).state = 'All';
        },
      );
    }

    return CompozyEmptyState(
      icon: Icons.chat_bubble_outline,
      title: strings.sessionsNoSessionsTitle,
      message: strings.sessionsEmptyBody,
      actionLabel: strings.sessionsRefresh,
      onAction: () {
        ref.invalidate(sessionsProvider);
      },
    );
  }

  /// Localized label for a canonical filter value.
  String _filterLabel(AppStrings strings, String value) {
    switch (value) {
      case 'Needs you':
        return strings.sessionsFilterNeedsYou;
      case 'Active':
        return strings.sessionsFilterActive;
      case 'Starting':
        return strings.sessionsFilterStarting;
      case 'Stopping':
        return strings.sessionsFilterStopping;
      case 'Stopped':
        return strings.sessionsFilterStopped;
      default:
        return strings.sessionsFilterAll;
    }
  }
}

/// Visual card representing one session in the list, strictly mirroring board.jpg.
/// Prominently prioritizes session name and "Needs you" attention triage.
class _SessionCard extends StatelessWidget {
  final Session session;
  final VoidCallback? onTap;

  const _SessionCard({
    required this.session,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isNeedsYou = _sessionNeedsAttention(session);
    final showsPendingBadge =
        session.hasPendingAttention && !isSessionAwaitingUser(session.state);

    return Container(
      key: Key('session_card_${session.id}'),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: CompozyRadius.card,
        border: Border.all(
          color: isNeedsYou
              ? palette.accent.withValues(alpha: 0.40)
              : palette.line,
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: CompozyRadius.card,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Primary Line: Session Name prominently in high contrast + State badge
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        session.name,
                        style: TextStyle(
                          color: palette.fgStrong,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.1,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (showsPendingBadge) ...[
                      Container(
                        key: Key('session_needs_you_badge_${session.id}'),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: palette.accent.withValues(alpha: 0.12),
                          borderRadius: CompozyRadius.pill,
                          border: Border.all(
                            color: palette.accent.withValues(alpha: 0.40),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: palette.accent,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              context.strings.sessionsNeedsYou,
                              style: TextStyle(
                                color: palette.accent,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    StateBadge(state: session.state),
                  ],
                ),
                const SizedBox(height: 12),

                // Bottom Footer: Agent Avatar + Agent badge + demoted Monospace session.id + Relative timestamp
                Row(
                  children: [
                    AgentAvatar(
                      agent: session.agent,
                      state: session.state,
                      size: 22,
                    ),
                    const SizedBox(width: 8),
                    AgentBadge(agent: session.agent),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        session.id,
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          color: palette.subtle,
                          fontSize: 11,
                          fontFamily: 'monospace',
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _formatRelativeTime(context, session.updatedAt),
                      style: TextStyle(
                        color: palette.muted,
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatRelativeTime(BuildContext context, DateTime dateTime) {
    final strings = context.strings;
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.isNegative || difference.inSeconds < 45) {
      return strings.sessionsJustNow;
    } else if (difference.inMinutes < 60) {
      return strings.sessionsMinutesAgo(difference.inMinutes);
    } else if (difference.inHours < 24) {
      return strings.sessionsHoursAgo(difference.inHours);
    } else {
      return strings.sessionsDaysAgo(difference.inDays);
    }
  }
}
