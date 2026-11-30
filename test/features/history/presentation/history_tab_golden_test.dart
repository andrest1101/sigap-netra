import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sigap_netra_app/core/theme/app_theme.dart';
import 'package:sigap_netra_app/core/time/now_provider.dart';
import 'package:sigap_netra_app/features/auth/domain/entities/app_user.dart';
import 'package:sigap_netra_app/features/auth/presentation/providers/auth_providers.dart';
import 'package:sigap_netra_app/features/devices/presentation/providers/devices_providers.dart';
import 'package:sigap_netra_app/features/history/presentation/screens/history_screen.dart';
import 'package:sigap_netra_app/l10n/generated/app_localizations.dart';

import '../../../helpers/app_fonts.dart';
import '../../../helpers/fake_app_graph.dart';
import '../../../helpers/golden_clock.dart';

/// Golden tab Riwayat (terang): mengunci kartu pembacaan per baris —
/// thumbnail, label "Jenis — nilai", status berwarna, glyph status, dan
/// chevron — di atas scaffold lavender tanpa label putih yang menyatu.
void main() {
  setUpAll(loadAppFonts);

  Future<FakeAppGraph> pumpHistory(WidgetTester tester) async {
    // Golden ponsel 390x844: baris riwayat diuji pada lebar nyata.
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final graph = FakeAppGraph(now: goldenNow);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          nowProvider.overrideWithValue(() => goldenNow),
          currentUserProvider.overrideWithValue(
            const AppUser(uid: 'user-1', email: 'user@example.com'),
          ),
          deviceRepositoryProvider.overrideWithValue(
            DemoDeviceRepository(now: goldenNow),
          ),
          ...graph.overrides,
        ],
        child: MaterialApp(
          locale: const Locale('id'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: AppTheme.light(),
          home: const HistoryScreen(),
        ),
      ),
    );
    return graph;
  }

  Future<void> pumpFrames(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pump(const Duration(seconds: 16));
    // Thumbnail baris (FutureProvider + decode Image.memory) butuh bingkai
    // tambahan seperti golden Validasi: Future selesai cepat, decode butuh
    // beberapa pump lagi sebelum capture.
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  /// Menunggu decode foto baris selesai sebelum capture golden.
  ///
  /// Sama seperti golden Validasi: `Image.memory` decode asinkron sehingga
  /// golden menangkap ubin kosong tanpa precache. Baca langsung dari fake
  /// data source (bukan `ref.read(provider.future)`: provider `autoDispose`
  /// tanpa listener langsung di-dispose sehingga future-nya menggantung
  /// selamanya). `precacheImage` wajib di dalam `runAsync`: decode gambar
  /// memakai real-async yang tidak pernah selesai di zona fake-async
  /// `tester.pump`. `MemoryImage` dibandingkan berdasar isi bytes, jadi cache
  /// hasil precache dipakai ulang oleh `ThumbnailTile.image` di baris.
  Future<void> settleThumbnails(
    WidgetTester tester,
    FakeAppGraph graph,
    Finder scope,
  ) async {
    final element = tester.element(scope);
    await tester.runAsync(() async {
      for (final detection in graph.detections.itemsForTest) {
        final id = detection.thumbnailId;
        if (id == null || id.isEmpty) continue;
        final thumbnail = await graph.media.getThumbnail(
          deviceId: detection.deviceId,
          thumbnailId: id,
        );
        final bytes = thumbnail?.imageBytes;
        if (bytes == null || bytes.isEmpty) continue;
        await precacheImage(MemoryImage(bytes), element);
      }
    });
    await tester.pump();
  }

  group('Golden tab Riwayat', () {
    testWidgets('chip kategori + filter berteks gelap (light)', (tester) async {
      final graph = await pumpHistory(tester);
      await pumpFrames(tester);
      await settleThumbnails(tester, graph, find.byType(HistoryScreen));

      expect(tester.takeException(), isNull);
      expect(find.text('Riwayat'), findsWidgets);
      expect(find.text('Statistik'), findsOneWidget);

      await expectLater(
        find.byType(HistoryScreen),
        matchesGoldenFile('../goldens/history_tab_light.png'),
      );
    });
  });
}
