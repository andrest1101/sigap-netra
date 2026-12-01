import 'package:flutter/material.dart';

import '../../../../core/theme/design_tokens.dart';
import '../../../../core/theme/status_colors.dart';

/// Nada pesan auth: informasi, kesalahan, atau berhasil.
enum AuthMessageTone { info, error, success }

/// Kartu pesan auth bergaya mockup: ikon dalam lingkaran + teks.
///
/// Dipakai untuk error login, catatan info lupa sandi, dan konfirmasi tautan
/// reset terkirim — satu bahasa visual agar pesan tidak terlihat sebagai
/// kotak error generik. Kesalahan memakai `liveRegion` supaya dibacakan
/// screen reader saat muncul.
class AuthMessageCard extends StatelessWidget {
  const AuthMessageCard({
    required this.message,
    this.title,
    this.tone = AuthMessageTone.info,
    this.action,
    this.margin = EdgeInsets.zero,
    super.key,
  });

  final String message;
  final String? title;
  final AuthMessageTone tone;
  final Widget? action;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final status = StatusColors.of(context);

    final (background, foreground, icon) = switch (tone) {
      AuthMessageTone.error => (
        scheme.errorContainer,
        scheme.onErrorContainer,
        Icons.error_outline_rounded,
      ),
      AuthMessageTone.success => (
        status.ok.container,
        status.ok.content,
        Icons.check_circle_outline_rounded,
      ),
      AuthMessageTone.info => (
        scheme.primaryContainer,
        scheme.onPrimaryContainer,
        Icons.info_outline_rounded,
      ),
    };

    return Padding(
      padding: margin,
      child: Semantics(
        container: true,
        liveRegion: tone == AuthMessageTone.error,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(DesignTokens.spaceMd),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(DesignTokens.radiusInput),
            border: Border.all(color: foreground.withValues(alpha: 0.22)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: ShapeDecoration(
                  color: foreground.withValues(alpha: 0.14),
                  shape: const CircleBorder(),
                ),
                child: Icon(icon, size: 17, color: foreground),
              ),
              const SizedBox(width: DesignTokens.spaceMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (title != null) ...[
                      Text(
                        title!,
                        style: textTheme.labelLarge?.copyWith(
                          color: foreground,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: DesignTokens.spaceXs),
                    ],
                    Text(
                      message,
                      style: textTheme.bodySmall?.copyWith(
                        color: foreground,
                        height: 1.4,
                      ),
                    ),
                    if (action != null) ...[
                      const SizedBox(height: DesignTokens.spaceSm),
                      action!,
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
