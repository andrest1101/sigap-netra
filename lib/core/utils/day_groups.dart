/// Satu kelompok item yang jatuh pada hari kalender yang sama.
///
/// [day] selalu tengah malam lokal, jadi dua item pada hari yang sama
/// menghasilkan satu grup meskipun jamnya berbeda. Urutan grup mengikuti
/// kemunculan pertama item, bukan diurutkan ulang, supaya daftar yang sudah
/// terurut (terbaru dulu) tidak berubah urutannya.
typedef DayGroup<T> = ({DateTime day, List<T> items});

/// Mengelompokkan [items] per hari berdasarkan [dateOf].
///
/// Fungsi murni tanpa Flutter/l10n: label hari ("Hari ini", "Kemarin",
/// tanggal) diputuskan lapisan presentasi. Dipakai bersama oleh log event dan
/// riwayat perintah agar pengelompokan waktu tidak punya dua implementasi.
List<DayGroup<T>> groupByDay<T>(
  Iterable<T> items,
  DateTime Function(T item) dateOf,
) {
  final groups = <DayGroup<T>>[];
  DateTime? currentDay;
  List<T>? currentItems;

  for (final item in items) {
    final date = dateOf(item);
    final day = DateTime(date.year, date.month, date.day);
    if (currentDay == null ||
        currentDay.year != day.year ||
        currentDay.month != day.month ||
        currentDay.day != day.day) {
      currentDay = day;
      currentItems = <T>[];
      groups.add((day: day, items: currentItems));
    }
    currentItems!.add(item);
  }

  return groups;
}
