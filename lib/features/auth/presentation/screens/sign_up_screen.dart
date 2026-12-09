import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/failure_message.dart';
import '../../../../core/widgets/gradient_pill_button.dart';
import '../../../../core/widgets/logo_mark.dart';
import '../../../../core/widgets/soft_aurora_backdrop.dart';
import '../../../../core/widgets/staggered_in.dart';
import '../../../../core/widgets/state_entrance.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../providers/auth_providers.dart';
import '../widgets/auth_message_card.dart';
import '../widgets/auth_text_field.dart';

/// Layar pendaftaran akun pendamping — halaman penuh, bukan bottom sheet.
///
/// Alur masuk dan daftar memakai bahasa visual yang sama (latar aurora, kartu
/// form putih, CTA gradien) supaya terasa satu keluarga. Halaman penuh dipilih
/// agar form empat field tidak terjepit keyboard di sheet dan hierarki
/// navigasi jelas: tombol kembali selalu terlihat di kiri atas.
///
/// Widget ini tidak menyentuh Firebase langsung; pendaftaran dijalankan lewat
/// `SignUpWithEmail` di lapisan domain.
class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();

  String? _emailError;
  String? _passwordError;
  String? _confirmError;
  String? _submitError;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  /// Kembali ke layar masuk. `pop` dipakai bila halaman ini dibuka dari login;
  /// deep-link tanpa stack diarahkan ke login agar tidak menutup aplikasi.
  void _backToLogin() {
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      if (router.canPop()) {
        router.pop();
      } else {
        router.go(AppRoutes.login);
      }
      return;
    }
    Navigator.maybePop(context);
  }

  bool _looksLikeEmail(String email) {
    final at = email.indexOf('@');
    if (at <= 0) return false;
    final dot = email.indexOf('.', at + 1);
    return dot > at + 1 && dot < email.length - 1;
  }

  bool _validateFields(AppLocalizations l10n) {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirm = _confirmController.text;
    setState(() {
      _emailError = email.isEmpty
          ? l10n.loginRequiredField
          : !_looksLikeEmail(email)
          ? l10n.loginInvalidEmail
          : null;
      _passwordError = password.isEmpty
          ? l10n.loginRequiredField
          : password.length < 6
          ? l10n.loginPasswordTooShort
          : null;
      _confirmError = confirm.isEmpty
          ? l10n.loginRequiredField
          : confirm != password
          ? l10n.loginPasswordMismatch
          : null;
      _submitError = null;
    });
    return _emailError == null &&
        _passwordError == null &&
        _confirmError == null;
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    if (!mounted || _isSubmitting) return;
    if (!_validateFields(l10n)) return;
    setState(() => _isSubmitting = true);
    try {
      await ref
          .read(signUpWithEmailProvider)
          .call(
            email: _emailController.text,
            password: _passwordController.text,
            confirmPassword: _confirmController.text,
            displayName: _nameController.text,
          );
      // Router mendengarkan status auth dan berpindah ke Beranda otomatis.
    } on ArgumentError catch (error) {
      if (!mounted) return;
      setState(() => _submitError = _argumentMessage(error, l10n));
    } on AppFailure catch (failure) {
      if (!mounted) return;
      setState(() => _submitError = failureMessage(failure, l10n));
    } on Object {
      if (!mounted) return;
      setState(() => _submitError = l10n.loginSignUpFailed);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  /// `ArgumentError.message` dari use case berupa kunci l10n bila pesannya
  /// cocok dengan salah satu string terjemahan; selain itu tampilkan apa
  /// adanya (pesan validasi domain Bahasa Indonesia).
  String _argumentMessage(ArgumentError error, AppLocalizations l10n) {
    return switch (error.message) {
      'loginInvalidEmail' => l10n.loginInvalidEmail,
      'loginPasswordTooShort' => l10n.loginPasswordTooShort,
      'loginPasswordMismatch' => l10n.loginPasswordMismatch,
      'loginRequiredField' => l10n.loginRequiredField,
      _ => '${error.message}',
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final textScale = MediaQuery.textScalerOf(context).scale(1);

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
                // Layar pendek atau teks besar memakai jarak ringkas agar CTA
                // dan tautan "Masuk" tetap tercapai tanpa gulir panjang.
                final compact = constraints.maxHeight < 760 || textScale > 1.15;
                return StateEntrance(
                  child: SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(
                      DesignTokens.spacePage,
                      DesignTokens.spaceSm,
                      DesignTokens.spacePage,
                      DesignTokens.spaceXxl,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: DesignTokens.maxContentWidth,
                        ),
                        child: AutofillGroup(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: staggeredChildren([
                              _SignUpTopBar(onBack: _backToLogin),
                              SizedBox(
                                height: compact
                                    ? DesignTokens.spaceLg
                                    : DesignTokens.spaceXl,
                              ),
                              const _EyebrowChip(),
                              const SizedBox(height: DesignTokens.spaceMd),
                              Semantics(
                                header: true,
                                child: Text(
                                  l10n.signUpTitle,
                                  style: textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    height: 1.15,
                                  ),
                                ),
                              ),
                              const SizedBox(height: DesignTokens.spaceSm),
                              Text(
                                l10n.signUpSubtitle,
                                style: textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                  height: 1.5,
                                ),
                              ),
                              const SizedBox(height: DesignTokens.spaceLg),
                              const _SignUpBenefits(),
                              SizedBox(
                                height: compact
                                    ? DesignTokens.spaceLg
                                    : DesignTokens.spaceXl,
                              ),
                              _buildFormCard(context, l10n),
                              const SizedBox(height: DesignTokens.spaceMd),
                              const _PrivacyNote(),
                              const SizedBox(height: DesignTokens.spaceLg),
                              _buildFooter(context, l10n),
                            ]),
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

  Widget _buildFormCard(BuildContext context, AppLocalizations l10n) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(DesignTokens.spaceLg),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLowest.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(DesignTokens.radiusHero),
        border: Border.all(color: Colors.white.withValues(alpha: 0.9)),
        boxShadow: DesignTokens.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.signUpSectionAccount,
            style: textTheme.labelSmall?.copyWith(
              color: colorScheme.primary,
              fontWeight: FontWeight.w700,
              letterSpacing: DesignTokens.letterSpacingLabel,
            ),
          ),
          const SizedBox(height: DesignTokens.spaceMd),
          AuthTextField(
            controller: _nameController,
            label: l10n.loginNameLabel,
            hint: l10n.loginNameHint,
            prefixIcon: Icons.person_outline_rounded,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.name],
            enabled: !_isSubmitting,
          ),
          const SizedBox(height: DesignTokens.spaceMd),
          AuthTextField(
            controller: _emailController,
            label: l10n.loginEmailLabel,
            hint: l10n.loginEmailHint,
            errorText: _emailError,
            prefixIcon: Icons.mail_outline_rounded,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
            enabled: !_isSubmitting,
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: DesignTokens.spaceMd),
          AuthTextField(
            controller: _passwordController,
            label: l10n.loginPasswordLabel,
            hint: l10n.loginPasswordHintLogin,
            helperText: l10n.signUpPasswordHelper,
            errorText: _passwordError,
            prefixIcon: Icons.lock_outline_rounded,
            obscureText: true,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.newPassword],
            enabled: !_isSubmitting,
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: DesignTokens.spaceMd),
          AuthTextField(
            controller: _confirmController,
            label: l10n.loginConfirmPasswordLabel,
            errorText: _confirmError,
            prefixIcon: Icons.lock_reset_rounded,
            obscureText: true,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.newPassword],
            enabled: !_isSubmitting,
            onSubmitted: (_) => _submit(),
          ),
          if (_submitError != null) ...[
            const SizedBox(height: DesignTokens.spaceMd),
            AuthMessageCard(
              message: _submitError!,
              tone: AuthMessageTone.error,
            ),
          ],
          const SizedBox(height: DesignTokens.spaceLg),
          GradientPillButton(
            label: l10n.signUpSubmit,
            icon: Icons.arrow_forward_rounded,
            loading: _isSubmitting,
            onPressed: _isSubmitting ? null : _submit,
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context, AppLocalizations l10n) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          l10n.signUpHaveAccount,
          style: textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        TextButton(
          onPressed: _isSubmitting ? null : _backToLogin,
          child: Text(l10n.signUpSignInLink),
        ),
      ],
    );
  }
}

/// Baris atas: tombol kembali bulat + lockup merek, sejajar kiri.
class _SignUpTopBar extends StatelessWidget {
  const _SignUpTopBar({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        Material(
          color: colorScheme.surfaceContainerLowest.withValues(alpha: 0.9),
          shape: const CircleBorder(),
          child: IconButton(
            onPressed: onBack,
            tooltip: l10n.commonBack,
            icon: const Icon(Icons.arrow_back_rounded, size: 20),
            color: colorScheme.onSurface,
          ),
        ),
        const SizedBox(width: DesignTokens.spaceMd),
        LogoMark(size: 28),
        const SizedBox(width: DesignTokens.spaceSm),
        Expanded(
          child: Text(
            l10n.appTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.labelLarge?.copyWith(
              letterSpacing: DesignTokens.letterSpacingBrand,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

/// Label kecil berikon di atas judul: menegaskan konteks "akun pendamping".
class _EyebrowChip extends StatelessWidget {
  const _EyebrowChip();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: DesignTokens.spaceMd,
          vertical: 6,
        ),
        decoration: BoxDecoration(
          color: colorScheme.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(DesignTokens.radiusSheet),
          border: Border.all(color: Colors.white.withValues(alpha: 0.8)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.person_add_alt_1_rounded,
              size: 15,
              color: colorScheme.primary,
            ),
            const SizedBox(width: 6),
            Text(
              l10n.signUpEyebrow,
              style: textTheme.labelSmall?.copyWith(
                color: colorScheme.primary,
                fontWeight: FontWeight.w700,
                letterSpacing: DesignTokens.letterSpacingLabel,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tiga manfaat singkat dalam satu strip — konteks produk sebelum mengisi
/// form. Tiga kolom sama lebar dipilih agar tidak ada pil yang jatuh sendirian
/// ke baris kedua di 360–390 dp.
class _SignUpBenefits extends StatelessWidget {
  const _SignUpBenefits();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: DesignTokens.spaceSm,
        vertical: DesignTokens.spaceMd,
      ),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLowest.withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(DesignTokens.radiusCard),
        border: Border.all(color: Colors.white.withValues(alpha: 0.8)),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _BenefitItem(
                icon: Icons.devices_other_rounded,
                label: l10n.signUpBenefitMonitor,
              ),
            ),
            const _BenefitDivider(),
            Expanded(
              child: _BenefitItem(
                icon: Icons.fact_check_rounded,
                label: l10n.signUpBenefitValidate,
              ),
            ),
            const _BenefitDivider(),
            Expanded(
              child: _BenefitItem(
                icon: Icons.history_rounded,
                label: l10n.signUpBenefitHistory,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BenefitDivider extends StatelessWidget {
  const _BenefitDivider();

  @override
  Widget build(BuildContext context) {
    return VerticalDivider(
      width: DesignTokens.spaceSm,
      thickness: 1,
      color: Theme.of(context).colorScheme.outlineVariant,
    );
  }
}

class _BenefitItem extends StatelessWidget {
  const _BenefitItem({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: ShapeDecoration(
            color: colorScheme.primaryContainer,
            shape: const CircleBorder(),
          ),
          child: Icon(icon, size: 16, color: colorScheme.onPrimaryContainer),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 2,
          style: textTheme.labelSmall?.copyWith(
            color: colorScheme.onSurface,
            fontWeight: FontWeight.w600,
            height: 1.25,
          ),
        ),
      ],
    );
  }
}

/// Kartu jaminan privasi di bawah form — bukan dekorasi kosong.
class _PrivacyNote extends StatelessWidget {
  const _PrivacyNote();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(DesignTokens.spaceMd),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(DesignTokens.radiusCard),
        border: Border.all(color: Colors.white.withValues(alpha: 0.7)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: ShapeDecoration(
              color: colorScheme.surfaceContainerLowest,
              shape: const CircleBorder(),
            ),
            child: Icon(
              Icons.shield_outlined,
              size: 18,
              color: colorScheme.primary,
            ),
          ),
          const SizedBox(width: DesignTokens.spaceMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.signUpPrivacyTitle,
                  style: textTheme.labelLarge?.copyWith(
                    color: colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.signUpPrivacyBody,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onPrimaryContainer,
                    height: 1.4,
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
