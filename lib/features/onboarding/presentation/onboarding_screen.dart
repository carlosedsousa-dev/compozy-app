import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/app_strings.dart';
import '../../../core/presentation/compozy_feedback.dart';
import '../../../core/theme/compozy_theme.dart';

/// First-run introduction to CompozyOS and this client.
///
/// Three pages, animated horizontally, with a page indicator, Skip and a
/// primary action. The last page hands the user to the daemon connection gate.
/// The same screen is reused from Settings ("Replay onboarding"), where the
/// closing actions return to Settings instead of continuing to the gate.
class OnboardingScreen extends StatefulWidget {
  /// Called when the user skips, finishes, or closes the replay.
  final VoidCallback onFinished;

  /// Replay mode changes the closing labels: Skip becomes Close and the last
  /// action becomes Done, because there is no gate to continue into.
  final bool replay;

  const OnboardingScreen({
    super.key,
    required this.onFinished,
    this.replay = false,
  });

  static const int pageCount = 3;
  static const Duration pageTransition = Duration(milliseconds: 300);

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int index) {
    if (index < 0 || index >= OnboardingScreen.pageCount) return;
    compozyHaptic();
    _controller.animateToPage(
      index,
      duration: OnboardingScreen.pageTransition,
      curve: Curves.easeOutCubic,
    );
  }

  void _advance() {
    if (_index == OnboardingScreen.pageCount - 1) {
      widget.onFinished();
      return;
    }
    _goTo(_index + 1);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final strings = context.strings;

    return Scaffold(
      key: const Key('onboarding_screen'),
      backgroundColor: palette.canvas,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeader(context, strings),
                Expanded(
                  child: PageView(
                    key: const Key('onboarding_page_view'),
                    controller: _controller,
                    onPageChanged: (index) {
                      compozyHaptic();
                      setState(() => _index = index);
                    },
                    children: [
                      _PageShell(
                        key: const Key('onboarding_page_0'),
                        child: _buildWhatIsPage(context, strings),
                      ),
                      _PageShell(
                        key: const Key('onboarding_page_1'),
                        child: _buildClientPage(context, strings),
                      ),
                      _PageShell(
                        key: const Key('onboarding_page_2'),
                        child: _buildConnectPage(context, strings),
                      ),
                    ],
                  ),
                ),
                _buildFooter(context, strings),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppStrings strings) {
    final palette = context.palette;
    final skipLabel =
        widget.replay ? strings.onboardingClose : strings.onboardingSkip;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 8, 0),
      child: Row(
        children: [
          Image.asset(
            'assets/brand/compozy_mark.png',
            width: 24,
            height: 24,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) => Icon(
              Icons.blur_circular,
              size: 24,
              color: palette.fgStrong,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'CompozyOS',
              key: const Key('onboarding_brand'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: palette.fgStrong,
                fontSize: 15,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.2,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Semantics(
            button: true,
            label: widget.replay ? skipLabel : strings.onboardingSkipSemantics,
            child: TextButton(
              key: const Key('onboarding_skip'),
              onPressed: widget.onFinished,
              style: TextButton.styleFrom(
                foregroundColor: palette.muted,
                minimumSize: const Size(48, 48),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                shape: const RoundedRectangleBorder(
                  borderRadius: CompozyRadius.pill,
                ),
              ),
              child: Text(
                skipLabel,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context, AppStrings strings) {
    final palette = context.palette;
    final isLast = _index == OnboardingScreen.pageCount - 1;
    final label = isLast
        ? (widget.replay ? strings.onboardingDone : strings.onboardingConnect)
        : strings.onboardingNext;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            label: strings.onboardingPageSemantics(
              _index + 1,
              OnboardingScreen.pageCount,
            ),
            child: Row(
              key: const Key('onboarding_indicator'),
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var page = 0; page < OnboardingScreen.pageCount; page++)
                  AnimatedContainer(
                    key: Key('onboarding_indicator_dot_$page'),
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    width: page == _index ? 22 : 6,
                    height: 6,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      color: page == _index
                          ? palette.fgStrong
                          : palette.lineStrong,
                      borderRadius: CompozyRadius.pill,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            key: const Key('onboarding_next'),
            onPressed: _advance,
            style: ElevatedButton.styleFrom(
              backgroundColor: palette.primary,
              foregroundColor: palette.primaryInk,
              elevation: 0,
              minimumSize: const Size(double.infinity, 48),
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 14,
              ),
              shape: const RoundedRectangleBorder(
                borderRadius: CompozyRadius.pill,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  isLast && !widget.replay
                      ? Icons.cable_outlined
                      : Icons.arrow_forward,
                  size: 18,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWhatIsPage(BuildContext context, AppStrings strings) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _PageBadge(icon: Icons.dns_outlined),
        const SizedBox(height: 24),
        _PageTitle(text: strings.onboardingPage1Title),
        const SizedBox(height: 12),
        _PageBody(text: strings.onboardingPage1Body),
        const SizedBox(height: 24),
        _Bullet(text: strings.onboardingPage1Point1),
        _Bullet(text: strings.onboardingPage1Point2),
        _Bullet(text: strings.onboardingPage1Point3),
      ],
    );
  }

  Widget _buildClientPage(BuildContext context, AppStrings strings) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _PageBadge(icon: Icons.dashboard_customize_outlined),
        const SizedBox(height: 24),
        _PageTitle(text: strings.onboardingPage2Title),
        const SizedBox(height: 12),
        _PageBody(text: strings.onboardingPage2Body),
        const SizedBox(height: 20),
        _FeatureRow(
          icon: Icons.chat_bubble_outline,
          title: strings.navSessions,
          body: strings.onboardingSessionsBody,
        ),
        _FeatureRow(
          icon: Icons.hub_outlined,
          title: strings.navAgents,
          body: strings.onboardingAgentsBody,
        ),
        _FeatureRow(
          icon: Icons.all_inclusive,
          title: strings.navLoops,
          body: strings.onboardingLoopsBody,
        ),
        _FeatureRow(
          icon: Icons.schedule_outlined,
          title: strings.navAutomations,
          body: strings.onboardingAutomationsBody,
        ),
      ],
    );
  }

  Widget _buildConnectPage(BuildContext context, AppStrings strings) {
    final palette = context.palette;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _PageBadge(icon: Icons.cable_outlined),
        const SizedBox(height: 24),
        _PageTitle(text: strings.onboardingPage3Title),
        const SizedBox(height: 12),
        _PageBody(text: strings.onboardingPage3Body),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: palette.card,
            borderRadius: CompozyRadius.card,
            border: Border.all(color: palette.line, width: 1),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, size: 18, color: palette.muted),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  strings.onboardingPage3Note,
                  style: TextStyle(
                    color: palette.muted,
                    fontSize: 13,
                    height: 1.45,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Scrollable page shell: content stays centered on tall viewports and
/// scrolls instead of overflowing on short ones or with large text.
class _PageShell extends StatelessWidget {
  final Widget child;

  const _PageShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight > 40
                  ? constraints.maxHeight - 40
                  : 0,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: child,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PageBadge extends StatelessWidget {
  final IconData icon;

  const _PageBadge({required this.icon});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: palette.card,
          borderRadius: CompozyRadius.card,
          border: Border.all(color: palette.line, width: 1),
        ),
        child: Center(
          child: Icon(icon, size: 26, color: palette.fgStrong),
        ),
      ),
    );
  }
}

class _PageTitle extends StatelessWidget {
  final String text;

  const _PageTitle({required this.text});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textScaler = MediaQuery.textScalerOf(context);

    return Text(
      text,
      style: TextStyle(
        color: palette.fgStrong,
        fontSize: textScaler.scale(26),
        fontWeight: FontWeight.w700,
        letterSpacing: -0.6,
        height: 1.15,
      ),
    );
  }
}

class _PageBody extends StatelessWidget {
  final String text;

  const _PageBody({required this.text});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textScaler = MediaQuery.textScalerOf(context);

    return Text(
      text,
      style: TextStyle(
        color: palette.muted,
        fontSize: textScaler.scale(14.5),
        height: 1.5,
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  final String text;

  const _Bullet({required this.text});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(Icons.check, size: 16, color: palette.success),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: palette.fg,
                fontSize: 13.5,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;

  const _FeatureRow({
    required this.icon,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: palette.card,
              borderRadius: CompozyRadius.input,
              border: Border.all(color: palette.line, width: 1),
            ),
            child: Center(
              child: Icon(icon, size: 16, color: palette.fgStrong),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: palette.fgStrong,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  body,
                  style: TextStyle(
                    color: palette.muted,
                    fontSize: 12.5,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
