import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/widgets/failure_message.dart';
import '../../../../core/widgets/gradient_pill_button.dart';
import '../../../../core/widgets/soft_aurora_backdrop.dart';
import '../../../../core/widgets/staggered_in.dart';
import '../../../../core/widgets/state_entrance.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../providers/auth_providers.dart';
import '../widgets/auth_message_card.dart';
import '../widgets/auth_text_field.dart';

/// Layar lupa kata sandi.
///
/// Memakai `FirebaseAuth.sendPasswordResetEmail` (tanpa Cloud Functions/Blaze):
/// pengguna memasukkan email, Firebase mengirim tautan reset dengan template
/// bawaannya. Tidak ada data lain yang dikirim maupun disimpan.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key, this.initialEmail});

  /// Email yang dibawa dari layar masuk agar tidak diketik dua kali.
  final String? initialEmail;

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  late final TextEditingController _emailController = TextEditingController(
    text: widget.initialEmail ?? '',
  );

  bool _busy = false;
  String? _emailError;
  String? _errorMessage;
  String? _sentEmail;
  bool _resendDone = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _back() {
    final router = GoRouter.maybeOf(context);
    if (router != null && router.canPop()) {
      router.pop();
      return;
    }
    Navigator.maybePop(context);
  }

  void _showError(Object error, AppLocalizations l10n) {
    final message = switch (error) {
      AppFailure failure => failureMessage(failure, l10n),
      ArgumentError(:final message) => switch (message) {
        'loginInvalidEmail' => l10n.loginInvalidEmail,
        'loginRequiredField' => l10n.loginRequiredField,
        _ => l10n.stateErrorUnknown,
      },
      _ => l10n.stateErrorUnknown,
    };
    setState(() => _errorMessage = message);
  }

  Future<void> _submit({bool resend = false}) async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    final email = _emailController.text.trim();

    final emailError = email.isEmpty
        ? l10n.loginRequiredField
        : !_looksLikeEmail(email)
        ? l10n.loginInvalidEmail
        : null;
    setState(() {
      _emailError = emailError;
      _errorMessage = null;
      _resendDone = false;
    });
    if (emailError != null) return;

    setState(() => _busy = true);
    try {
      await ref.read(sendPasswordResetEmailProvider).call(email: email);
      if (!mounted) return;
      setState(() {
        _sentEmail = email;
        _resendDone = resend;
      });
    } on Object catch (error) {
      if (!mounted) return;
      _showError(error, l10n);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  bool _looksLikeEmail(String email) {
    final at = email.indexOf('@');
    if (at <= 0) return false;
    final dot = email.indexOf('.', at + 1);
    return dot > at + 1 && dot < email.length - 1;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: BrandColors.background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const SoftAuroraBackdrop(),
          StateEntrance(
            child: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final compact = constraints.maxHeight < 700;
                  return SingleChildScrollView(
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: staggeredChildren([
                            Row(
                              children: [
                                _RoundIconButton(
                                  icon: Icons.arrow_back_rounded,
                                  tooltip: l10n.commonBack,
                                  onPressed: _back,
                                ),
                              ],
                            ),
                            SizedBox(
                              height: compact
                                  ? DesignTokens.spaceLg
                                  : DesignTokens.spaceXl,
                            ),
                            const _ResetIllustration(),
                            SizedBox(
                              height: compact
                                  ? DesignTokens.spaceLg
                                  : DesignTokens.spaceXl,
                            ),
                            Text(
                              l10n.forgotPasswordTitle,
                              style: textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: DesignTokens.spaceSm),
                            Text(
                              l10n.forgotPasswordSubtitle,
                              style: textTheme.bodyMedium?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                                height: 1.55,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(
                              height: compact
                                  ? DesignTokens.spaceLg
                                  : DesignTokens.spaceXl,
                            ),
                            if (_sentEmail == null)
                              _buildForm(l10n)
                            else
                              _buildSentPanel(l10n),
                            const SizedBox(height: DesignTokens.spaceLg),
                            TextButton(
                              onPressed: _busy ? null : _back,
                              child: Text(l10n.forgotPasswordBack),
                            ),
                          ]),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildForm(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuthTextField(
          controller: _emailController,
          label: l10n.loginEmailLabel,
          hint: l10n.loginEmailHint,
          errorText: _emailError,
          prefixIcon: Icons.mail_outline_rounded,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.email],
          enabled: !_busy,
          onSubmitted: (_) => _submit(),
        ),
        if (_errorMessage != null) ...[
          const SizedBox(height: DesignTokens.spaceMd),
          AuthMessageCard(message: _errorMessage!, tone: AuthMessageTone.error),
        ],
        const SizedBox(height: DesignTokens.spaceLg),
        GradientPillButton(
          label: l10n.forgotPasswordSend,
          icon: Icons.send_rounded,
          loading: _busy,
          onPressed: _busy ? null : _submit,
        ),
        const SizedBox(height: DesignTokens.spaceLg),
        AuthMessageCard(message: l10n.forgotPasswordInfo),
      ],
    );
  }

  Widget _buildSentPanel(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuthMessageCard(
          title: l10n.forgotPasswordSentTitle,
          message: l10n.forgotPasswordSentBody(_sentEmail!),
          tone: AuthMessageTone.success,
        ),
        if (_resendDone) ...[
          const SizedBox(height: DesignTokens.spaceMd),
          AuthMessageCard(
            message: l10n.forgotPasswordResendDone,
            tone: AuthMessageTone.success,
          ),
        ],
        const SizedBox(height: DesignTokens.spaceLg),
        GradientPillButton(
          label: l10n.forgotPasswordResend,
          icon: Icons.refresh_rounded,
          loading: _busy,
          onPressed: _busy ? null : () => _submit(resend: true),
        ),
      ],
    );
  }
}

/// Tombol ikon bulat untuk header layar masuk.
class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Material(
      color: colorScheme.surfaceContainerLowest.withValues(alpha: 0.9),
      shape: const CircleBorder(),
      child: IconButton(
        onPressed: onPressed,
        tooltip: tooltip,
        icon: Icon(icon, size: 20),
        color: colorScheme.onSurface,
      ),
    );
  }
}

/// Ilustrasi dekoratif: amplop dengan badge kunci.
///
/// Digambar dengan komposisi Flutter (bukan aset) agar tetap tajam dan ringan;
/// murni dekoratif sehingga tidak dibacakan screen reader.
class _ResetIllustration extends StatelessWidget {
  const _ResetIllustration();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ExcludeSemantics(
      // Bingkai ilustrasi 132 dp dipusatkan. Sebelumnya `Stack` mengikuti
      // lebar kolom penuh sehingga lencana amber `Positioned` mengambang di
      // tepi kanan layar, jauh dari amplop. Dengan lebar tetap 132 dp,
      // lencana selalu menempel di sudut kartu amplop.
      child: Center(
        child: SizedBox(
          width: 132,
          height: 132,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 132,
                height: 132,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      colorScheme.primary.withValues(alpha: 0.16),
                      colorScheme.primary.withValues(alpha: 0.04),
                    ],
                  ),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.7),
                  ),
                ),
              ),
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(DesignTokens.radiusCard),
                  boxShadow: DesignTokens.softShadow,
                ),
                child: Icon(
                  Icons.mark_email_unread_rounded,
                  size: 40,
                  color: colorScheme.primary,
                ),
              ),
              Positioned(
                right: 18,
                bottom: 18,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: BrandColors.accent,
                    border: Border.all(color: Colors.white, width: 3),
                  ),
                  child: const Icon(
                    Icons.lock_reset_rounded,
                    size: 20,
                    color: Color(0xFF3B2A00),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
