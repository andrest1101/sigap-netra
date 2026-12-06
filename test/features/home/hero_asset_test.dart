import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sigap_netra_app/core/constants/app_constants.dart';

/// Aset hero bukan sekadar dekorasi: latar putih di dalam lingkar tali dulu
/// ikut terpotong sebagai piksel opak, sehingga di kartu gradient ia terbaca
/// sebagai kotak putih tempel. Aset sekarang menyimpan rongga tali sebagai
/// alpha 0 supaya gradient kartu menembusnya.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('aset hero transparan di rongga tali, tetap opak di badan alat', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final data = await rootBundle.load(kHeroGlassesAsset);
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final frame = await codec.getNextFrame();
      final image = frame.image;
      final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      expect(bytes, isNotNull);

      int alphaAt(int x, int y) {
        final offset = (y * image.width + x) * 4;
        return bytes!.getUint8(offset + 3);
      }

      // Titik di rongga tali (ruang kosong yang dulu putih).
      expect(alphaAt(730, 600), 0);
      expect(alphaAt(950, 700), 0);
      // Badan kacamata tetap opak.
      expect(alphaAt(400, 150), 255);

      image.dispose();
      codec.dispose();
    });
  });
}
