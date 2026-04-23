import 'package:flutter/material.dart';

import '../../../core/localization/app_locale_mode.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/widgets/language_menu_button.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({
    super.key,
    required this.localeMode,
    required this.onLocaleModeChanged,
    required this.onNext,
    required this.onSkip,
  });

  final AppLocaleMode localeMode;
  final Future<void> Function(AppLocaleMode mode) onLocaleModeChanged;
  final Future<void> Function() onNext;
  final Future<void> Function() onSkip;

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  int _step = 0;

  Future<void> _handleNext() async {
    if (_step == 0) {
      setState(() {
        _step = 1;
      });
      return;
    }
    await widget.onNext();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F7),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x24000000),
                      blurRadius: 26,
                      offset: Offset(0, 10),
                    ),
                  ],
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 260),
                  switchInCurve: Curves.easeOut,
                  switchOutCurve: Curves.easeIn,
                  child: _step == 0
                      ? _WelcomeStepOne(
                          key: const ValueKey('step_0'),
                          localeMode: widget.localeMode,
                          onLocaleModeChanged: widget.onLocaleModeChanged,
                          onNext: _handleNext,
                          onSkip: widget.onSkip,
                        )
                      : _WelcomeStepTwo(
                          key: const ValueKey('step_1'),
                          localeMode: widget.localeMode,
                          onLocaleModeChanged: widget.onLocaleModeChanged,
                          onStartNow: widget.onNext,
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WelcomeStepOne extends StatelessWidget {
  const _WelcomeStepOne({
    super.key,
    required this.localeMode,
    required this.onLocaleModeChanged,
    required this.onNext,
    required this.onSkip,
  });

  final AppLocaleMode localeMode;
  final Future<void> Function(AppLocaleMode mode) onLocaleModeChanged;
  final Future<void> Function() onNext;
  final Future<void> Function() onSkip;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Stack(
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: ClipPath(
            clipper: _TopArcClipper(),
            child: Container(
              height: 124,
              color: const Color(0xFF1A6B5C).withValues(alpha: 0.1),
            ),
          ),
        ),
        Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
              child: Align(
                alignment: AlignmentDirectional.topEnd,
                child: LanguageMenuButton(
                  localeMode: localeMode,
                  onSelected: onLocaleModeChanged,
                ),
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final compact = constraints.maxHeight < 520;
                  final illustrationHeight = compact ? 180.0 : 250.0;

                  return Padding(
                    padding: const EdgeInsets.fromLTRB(26, 0, 26, 20),
                    child: Column(
                      children: [
                        SizedBox(height: compact ? 2 : 10),
                        SizedBox(
                          height: illustrationHeight,
                          child: Center(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(18),
                              child: Image.network(
                                'https://lh3.googleusercontent.com/aida-public/AB6AXuBeeUrXtVSquwqxLYa8aJbTR-vvPUofbb8wQ2pmNTHJHGCwY_I13_6S8VbiYnGr3Ok1xGUO-UIU5MvGRRCVLUujW7yUt3e0rw62Btwu6tN5xm5vlt7c5hrfnMPdiP8ZOxz62VKTjwxHRKebn_soPupHTAKr34IItUtgjmPWWV8e-rWMQOlBcEyHLlEXgF1hkICka96Yhv6JvmYohU2DrjLzB_TMUjh_4tPEgvxCG16raV8v39w5GeE3vrlmtbZ_iffPEvtINfBagplw',
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) {
                                  return Image.asset(
                                    'assets/logo.png',
                                    fit: BoxFit.contain,
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: compact ? 8 : 12),
                        Text(
                          l10n.welcomeTitle,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF0D1F1A),
                          ),
                        ),
                        SizedBox(height: compact ? 10 : 14),
                        Text(
                          l10n.welcomeSubtitle,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: const Color(0xFF5F6F6B),
                            height: 1.45,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: compact ? 12 : 18),
                        const _ProgressDots(activeStep: 0),
                        SizedBox(height: compact ? 14 : 24),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: onNext,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1A6B5C),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  l10n.next,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Icon(Icons.arrow_back_rounded),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: compact ? 6 : 12),
                        TextButton(
                          onPressed: onSkip,
                          child: Text(
                            l10n.skip,
                            style: const TextStyle(
                              color: Color(0xFF7E8E8A),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _WelcomeStepTwo extends StatelessWidget {
  const _WelcomeStepTwo({
    super.key,
    required this.localeMode,
    required this.onLocaleModeChanged,
    required this.onStartNow,
  });

  final AppLocaleMode localeMode;
  final Future<void> Function(AppLocaleMode mode) onLocaleModeChanged;
  final Future<void> Function() onStartNow;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Column(
      children: [
        SizedBox(
          height: 252,
          child: Stack(
            children: [
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFF1A6B5C).withValues(alpha: 0.1),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        colors: [
                          const Color(0xFF1A6B5C).withValues(alpha: 0.24),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                child: Align(
                  alignment: AlignmentDirectional.topEnd,
                  child: LanguageMenuButton(
                    localeMode: localeMode,
                    onSelected: onLocaleModeChanged,
                  ),
                ),
              ),
              Center(
                child: Image.network(
                  'https://lh3.googleusercontent.com/aida-public/AB6AXuD_aa6l9gGl1eWyZWtWjYjR2yoA2FPHXt58aQsqrKt6BEFBUOCYOAQB627CNUeU9vcQfuMKj5QpFQHnELbk8_O_WiBJEteA-MWfrrRUBK3o6c8No-us1wQSaMNE1Z6E0A6CWzZcm2PCuZwqtv9BAV15t59UCK45CIaFAWG2FsC4hv1txkREYPhCKsGfA21HSDI7FajkPeii2g24tAWmkM28nTavw7khdy9Bs_tuKmMGp6q9lK__Y24DYjEokwmf2p2H0xa0C8aSpRHQ',
                  width: 188,
                  height: 188,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return Image.asset(
                      'assets/logo.png',
                      width: 160,
                      height: 160,
                      fit: BoxFit.contain,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      Text(
                        l10n.featuresTitle,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF0E1816),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        l10n.featuresSubtitle,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: const Color(0xFF5B6865),
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 18),
                      _FeatureTile(
                        icon: Icons.how_to_reg_rounded,
                        title: l10n.featureAttendanceTitle,
                        subtitle: l10n.featureAttendanceSubtitle,
                      ),
                      const SizedBox(height: 10),
                      _FeatureTile(
                        icon: Icons.description_outlined,
                        title: l10n.featureRequestsTitle,
                        subtitle: l10n.featureRequestsSubtitle,
                      ),
                      const SizedBox(height: 10),
                      _FeatureTile(
                        icon: Icons.directions_car_rounded,
                        title: l10n.featureVehiclesTitle,
                        subtitle: l10n.featureVehiclesSubtitle,
                      ),
                      const SizedBox(height: 10),
                      _FeatureTile(
                        icon: Icons.account_balance_wallet_outlined,
                        title: l10n.featureFinancialTitle,
                        subtitle: l10n.featureFinancialSubtitle,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: onStartNow,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1A6B5C),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          l10n.startNow,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.arrow_back_rounded),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: onStartNow,
                  child: RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: const Color(0xFF6B7B77),
                      ),
                      children: [
                        TextSpan(text: '${l10n.alreadyHaveAccount} '),
                        TextSpan(
                          text: l10n.signIn,
                          style: const TextStyle(
                            color: Color(0xFF1A6B5C),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  height: 6,
                  width: 140,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A6B5C).withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _FeatureTile extends StatelessWidget {
  const _FeatureTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1A6B5C).withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFF1A6B5C).withValues(alpha: 0.12),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFF1A6B5C).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: const Color(0xFF1A6B5C)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF101918),
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xFF61706C),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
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

class _ProgressDots extends StatelessWidget {
  const _ProgressDots({required this.activeStep});

  final int activeStep;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _dot(isActive: activeStep == 0),
        const SizedBox(width: 8),
        _dot(isActive: activeStep == 1),
      ],
    );
  }

  Widget _dot({required bool isActive}) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      width: isActive ? 28 : 8,
      height: 8,
      decoration: BoxDecoration(
        color: isActive
            ? const Color(0xFF1A6B5C)
            : const Color(0xFF1A6B5C).withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(999),
      ),
    );
  }
}

class _TopArcClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.moveTo(0, 0);
    path.lineTo(size.width, 0);
    path.lineTo(size.width, size.height * 0.6);
    path.quadraticBezierTo(size.width * 0.5, size.height, 0, size.height * 0.6);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
