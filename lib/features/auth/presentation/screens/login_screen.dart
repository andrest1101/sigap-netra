import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/app_failure.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/failure_message.dart';
import '../../../../core/widgets/gradient_pill_button.dart';
import '../../../../core/widgets/staggered_in.dart';
import '../../../../core/widgets/soft_aurora_backdrop.dart';
import '../../../../core/widgets/state_entrance.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../onboarding/presentation/providers/onboarding_providers.dart';
import '../../../settings/presentation/widgets/simulation_badge.dart';
import '../providers/auth_providers.dart';
import 'forgot_password_screen.dart';
import 'sign_up_screen.dart';
import '../widgets/auth_message_card.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/login_hero.dart';

/// Layar masuk — identitas visual v5 "aurora".
///
/// Komposisi mengikuti mockup owner: latar lavender bergelombang, lockup
/// merek, foto device yang menyatu dengan tema, kartu tiga janji produk,
/// field pil, CTA gradien, divider "atau", Google, tamu, dan tautan lupa
/// sandi/daftar. Widget ini tidak pernah menyentuh Firebase langsung; semua
/// melalui use case.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

enum _BusyMode { none, email, google, guest }

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  _BusyMode _busy = _BusyMode.none;
  String? _emailError;
  String? _errorMessage;
  bool _rememberMe = true;

  @override
  void initState() {
    super.initState();
    // "Ingat saya" bermakna prefill email — bukan pengatur sesi. Firebase di
    // Android selalu mempertahankan sesi; checkbox ini hanya menghemat ketik.
    final remembered = ref.read(rememberedLoginEmailProvider);
    if (remembered != null) {
      _emailController.text = remembered;
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  bool get _isBusy => _busy != _BusyMode.none;

  void _fail(AppLocalizations l10n, Object error, String fallback) {
    if (!mounted) return;
    final message = switch (error) {
      AppFailure failure => failureMessage(failure, l10n),
      ArgumentError(:final message) => _argumentMessage(message, l10n),
      _ => fallback,
    };
    setState(() => _errorMessage = message);
  }

  /// `ArgumentError.message` dari use case berupa kunci l10n atau pesan
  /// validasi domain Bahasa Indonesia.
  String _argumentMessage(Object message, AppLocalizations l10n) {
    return switch (message) {
      'loginInvalidEmail' => l10n.loginInvalidEmail,
      'loginPasswordTooShort' => l10n.loginPasswordTooShort,
      'loginPasswordMismatch' => l10n.loginPasswordMismatch,
      _ => '$message',
    };
  }

  bool _validateLogin(AppLocalizations l10n) {
    final email = _emailController.text.trim();
    setState(() {
      _emailError = email.isEmpty
          ? l10n.loginRequiredField
          : !_looksLikeEmail(email)
          ? l10n.loginInvalidEmail
          : null;
      _errorMessage = null;
    });
    return _emailError == null && _passwordController.text.isNotEmpty;
  }

  bool _looksLikeEmail(String email) {
    final at = email.indexOf('@');
    if (at <= 0) return false;
    final dot = email.indexOf('.', at + 1);
    return dot > at + 1 && dot < email.length - 1;
  }

  Future<void> _submitEmail() async {
    final l10n = AppLocalizations.of(context);
    if (_isBusy || !_validateLogin(l10n)) return;
    setState(() => _busy = _BusyMode.email);
    try {
      final email = _emailController.text.trim();
      await ref
          .read(signInWithEmailProvider)
          .call(email: email, password: _passwordController.text);
      // Simpan hanya setelah kredensial benar, supaya email salah tidak
      // diingat sebagai preferensi.
      await ref
          .read(rememberedLoginEmailProvider.notifier)
          .remember(_rememberMe ? email : null);
    } on Object catch (error) {
      _fail(l10n, error, l10n.stateErrorUnknown);
    } finally {
      if (mounted) setState(() => _busy = _BusyMode.none);
    }
  }

  Future<void> _submitGoogle() async {
    final l10n = AppLocalizations.of(context);
    if (_isBusy) return;
    setState(() => _busy = _BusyMode.google);
    try {
      await ref.read(signInWithGoogleProvider).call();
    } on Object catch (error) {
      _fail(l10n, error, l10n.stateErrorUnknown);
    } finally {
      if (mounted) setState(() => _busy = _BusyMode.none);
    }
  }

  Future<void> _submitGuest() async {
    final l10n = AppLocalizations.of(context);
    if (_isBusy) return;
    setState(() => _busy = _BusyMode.guest);
    try {
      await ref.read(signInAnonymouslyProvider).call();
    } on Object catch (error) {
      _fail(l10n, error, l10n.loginGuestFailed);
    } finally {
      if (mounted) setState(() => _busy = _BusyMode.none);
    }
  }

  void _openForgotPassword() {
    final email = _emailController.text.trim();
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      router.push(
        AppRoutes.forgotPassword,
        extra: email.isEmpty ? null : email,
      );
      return;
    }
    // Fallback untuk widget test/preview yang merender layar tanpa router.
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            ForgotPasswordScreen(initialEmail: email.isEmpty ? null : email),
      ),
    );
  }

  void _openSignUp() {
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      router.push(AppRoutes.signUp);
      return;
    }
    // Fallback untuk widget test/preview yang merender layar tanpa router.
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const SignUpScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: BrandColors.background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const SoftAuroraBackdrop(),
          SafeArea(
            bottom: true,
            child: LayoutBuilder(
              builder: (context, constraints) {
                // Tinggi pendek atau teks besar memakai hero ringkas. Form
                // lengkap (hero + 3 cara masuk + tautan daftar) harus muat
                // tanpa menempel di navigation bar.
                final textScale = MediaQuery.textScalerOf(context).scale(1);
                final compact = constraints.maxHeight < 900 || textScale > 1.15;
                final pagePadding = compact
                    ? DesignTokens.spaceLg
                    : DesignTokens.spaceXl;

                return StateEntrance(
                  child: Center(
                    child: SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: EdgeInsets.fromLTRB(
                        pagePadding,
                        compact ? DesignTokens.spaceMd : DesignTokens.spaceLg,
                        pagePadding,
                        DesignTokens.spaceXxl,
                      ),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: DesignTokens.maxContentWidth,
                        ),
                        child: AutofillGroup(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              StaggeredIn(
                                index: 0,
                                child: LoginHero(compact: compact),
                              ),
                              StaggeredIn(
                                index: 1,
                                child: const SimulationNotice(
                                  margin: EdgeInsets.only(
                                    top: DesignTokens.spaceLg,
                                  ),
                                  showLoginHint: true,
                                ),
                              ),
                              const SizedBox(height: DesignTokens.spaceLg),
                              AuthTextField(
                                controller: _emailController,
                                label: l10n.loginEmailLabel,
                                hint: l10n.loginEmailHint,
                                errorText: _emailError,
                                prefixIcon: Icons.mail_outline_rounded,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                autofillHints: const [AutofillHints.email],
                                enabled: !_isBusy,
                                onSubmitted: (_) => _submitEmail(),
                              ),
                              const SizedBox(height: DesignTokens.spaceMd),
                              AuthTextField(
                                controller: _passwordController,
                                label: l10n.loginPasswordLabel,
                                hint: l10n.loginPasswordHintLogin,
                                prefixIcon: Icons.lock_outline_rounded,
                                obscureText: true,
                                textInputAction: TextInputAction.done,
                                autofillHints: const [AutofillHints.password],
                                enabled: !_isBusy,
                                onSubmitted: (_) => _submitEmail(),
                              ),
                              const SizedBox(height: DesignTokens.spaceSm),
                              Row(
                                children: [
                                  Expanded(
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(
                                        DesignTokens.radiusButton,
                                      ),
                                      onTap: _isBusy
                                          ? null
                                          : () => setState(
                                              () => _rememberMe = !_rememberMe,
                                            ),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: DesignTokens.spaceXs,
                                        ),
                                        child: Row(
                                          children: [
                                            SizedBox(
                                              width: 24,
                                              height: 24,
                                              child: Checkbox(
                                                value: _rememberMe,
                                                onChanged: _isBusy
                                                    ? null
                                                    : (value) => setState(
                                                        () => _rememberMe =
                                                            value ?? false,
                                                      ),
                                                side: BorderSide(
                                                  color: colorScheme
                                                      .outlineVariant,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(
                                              width: DesignTokens.spaceSm,
                                            ),
                                            Flexible(
                                              child: Text(
                                                l10n.loginRememberMe,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: textTheme.bodySmall,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: _isBusy
                                        ? null
                                        : _openForgotPassword,
                                    child: Text(l10n.loginForgotPassword),
                                  ),
                                ],
                              ),
                              const SizedBox(height: DesignTokens.spaceSm),
                              GradientPillButton(
                                label: l10n.loginSignInWithEmail,
                                icon: Icons.arrow_forward_rounded,
                                loading: _busy == _BusyMode.email,
                                onPressed: _isBusy ? null : _submitEmail,
                              ),
                              if (_errorMessage != null) ...[
                                const SizedBox(height: DesignTokens.spaceMd),
                                AuthMessageCard(
                                  message: _errorMessage!,
                                  tone: AuthMessageTone.error,
                                ),
                              ],
                              const SizedBox(height: DesignTokens.spaceMd),
                              const OrDivider(),
                              const SizedBox(height: DesignTokens.spaceMd),
                              SizedBox(
                                height: 52,
                                child: OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor: colorScheme
                                        .surfaceContainerLowest
                                        .withValues(alpha: 0.9),
                                    foregroundColor: colorScheme.onSurface,
                                    side: BorderSide(
                                      color: colorScheme.outlineVariant,
                                    ),
                                    shape: const StadiumBorder(),
                                  ),
                                  onPressed: _isBusy ? null : _submitGoogle,
                                  icon: _busy == _BusyMode.google
                                      ? const SizedBox.square(
                                          dimension: 16,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : Image.asset(
                                          kGoogleLogoAsset,
                                          width: 20,
                                          height: 20,
                                          semanticLabel:
                                              l10n.loginSignInWithGoogle,
                                        ),
                                  label: Text(
                                    l10n.loginSignInWithGoogle,
                                    style: textTheme.labelLarge,
                                  ),
                                ),
                              ),
                              const SizedBox(height: DesignTokens.spaceXs),
                              TextButton.icon(
                                onPressed: _isBusy ? null : _submitGuest,
                                icon: _busy == _BusyMode.guest
                                    ? const SizedBox.square(
                                        dimension: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Icon(
                                        Icons.person_outline_rounded,
                                        size: 18,
                                      ),
                                label: Text(l10n.loginContinueAsGuest),
                              ),
                              const SizedBox(height: DesignTokens.spaceLg),
                              // Wrap, bukan Row: pada 360 dp + teks 1,3x label
                              // "Belum punya akun?" dan tombol Daftar tetap utuh
                              // tanpa overflow horizontal.
                              Wrap(
                                alignment: WrapAlignment.center,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    l10n.loginNoAccount,
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: _isBusy ? null : _openSignUp,
                                    child: Text(l10n.loginSignUpLink),
                                  ),
                                ],
                              ),
                              const SizedBox(height: DesignTokens.spaceSm),
                              Text(
                                l10n.loginPrivacyNote,
                                style: textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
