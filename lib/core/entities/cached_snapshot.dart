/// Nilai hasil pemantauan realtime beserta asal snapshot-nya.
///
/// Firestore dapat mengirim snapshot dari cache lokal saat perangkat luring.
/// Angka yang tampil — status online, antrean validasi, ringkasan akurasi —
/// bisa sudah tidak terbaru. Lapisan presentasi memakai [isFromCache] untuk
/// menampilkan kondisi itu secara jujur (AGENTS.md §8), bukan menyembunyikannya.
///
/// Tipe ini sengaja berada di `core` dan tidak mengimpor Flutter maupun
/// Firebase, sehingga domain, data, dan presentasi bisa memakainya.
class CachedSnapshot<T> {
  const CachedSnapshot(this.data, {this.isFromCache = false});

  /// Nilai yang sudah dipetakan ke entity domain.
  final T data;

  /// True bila Firestore menyajikan snapshot dari cache lokal.
  final bool isFromCache;

  /// Memetakan isi tanpa kehilangan status cache.
  CachedSnapshot<R> map<R>(R Function(T data) transform) {
    return CachedSnapshot<R>(transform(data), isFromCache: isFromCache);
  }
}
