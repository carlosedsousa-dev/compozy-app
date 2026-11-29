import 'package:material_ui/material_ui.dart';

import '../../../core/i18n/app_strings.dart';
import '../../../core/presentation/compozy_feedback.dart';
import '../../../core/theme/compozy_theme.dart';

/// First-run introduction to CompozyOS and this client.
///
/// Two steps, not a carousel: a branded welcome with a single "Start" action,
/// then the connection guide that lays out the real flow in three ordered
/// steps before handing the user to the daemon connection gate.
///
/// The same screen is reused from Settings ("How to connect"), where [replay]
/// starts on the guide and closing returns to Settings.
class OnboardingScreen extends StatefulWidget {
  /// Called when the user finishes the flow, or closes the replay.
  final VoidCallback onFinished;

  /// Replay mode starts on the guide, replaces the back affordance with Close,
  /// and labels the last action "Done", because there is no gate to continue
  /// into and no welcome screen to return to.
  final bool replay;

  const OnboardingScreen({
    super.key,
    required this.onFinished,
    this.replay = false,
  });

  static const Duration stepTransition = Duration(milliseconds: 260);

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late bool _showGuide = widget.replay;

  void _openGuide() {
    compozyHaptic();
    setState(() => _showGuide = true);
  }

  void _backToWelcome() {
    compozyHaptic();
    setState(() => _showGuide = false);
  }

  void _finish() {
    compozyHaptic();
    widget.onFinished();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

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
                if (_showGuide) _buildGuideHeader(context),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: OnboardingScreen.stepTransition,
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 0.02),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      );
                    },
                    child: _showGuide ? _buildGuide() : _buildWelcome(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGuideHeader(BuildContext context) {
    final palette = context.palette;
    final strings = context.strings;

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
      child: Row(
        children: [
          Semantics(
            button: true,
            label: widget.replay
                ? strings.onboardingClose
                : strings.onboardingGuideBack,
            child: IconButton(
              key: Key(
                widget.replay ? 'onboarding_close' : 'onboarding_guide_back',
              ),
              onPressed: widget.replay ? _finish : _backToWelcome,
              tooltip: widget.replay
                  ? strings.onboardingClose
                  : strings.onboardingGuideBack,
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              icon: Icon(
                widget.replay ? Icons.close : Icons.arrow_back,
                size: 20,
                color: palette.muted,
              ),
            ),
          ),
          const SizedBox(width: 4),
          Image.asset(
            'assets/brand/compozy_mark.png',
            width: 20,
            height: 20,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) => Icon(
              Icons.blur_circular,
              size: 20,
              color: palette.fgStrong,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'CompozyOS',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: palette.fgStrong,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.2,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcome() {
    final strings = context.strings;

    return _StepShell(
      key: const Key('onboarding_welcome'),
      footer: _PrimaryAction(
        actionKey: const Key('onboarding_start'),
        label: strings.onboardingStart,
        icon: Icons.arrow_forward,
        onPressed: _openGuide,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(child: _BrandMark()),
          const SizedBox(height: 28),
          _PageTitle(text: strings.onboardingWelcomeTitle, centered: true),
          const SizedBox(height: 12),
          _PageBody(text: strings.onboardingWelcomeBody, centered: true),
        ],
      ),
    );
  }

  Widget _buildGuide() {
    final strings = context.strings;

    return _StepShell(
      key: const Key('onboarding_guide'),
      footer: _PrimaryAction(
        actionKey: const Key('onboarding_finish'),
        label: widget.replay
            ? strings.onboardingDone
            : strings.onboardingContinue,
        icon: widget.replay ? Icons.check : Icons.arrow_forward,
        onPressed: _finish,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _GuideBadge(),
          const SizedBox(height: 20),
          _PageTitle(text: strings.onboardingGuideTitle),
          const SizedBox(height: 10),
          _PageBody(text: strings.onboardingGuideBody),
          const SizedBox(height: 24),
          _GuideStep(
            stepKey: const Key('onboarding_guide_step_1'),
            number: '1',
            title: strings.onboardingGuideStep1Title,
            body: strings.onboardingGuideStep1Body,
          ),
          _GuideStep(
            stepKey: const Key('onboarding_guide_step_2'),
            number: '2',
            title: strings.onboardingGuideStep2Title,
            body: strings.onboardingGuideStep2Body,
          ),
          _GuideStep(
            stepKey: const Key('onboarding_guide_step_3'),
            number: '3',
            title: strings.onboardingGuideStep3Title,
            body: strings.onboardingGuideStep3Body,
          ),
        ],
      ),
    );
  }
}

/// Step shell: the body scrolls (and stays centered on tall viewports) while
/// the primary action stays pinned and reachable, even on short viewports or
/// with large text.
class _StepShell extends StatelessWidget {
  final Widget child;
  final Widget footer;

  const _StepShell({super.key, required this.child, required this.footer});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight > 24
                        ? constraints.maxHeight - 24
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
          ),
        ),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
              child: footer,
            ),
          ),
        ),
      ],
    );
  }
}

/// The product mark, shown once at full size on the welcome step.
class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      key: const Key('onboarding_brand_mark'),
      width: 88,
      height: 88,
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: CompozyRadius.card,
        border: Border.all(color: palette.line, width: 1),
      ),
      padding: const EdgeInsets.all(16),
      child: Image.asset(
        'assets/brand/compozy_mark.png',
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => Icon(
          Icons.blur_circular,
          size: 40,
          color: palette.fgStrong,
        ),
      ),
    );
  }
}

class _GuideBadge extends StatelessWidget {
  const _GuideBadge();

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
          child: Icon(Icons.cable_outlined, size: 26, color: palette.fgStrong),
        ),
      ),
    );
  }
}

class _PageTitle extends StatelessWidget {
  final String text;
  final bool centered;

  const _PageTitle({required this.text, this.centered = false});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Text(
      text,
      textAlign: centered ? TextAlign.center : TextAlign.start,
      style: TextStyle(
        color: palette.fgStrong,
        fontSize: 26,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.6,
        height: 1.15,
      ),
    );
  }
}

class _PageBody extends StatelessWidget {
  final String text;
  final bool centered;

  const _PageBody({required this.text, this.centered = false});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Text(
      text,
      textAlign: centered ? TextAlign.center : TextAlign.start,
      style: TextStyle(
        color: palette.muted,
        fontSize: 14.5,
        height: 1.5,
      ),
    );
  }
}

/// One ordered step of the connection guide: number, title, explanation.
class _GuideStep extends StatelessWidget {
  final Key stepKey;
  final String number;
  final String title;
  final String body;

  const _GuideStep({
    required this.stepKey,
    required this.number,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Padding(
      key: stepKey,
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: palette.surface2,
              borderRadius: CompozyRadius.pill,
              border: Border.all(color: palette.line, width: 1),
            ),
            child: Center(
              child: Text(
                number,
                style: TextStyle(
                  color: palette.fgStrong,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'monospace',
                ),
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
                  style: TextStyle(
                    color: palette.fgStrong,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  body,
                  style: TextStyle(
                    color: palette.muted,
                    fontSize: 13,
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

/// The single primary action of a step: full-width monochrome pill.
class _PrimaryAction extends StatelessWidget {
  final Key actionKey;
  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  const _PrimaryAction({
    required this.actionKey,
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return ElevatedButton(
      key: actionKey,
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: palette.primary,
        foregroundColor: palette.primaryInk,
        elevation: 0,
        minimumSize: const Size(double.infinity, 48),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: const RoundedRectangleBorder(
          borderRadius: CompozyRadius.pill,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Icon(icon, size: 18),
        ],
      ),
    );
  }
}
