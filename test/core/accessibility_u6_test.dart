import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sigap_netra_app/core/theme/app_theme.dart';
import 'package:sigap_netra_app/core/theme/design_tokens.dart';
import 'package:sigap_netra_app/core/theme/status_colors.dart';
import 'package:sigap_netra_app/core/widgets/section_header.dart';
import 'package:sigap_netra_app/core/widgets/status_chip.dart';
import 'package:sigap_netra_app/features/auth/presentation/providers/auth_providers.dart';
import 'package:sigap_netra_app/features/settings/presentation/widgets/settings_avatar_button.dart';
import 'package:sigap_netra_app/l10n/generated/app_localizations.dart';

import '../helpers/app_fonts.dart';

/// Audit aksesibilitas U6 (lintas layar) — bagian yang belum dikunci test lain:
/// header seksi, label status, dan target sentuh avatar Pengaturan.
/// Label LensRing, onboarding, SegmentedTrack, simulasi, dan Reduce Motion
/// sudah punya test sendiri; jangan duplikasi di sini.
double _luminance(Color color) {
  double channel(double value) => value <= 0.04045
      ? value / 12.92
      : math.pow((value + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * channel(color.r) +
      0.7152 * channel(color.g) +
      0.0722 * channel(color.b);
}

double _contrast(Color a, Color b) {
  final first = _luminance(a);
  final second = _luminance(b);
  return (math.max(first, second) + 0.05) / (math.min(first, second) + 0.05);
}

void main() {
  setUpAll(loadAppFonts);

  Widget wrap(Widget child) => ProviderScope(
    overrides: [currentUserProvider.overrideWithValue(null)],
    child: MaterialApp(
      locale: const Locale('id'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: AppTheme.light(),
      home: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );

  testWidgets('SectionHeader membuka tepat satu node header Semantics', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(const SectionHeader(title: 'Riwayat')));
    final handle = tester.ensureSemantics();

    final headers = tester
        .widgetList<Semantics>(find.byType(Semantics))
        .where((node) => node.properties.header == true)
        .toList();

    expect(headers, hasLength(1));
    expect(find.text('Riwayat'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('StatusChip punya label dan ikon, bukan warna saja', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        const StatusChip(
          label: 'Cocok',
          tone: AppStatusTone.ok,
          icon: Icons.check_rounded,
        ),
      ),
    );
    final handle = tester.ensureSemantics();

    expect(find.bySemanticsLabel('Cocok'), findsOneWidget);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    handle.dispose();
  });

  test('teks status lolos kontras AA di atas permukaan kartu', () {
    final scheme = AppTheme.light().colorScheme;
    for (final palette in [
      StatusColors.light.ok,
      StatusColors.light.bad,
      StatusColors.light.warn,
      StatusColors.light.neutral,
    ]) {
      expect(
        _contrast(palette.content, palette.container),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrast(palette.content, scheme.surfaceContainerLow),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrast(palette.content, scheme.primaryContainer),
        greaterThanOrEqualTo(4.5),
      );
    }
  });

  testWidgets('avatar Pengaturan berlabel dan target sentuh 48 dp', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(const SettingsAvatarButton()));

    final button = find.byKey(const ValueKey('settings-avatar'));
    expect(button, findsOneWidget);

    final iconButton = tester.widget<IconButton>(button);
    expect(iconButton.tooltip, 'Buka pengaturan');

    final rect = tester.getRect(button);
    expect(rect.width, DesignTokens.minTouchTarget);
    expect(rect.height, DesignTokens.minTouchTarget);
  });

  testWidgets('avatar header gradient memakai isi putih dan target 48 dp', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(const SettingsAvatarButton(onGradient: true)));

    // Varian gradient: isi putih agar satu bahasa dengan ikon aksi header.
    final icon = tester.widget<Icon>(find.byIcon(Icons.person_outline_rounded));
    expect(icon.color, Colors.white);

    final rect = tester.getRect(find.byKey(const ValueKey('settings-avatar')));
    expect(rect.width, DesignTokens.minTouchTarget);
    expect(rect.height, DesignTokens.minTouchTarget);
  });
}
