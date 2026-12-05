# Backlog Poles UI/UX — SIGAP-NETRA App

Dokumen kerja untuk melanjutkan audit UI/UX tanpa mengulang analisis. Satu batch
diselesaikan dan diverifikasi sebelum batch berikutnya dimulai.

**Aturan batch UI:** tidak mengubah skema Firestore, rules, protokol perangkat,
atau perilaku data produk. Semua string tampil lewat `lib/l10n/app_id.arb`.
Tidak menambah package tanpa persetujuan. Jangan commit — deskripsi commit
disiapkan untuk pemilik repo.

**Status:** 4 Desember 2026 · Batch 3, 4A, 5A, 5A2, 6A Beranda, 6B Validasi, 6C Riwayat, header root dan penyetelan aset hero resmi/header mockup selesai; audit aksesibilitas U6 otomatis selesai, uji TalkBack di perangkat fisik masih menunggu.

**Keputusan owner 28 Nov 2026:** untuk refactor ini `ui_spec.md`/`PRD.md` tidak mengikat secara kaku — mockup menjadi acuan utama (~90% mirror) asalkan **fitur dan isi data tetap sama**. Item mockup tanpa sumber data (bell, Live Preview, Waktu Proses, delta +/−, Simpan Hasil, ikon scan) tidak diambil.

## Ringkasan

| Batch | Fokus | Status |
| ----- | ----- | ------ |
| 1 | Fondasi app bar, avatar Pengaturan, hierarki judul, golden ponsel + font nyata | ✅ Selesai |
| 2 | Unifikasi header seksi + hierarki Pengaturan / Detail perangkat / Kontrol | ✅ Selesai |
| 3 | Layar masuk, QR provisioning, sheet aman-scroll, detail gestur | ✅ Selesai |
| 4 | Navigasi layar anak, tablet/landscape, kode mati, konsistensi sisa | ⏳ Sebagian (4A selesai) |
| 5 | v3.1/v3.2 "Lensa hidup": tekstur ringan, KPI beranimasi, tren, kartu aktivitas | ⏳ Sebagian (5A + 5A2 selesai) |
| 6 | v4 ~90% mirror mockup (tema, layout, dekorasi) | ⏳ Sebagian (6A Beranda selesai) |
| U6 | Audit aksesibilitas & semantik lintas layar | ✅ Otomatis / ⏳ TalkBack fisik |

---

## Batch 6 — perbaikan v4 (Beranda / Validasi / header root)

- [x] Perbaiki hero Beranda pada constraint sempit: teks salam tidak boleh
      menyempit menjadi satu karakter per baris; lebar gambar kini proporsional.
- [x] Kartu hero gradient horizontal, kartu KPI pastel, aktivitas tanpa
      pembungkus kartu besar; tidak menambah data/delta palsu.
- [x] Validasi mengikuti susunan foto → hasil pembacaan → dua tombol keputusan
      besar → catatan info. Foto 16:9; tidak ada Live Preview/waktu proses/
      simpan hasil/scan. Data null tetap ditampilkan sebagai "–" atau dihilangkan.
- [x] Header gradient diterapkan ke Beranda, Validasi, Riwayat, dan Perangkat.
- [x] Riwayat: pertahankan pemilih Daftar/Statistik agar semua fitur nyata
      tetap tersedia; konten masing-masing menggunakan ruang terbatas dan
      scrolling, sedangkan header tab tetap. Pencarian/filter/ekspor/berbagi/
      paginasi tidak dihapus.
- [x] APK debug berhasil dibangun.
- [x] Ganti ilustrasi hero dengan rancangan kacamata produk resmi, gunakan
      potongan transparan agar background studio tidak tampil kotak.
- [x] Selaraskan ulang gradient/header decoration ke indigo-biru dan gelombang
      lavender/putih mockup; golden Beranda diperbarui.
- [ ] Inspeksi perangkat fisik.

---

## Batch 1 — Fondasi app bar rapat & tipografi (selesai 20 Okt 2026)

- [x] `LargeTitleScaffold` memakai app bar **rapat** 18/SemiBold sebaris aksi;
      subjudul kontekstual 14/Regular di bawah app bar dan ikut tergulir.
      App bar menempel saat scroll tanpa mendorong konten ke bawah.
- [x] Koreksi review produk: large-title 28/Bold + baris aksi terpisah
      dibatalkan karena membuat judul turun jauh dari atas. Judul kembali ke
      toolbar atas seperti sebelum Batch 1.
- [x] Avatar Pengaturan menggantikan gear: inisial/ikon orang, lencana gear,
      target 48 dp, tooltip; dipasang di Beranda, Validasi, Riwayat, Perangkat.
- [x] `AppBarTheme.titleTextStyle` layar anak menjadi 18/SemiBold.
- [x] Plus Jakarta Sans diterapkan ke **seluruh** peran `TextTheme`, tombol,
      chip, dan label navigation bar (sebelumnya `bodySmall` dkk. jatuh ke font
      fallback).
- [x] Golden test memuat font teks dan Material Icons dari SDK; teks/ikon tidak
      lagi berupa kotak Ahem.
- [x] Golden ponsel 390×844 untuk Beranda, Riwayat, Validasi (termasuk geser),
      Perangkat, dan layar masuk; golden Perangkat 800×1400 tetap ada.
- [x] Test 360×800 pada skala teks 1,3× untuk keempat tab, plus test header
      (judul/aksi sebaris di atas, tetap menempel saat scroll, tanpa subjudul,
      skala 1,3×).
- [x] Golden deterministik: `nowProvider` + `goldenNow` tetap untuk data demo,
      bukan `DateTime.now`; tick sumbu Y teratas grafik Statistik yang terpotong
      (tampak "~") diperbaiki.

**Bukti:** lihat `progress.md` entri "Batch 1" dan jalankan
`flutter test test/core/large_title_scaffold_test.dart test/core/app_theme_test.dart`.

**Catatan yang sengaja ditunda:** tautan daftar di layar masuk 390×844 masih
rapat di tepi bawah (Batch 3); label latar geser Validasi terpotong kartu
(Batch 3). Strip stat hero Beranda sudah diperbaiki di Batch 2: hanya jam,
tanggal lengkap tetap di Bento.

---

## Batch 2 — Header seksi & hierarki layar (selesai 21 Okt 2026)

Tujuan: menghapus tiga bahasa header seksi yang berbeda dan membuat layar
pengaturan/detail terasa seperti satu produk, bukan daftar `ListTile` polos.

- [x] **Satu widget header seksi.** `SectionHeader` dipindah keluar dari
      `bento_tile.dart`; varian `page`/`inset`, aksi opsional, dan `dense`.
      Dipakai di Beranda, Perangkat, panel Statistik Riwayat, Pengaturan,
      Detail perangkat, dan Kontrol. Header privat `_SectionTitle`/`_SectionLabel`
      di tiga layar itu dihapus.
- [x] **Pengaturan:** header akun hero `primaryContainer` + tiga kartu tonal
      `surfaceContainerLow` + hairline (Privasi dan data, Lanjutan, Tentang);
      `ListTile` di dalam kartu dengan divider inset 16, leading 36, padding 16;
      label seksi biru yang dobel dihapus. Teks penjelas panjang memakai lebar
      penuh di bawah saklar, bukan subtitle yang terhimpit switch.
- [x] **Detail perangkat:** kartu "Informasi perangkat", "Privasi dan data", dan
      "Aksi" (bukan tiga label seksi + baris telanjang). Aksi QR/Kontrol/Log
      menjadi `ActionTile` yang jelas, bukan `ActionChip` mengambang.
- [x] **Kontrol jarak jauh:** header "Aksi cepat" dan "Riwayat perintah";
      aksi dikelompokkan ke kartu; keadaan tanpa perangkat dijelaskan (notice +
      tombol Buka Perangkat + semua aksi nonaktif dengan ikon kunci).
- [x] **Konsistensi jarak:** jarak antar-seksi 24, dalam kartu 12/16; tidak ada
      padding horizontal ganda antara `SectionHeader` dan body layar.
- [x] **Strip stat hero Beranda:** hanya jam (`RelativeTime.timeOnly`) di strip;
      tanggal lengkap tetap di Bento. Label semantik stat ditambahkan.
- [x] Test widget 360×800 + 1,3× untuk Pengaturan, Detail perangkat, dan
      Kontrol; test tanpa perangkat untuk Kontrol; golden ponsel baru untuk
      ketiga layar, golden Beranda diperbarui untuk jam saja, dan golden
      Statistik diperbarui untuk header 16/SemiBold.
- [x] Update `docs/ui_spec.md` dengan pola `SectionHeader`/`SectionCard`/
      `ActionTile` dan struktur tiga layar.

**Definition of done:** tidak ada header seksi privat baru; `flutter analyze`
bersih; test + golden relevan lulus; tidak menyentuh data/skema.

**Bukti (21 Okt 2026):** `dart format .` bersih (206 file, 0 berubah);
`flutter analyze` No issues; `flutter test` **300 lulus**. Golden
`settings_phone_light.png`, `device_detail_phone_light.png`,
`commands_phone_light.png`, `home_tab_light.png`, dan
`history_stats_light.png` diinspeksi manual; tampilan 360×800 @1,3× juga
diperiksa. Tanpa perubahan schema/rules/device atau package.

---

## Batch 3 — Alur masuk, QR, sheet, dan gestur (selesai 21 Okt 2026)

- [x] **Layar masuk 390×844 / 360×640:** tautan "Belum punya akun? Daftar"
      menempel di tepi bawah. Jadikan form scrollable dengan bottom safe padding,
      ringkas hero pada tinggi pendek, dan pastikan CTA + link daftar terlihat
      tanpa terpotong pada 1,3×.
- [x] **QR provisioning:** `Stepper` bawaan Material terlalu tinggi dan
      menyisakan ruang kosong; ganti dengan header langkah kustom (3 langkah,
      progres, satu langkah aktif) yang scrollable. **Jangan ubah payload QR,
      nama field, atau urutan langkah.**
- [x] **ConfirmSheet / ConsentSheet:** `Column(mainAxisSize.min)` bisa overflow
      saat teks panjang + tinggi pendek + 1,3×. Bungkus isi dalam
      `SingleChildScrollView`, batasi tinggi ±85% layar, pertahankan tombol di
      bawah dan fokus aman pada Batal.
- [x] **Petunjuk geser Validasi:** label "Tidak cocok"/"Cocok" di latar
      terpotong kartu sehingga hanya terlihat sebagian. Label kini menjadi pil
      mengambang di atas kartu; latar status hanya ikon.
- [x] Periksa state kosong/error layar masuk, Validasi, Riwayat, Perangkat pada
      360 dp: CTA tidak boleh di bawah lipatan tanpa scroll.
- [x] Test 360×640 dan 390×844 pada 1,3× untuk sheet dan login.
- [x] **Pengaturan / navigation bar Android:** baris Tentang/versi tertutup
      navigation bar meski sudah digulir. Body dibungkus `SafeArea` bawah +
      padding minimum, dan diuji pada 360×800 @1,3× dengan inset 48 dp.

**Definition of done:** tidak ada overflow; alur QR tetap mengirim payload yang
sama; test 1,3× lulus.

---

## Batch 4 — Navigasi, tablet, dan pembersihan

### 4A — Pembersihan & konsistensi (selesai 26 Okt 2026)

- [x] **Kode/token mati:** 62 key l10n non-`@` tanpa referensi di `lib/` +
      `test/` dihapus dari `app_id.arb` dan generated l10n; `radiusBottomNav`
      dihapus; komentar `radiusPill` yang menunjuk konstanta tidak ada
      diperbaiki; `cupertino_icons` dihapus; `mocktail`/`firebase_auth_mocks`
      dipertahankan karena tercantum di `AGENTS.md`; `OfflineBanner`
      dipertahankan untuk U7, bukan dihapus. Lima key login
      (`loginWrongPassword` dkk.) tetap ada karena `failure_message.dart`
      merujuk getter-nya tanpa prefiks `l10n.`.
- [x] **Helper rute:** `ConnectionLogsPath(deviceId)` menghasilkan path log
      per perangkat; detail Perangkat tidak lagi memakai path mentah
      `/pengaturan/koneksi/:deviceId`.
- [x] **Dokumentasi:** README menyebut 29 test rules (bukan 25), skema naik ke
      v0.4 selaras rules v0.4, inventaris widget `ui_spec.md` memakai nama class
      yang benar, komentar thumbnail di `pubspec.yaml` menjadi 200 KB, dan
      status backlog ini disinkronkan.

**Bukti (26 Okt 2026):** `dart format .` bersih (210 file, 0 berubah setelah
format); `flutter analyze` No issues; `flutter test` **324 lulus** (dari 322;
+2 test `ConnectionLogsPath`); golden tidak berubah; `flutter build apk --debug`
sukses. Tanpa perubahan schema/rules/indexes/kode device/perilaku data.

### 4B — Tablet/landscape (belum)

- [ ] `DesignTokens.maxContentWidth` baru dipakai di layar masuk. Terapkan
      max-width + padding adaptif pada empat tab, detail, dan Pengaturan; uji
      800×1280 dan landscape.
- [ ] **Sisa poles:** cek ulang bayangan/hairline kartu, `Stepper` yang sudah
      diganti, dan golden penuh Perangkat setelah perubahan.
- [ ] Regenerasi golden hanya untuk perubahan yang disengaja; inspeksi PNG satu
      per satu.

### 4C — Navigasi layar anak (belum, butuh keputusan produk)

- [ ] Detail Riwayat/Perangkat, QR, Kontrol, Log, dan Pengaturan masih hidup di
      branch navigator sehingga bottom nav tetap terlihat. Putuskan:
      pertahankan (jika produk menginginkan) atau pindahkan ke root navigator +
      verifikasi Hero tetap bekerja. Jangan mengubah route hanya demi estetika
      tanpa retest back/fallback.

---

## U6 — Aksesibilitas lintas layar

- [x] Audit `Semantics` header untuk setiap layar: satu judul, aksi punya label,
      ikon dekoratif di-`ExcludeSemantics`. Dikunci oleh
      `test/core/accessibility_u6_test.dart` (header, chip, avatar).
- [x] Pastikan semua target sentuh ≥48 dp (avatar, chip, tombol ikon, thumbnail)
      — test `segmented_track_test.dart` dan `accessibility_u6_test.dart`.
- [ ] Uji TalkBack alur: masuk → Beranda → Validasi (Cocok/Urungkan) → Riwayat →
      Detail → Pengaturan → QR. **Masih butuh perangkat fisik**; pohon Semantics
      sudah diuji di widget test, jadi jangan diklaim selesai sebelum uji nyata.
- [x] Kontras: `StatusColors.content` lolos AA (≥4,5:1) di atas `container`,
      `surfaceContainerLow`, dan `primaryContainer` — test di
      `accessibility_u6_test.dart`; status tetap punya ikon/label.
- [x] Reduced motion: fade-through, skeleton, Lens Ring, press feedback, dan
      state switcher sudah punya test `disableAnimations` masing-masing; zoom
      foto tetap berfungsi tanpa tween.
- [x] Text scale 1,3× dan 2,0× pada Beranda, Validasi, Riwayat, dan Login. Di
      2,0× kartu Validasi memakai `Wrap` untuk baris kategori + nama perangkat
      (sebelumnya overflow 79 px); 1,0×/1,3× dan golden tidak berubah.

---

## Batch 5 — v3.1 "Lensa hidup" (fondasi + Beranda selesai 27 Nov 2026)

Tujuan: memberi tekstur dan hierarki visual yang lebih kaya tanpa mengubah
fungsi, data, skema, atau jumlah tab. Mockup eksternal hanya dipakai sebagai
acuan komposisi; keputusan produk tetap milik SIGAP-NETRA.

### 5A — Fondasi visual + Beranda (selesai)

- [x] Token baru: `softShadow` (Netra Indigo 6%, blur 24, offset 8),
      `apertureOpacity`, `trendHeight`, `staggerStep`.
- [x] Widget bersama baru: `ApertureBackdrop` (motif lensa dekoratif),
      `StatusAura` (denyut status, hormati kurangi animasi), `AnimatedNumber`,
      `StaggeredIn`, `TrendSparkline`. `SectionCard` mendapat varian
      `elevated`; `BentoTile` memakai `surfaceContainerLowest` + soft shadow.
- [x] Beranda: hero dengan motif lensa + aura + strip stat berlabel
      **Status / Baterai / Terakhir aktif**; KPI menunggu beranimasi; kartu
      **Aktivitas 7 hari** dari maksimal 100 pembacaan terbaru (caption ukuran
      sampel, bukan klaim total server); aktivitas 5 baris dalam satu
      `SectionCard` dengan chip status berikon.
- [x] Tablet/landscape: konten Beranda dibatasi `maxContentWidth` 640 dan
      dipusatkan; golden tablet baru.
- [x] Istilah heartbeat: "Sinkron terakhir" → **"Terakhir aktif"** di Beranda
      (hero + bento). Tidak ada klaim sinkronisasi cloud yang tidak terbukti.
- [x] l10n baru (`homeStatusLabel`, `homeTrend*`), `docs/ui_spec.md` v3.1,
      test widget + golden ponsel/tablet.

**Bukti:** lihat entri `progress.md` 27 Nov 2026 dan jalankan
`flutter test test/features/home/presentation/`.

### 5A2 — v3.2 tema mockup + Beranda kurang polos (selesai 27 Nov 2026)

Owner desain menyetujui tema mengikuti mockup, termasuk gradient lembut,
tetapi **tidak** menyalin komposisi 1:1. Dekorasi sengaja divariasikan supaya
tetap membaca sebagai SIGAP-NETRA.

- [x] Latar `#F6F6FB` → **`#F3F1FC`** (lavender lebih berwarna); token gradient
      sambut `#EDE9FF → #FAF8FF`.
- [x] `ApertureBackdrop` diperbarui: tiga busur dengan sudut/tebal berbeda,
      tujuh titik blade Amber, titik fokus, sapuan radial, dan busur tandingan
      di kiri bawah. Perbaikan regresi: `withValues` **mengganti** alpha, jadi
      sapuan memakai `color.a * 0.9` agar tidak menggelap kartu.
- [x] Banner salam baru di Beranda (judul tetap "Beranda" di app bar): eyebrow
      SIGAP-NETRA, "Selamat datang", "Pantau perangkat pendamping Anda", lensa
      mini. Teks statis, tanpa angka/klaim status.
- [x] Hero memakai gradient `primaryContainer → surfaceContainerLowest`; badge
      ikon KPI 40 dp bernada; batang tren dirampingkan (maks 22 dp, ujung 6 dp)
      + garis dasar tipis.
- [x] l10n `homeGreeting*`; seluruh golden diregen (>14 berkas) karena perubahan
      latar; golden ponsel & tablet Beranda diinspeksi manual.

**Bukti:** `flutter analyze` No issues; `flutter test` 351 lulus.

### 6A — v4 Beranda ~90% mirror mockup (selesai 28 Nov 2026)

- [x] Aset hero awal `assets/images/hero_glasses.png` diganti dengan rancangan
      produk resmi owner `assets/images/design_kacamata_beranda.png`; varian
      tampilan pangkas/transparan memakai `assets/images/design_kacamata_beranda_trim.png`
      melalui `kHeroGlassesAsset`. Screenshot mockup utuh **tidak** ikut disimpan.
- [x] `GradientHeader`: app bar ungu `#4534D8 → #6C5DF0` + dua pita gelombang
      + busur lensa; dipasang lewat opsi `gradientHeader/headerTitle/tagline`
      di `LargeTitleScaffold` (default false → layar lain tidak berubah).
      Brand + tagline, avatar tanpa bell. Title dibungkus `FittedBox(scaleDown)`
      agar tidak overflow di 360 dp @1,3× (regresi 188 px ditemukan & fixed).
- [x] Beranda: kartu status ringkas (Status/Baterai/Terakhir aktif), dua aksi
      cepat, hero kacamata, 3 KPI (Total/Kecocokan/Menunggu), aktivitas, lalu
      detail pendukung. Ring akurasi 78 dihapus; golden test disesuaikan.
- [x] Tidak diambil dari mockup: bell, Live Preview, Waktu Proses, delta
      `+12%/-1%`, Simpan Hasil, ikon scan — tidak ada data/fitur nyatanya.
- [x] l10n baru (`homeHeaderTagline`, `homeKpi*`); test widget & golden
      ponsel/tablet diperbarui; `precacheAsset` helper untuk aset hero.

**Bukti:** `dart format .` bersih; `flutter analyze` No issues found;
`flutter test` 351 lulus.

### 5B — Validasi dek horizontal (belum)

- [ ] Ganti tumpukan kartu vertikal dengan dek horizontal: swipe = Cocok /
      Tidak cocok, tap kartu samping = pindah fokus, kartu selesai tetap
      terlihat dengan status dan bisa diurungkan. Tombol setara tetap ada.
- [ ] Jangan ubah aturan validasi: hanya `validationStatus/validatedBy/
      validatedAt`; hitungan tetap validasi manusia.

### 5C — Riwayat & Statistik (belum)

- [ ] Pil filter dan ringkasan harian yang lebih kaya; grafik tetap
      `CustomPaint` tanpa paket baru.
- [ ] Jangan menambah klaim angka yang tidak berasal dari `count()`/halaman
      yang sudah dimuat.

### 5D — Navigasi & tablet lanjutan (belum)

- [ ] Terapkan max-width/padding adaptif ke tab lain, detail, dan Pengaturan;
      uji 800×1280 dan landscape.

### 5E — Aksesibilitas v3.1 (belum)

- [ ] Audit semantik widget baru (`AnimatedNumber` tidak boleh dibacakan
      berulang, `TrendSparkline` satu label ringkasan, `ApertureBackdrop`
      di-exclude).
- [ ] Uji reduced motion: `StaggeredIn`, `StatusAura`, dan `AnimatedNumber`
      langsung menampilkan keadaan akhir.

---

## Definition of done tiap batch

1. `dart format .` bersih.
2. `flutter analyze` tanpa issue.
3. `flutter test` lulus (golden diinspeksi, bukan hanya "hijau").
4. `progress.md` diperbarui dengan apa yang berubah + angka verifikasi.
5. Deskripsi commit siap copy-paste; **tanpa** `git commit`/`push`.
