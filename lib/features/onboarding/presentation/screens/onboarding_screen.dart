import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/motion_policy.dart';
import '../../../../core/widgets/gradient_pill_button.dart';
import '../../../../core/widgets/logo_mark.dart';
import '../../../../core/widgets/press_scale.dart';
import '../../../../core/widgets/soft_aurora_backdrop.dart';
import '../../../../core/widgets/state_entrance.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../providers/onboarding_providers.dart';

/// Data satu halaman onboarding.
class OnboardingSlideData {
  const OnboardingSlideData({
    required this.asset,
    required this.title,
    required this.body,
  });

  final String asset;
  final String title;
  final String body;
}

/// Layar sambutan tiga halaman sebelum masuk.
///
/// Tampil sekali per instalasi untuk pengguna yang belum masuk. "Lewati" dan
/// "Mulai sekarang" sama-sama menandai onboarding selesai; router yang
/// mengalihkan ke layar masuk, jadi layar ini tidak perlu tahu tujuan akhir.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _controller = PageController();

  int _index = 0;

  List<OnboardingSlideData> _slides(AppLocalizations l10n) => [
    OnboardingSlideData(
      asset: kOnboardingIllustrationAssets[0],
      title: l10n.onboardingSlide1Title,
      body: l10n.onboardingSlide1Body,
    ),
    OnboardingSlideData(
      asset: kOnboardingIllustrationAssets[1],
      title: l10n.onboardingSlide2Title,
      body: l10n.onboardingSlide2Body,
    ),
    OnboardingSlideData(
      asset: kOnboardingIllustrationAssets[2],
      title: l10n.onboardingSlide3Title,
      body: l10n.onboardingSlide3Body,
    ),
  ];

  bool get _isLast => _index == kOnboardingIllustrationAssets.length - 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() =>
      ref.read(onboardingCompletedProvider.notifier).complete();

  Future<void> _next() async {
    if (_isLast) {
      await _finish();
      return;
    }
    await _controller.nextPage(
      duration: MotionPolicy.duration(context, DesignTokens.animationSlow),
      curve: MotionPolicy.curve(context),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final slides = _slides(l10n);

    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop || _index == 0) return;
        // Kembali di halaman 2/3 berarti mundur satu halaman, bukan keluar
        // aplikasi.
        _controller.previousPage(
          duration: MotionPolicy.duration(context, DesignTokens.animationSlow),
          curve: MotionPolicy.curve(context),
        );
      },
      child: Scaffold(
        backgroundColor: BrandColors.background,
        body: Stack(
          fit: StackFit.expand,
          children: [
            const SoftAuroraBackdrop(wave: false),
            StateEntrance(
              child: SafeArea(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final compact = constraints.maxHeight < 700;
                    return Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            DesignTokens.spacePage,
                            DesignTokens.spaceSm,
                            DesignTokens.spacePage,
                            0,
                          ),
                          child: Row(
                            children: [
                              const LogoMark(size: 26),
                              const SizedBox(width: DesignTokens.spaceSm),
                              Text(
                                l10n.appTitle,
                                style: textTheme.labelLarge?.copyWith(
                                  letterSpacing:
                                      DesignTokens.letterSpacingBrand,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const Spacer(),
                              // Tombol lewati hanya di halaman awal; halaman
                              // terakhir memakai CTA penuh agar tidak ada dua
                              // ajakan yang bersaing.
                              AnimatedOpacity(
                                duration: MotionPolicy.duration(
                                  context,
                                  DesignTokens.animationFast,
                                ),
                                opacity: _isLast ? 0 : 1,
                                child: IgnorePointer(
                                  ignoring: _isLast,
                                  child: TextButton(
                                    onPressed: _finish,
                                    child: Text(l10n.onboardingSkip),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: PageView.builder(
                            controller: _controller,
                            itemCount: slides.length,
                            onPageChanged: (value) =>
                                setState(() => _index = value),
                            itemBuilder: (context, index) => _OnboardingPage(
                              slide: slides[index],
                              compact: compact,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            DesignTokens.spacePage,
                            DesignTokens.spaceMd,
                            DesignTokens.spacePage,
                            DesignTokens.spacePage,
                          ),
                          child: Column(
                            children: [
                              Semantics(
                                liveRegion: true,
                                label: l10n.onboardingPageIndicator(
                                  _index + 1,
                                  slides.length,
                                ),
                                child: ExcludeSemantics(
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      for (var i = 0; i < slides.length; i++)
                                        _Dot(active: i == _index),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: DesignTokens.spaceLg),
                              if (_isLast)
                                SizedBox(
                                  width: double.infinity,
                                  child: GradientPillButton(
                                    label: l10n.onboardingStart,
                                    icon: Icons.arrow_forward_rounded,
                                    onPressed: _finish,
                                  ),
                                )
                              else
                                Row(
                                  children: [
                                    Text(
                                      '${_index + 1}/${slides.length}',
                                      style: textTheme.labelMedium?.copyWith(
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                    const Spacer(),
                                    _NextButton(onPressed: _next),
                                  ],
                                ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({required this.slide, required this.compact});

  final OnboardingSlideData slide;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          DesignTokens.spacePage,
          DesignTokens.spaceLg,
          DesignTokens.spacePage,
          DesignTokens.spaceSm,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight - 44),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ExcludeSemantics(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(DesignTokens.radiusHero),
                  child: AspectRatio(
                    aspectRatio: compact ? 16 / 10 : 16 / 11,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          slide.asset,
                          fit: BoxFit.cover,
                          filterQuality: FilterQuality.medium,
                          gaplessPlayback: true,
                        ),
                        // Tepi bawah melebur ke latar halaman supaya foto terasa
                        // bagian dari komposisi, bukan kartu tempel.
                        const DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.transparent,
                                Color(0x33F3F1FC),
                              ],
                              stops: [0, 0.82, 1],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: compact ? DesignTokens.spaceLg : DesignTokens.spaceXl,
              ),
              Text(
                slide.title,
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  height: 1.25,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: DesignTokens.spaceMd),
              Text(
                slide.body,
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  height: 1.55,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return AnimatedContainer(
      duration: MotionPolicy.duration(context, DesignTokens.animationMedium),
      curve: MotionPolicy.curve(context),
      margin: const EdgeInsets.symmetric(horizontal: 3),
      width: active ? 24 : 8,
      height: 8,
      decoration: BoxDecoration(
        color: active
            ? colorScheme.primary
            : colorScheme.primary.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}

class _NextButton extends StatelessWidget {
  const _NextButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    return Semantics(
      button: true,
      label: l10n.onboardingNext,
      child: PressScale(
        pressedScale: 0.94,
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          child: Ink(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  BrandColors.headerViolet,
                  BrandColors.headerVioletLight,
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: BrandColors.headerViolet.withValues(alpha: 0.3),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                  spreadRadius: -6,
                ),
              ],
            ),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onPressed,
              child: Icon(
                Icons.arrow_forward_rounded,
                color: colorScheme.onPrimary,
                size: 24,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
