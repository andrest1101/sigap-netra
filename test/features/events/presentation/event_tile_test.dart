import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sigap_netra_app/core/theme/app_theme.dart';
import 'package:sigap_netra_app/features/events/domain/entities/device_event.dart';
import 'package:sigap_netra_app/features/events/presentation/widgets/event_tile.dart';
import 'package:sigap_netra_app/l10n/generated/app_localizations.dart';

void main() {
  final now = DateTime(2026, 12, 7, 12);

  DeviceEvent event({
    EventSeverity severity = EventSeverity.info,
    String type = 'boot',
    String message = 'Perangkat selesai booting.',
  }) {
    return DeviceEvent(
      id: 'evt-1',
      deviceId: 'device-1',
      type: type,
      severity: severity,
      message: message,
      createdAt: now.subtract(const Duration(minutes: 33)),
    );
  }

  Future<void> pumpTile(WidgetTester tester, DeviceEvent value) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('id'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        theme: AppTheme.light(),
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(20),
            child: EventTile(event: value, now: now),
          ),
        ),
      ),
    );
  }

  testWidgets('menampilkan pesan, severity, waktu relatif, dan kode mentah', (
    tester,
  ) async {
    await pumpTile(tester, event());

    expect(find.text('Perangkat selesai booting.'), findsOneWidget);
    expect(find.text('Info'), findsOneWidget);
    expect(find.text('33 menit lalu'), findsOneWidget);
    // Kode mentah adalah bagian diagnosis log, bukan disembunyikan.
    expect(find.text('boot'), findsOneWidget);
  });

  testWidgets('gangguan memakai label dan ikon error, bukan hanya warna', (
    tester,
  ) async {
    await pumpTile(
      tester,
      event(
        severity: EventSeverity.error,
        type: 'command_failed',
        message: 'Perintah restart gagal dieksekusi.',
      ),
    );

    expect(find.text('Gangguan'), findsOneWidget);
    expect(find.byIcon(Icons.error_outline_rounded), findsWidgets);
    expect(find.text('command_failed'), findsOneWidget);
  });
}
