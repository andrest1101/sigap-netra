# Refactor Final UI/UX — Catatan Eksekusi 6 Batch

Dokumen kerja sementara untuk menyelesaikan audit UI/UX Desember 2026.
**Hapus file ini setelah seluruh batch selesai dan diverifikasi.**

Aturan yang berlaku sama dengan `docs/ui_refinement_backlog.md`:

- Tidak mengubah skema Firestore, rules, protokol perangkat, atau perilaku data.
- Semua string tampil lewat `lib/l10n/app_id.arb`.
- Tidak menambah package tanpa persetujuan owner.
- Setiap batch diverifikasi: `dart format .` → `flutter analyze` → `flutter test`
  → inspeksi golden satu per satu → update `progress.md`.
- AI tidak melakukan `git commit`/`git push`. `git add` dan deskripsi commit
  disiapkan untuk pemilik repo.
- Satu batch satu tema; jangan mencampur refactor yang tidak berhubungan.

**Status:** Batch 1–4 selesai · Batch 5 belum · Batch 6 menunggu keputusan owner.

---

## Batch 1 — Header P0 + sistem aksi header (selesai 5 Des 2026)

**Masalah:** ikon aksi header gradient (`refresh` di tab Perangkat, `⋯` di tab
Riwayat) memakai warna default `onSurfaceVariant` di atas violet `#3337D6` →
kontras ≈1,2:1 (WCAG 1.4.11 butuh ≥3:1). Avatar Pengaturan memakai
`primaryContainer` terang sehingga tidak satu bahasa dengan ikon putih.

**Pekerjaan:**

- [x] Widget baru `core/widgets/header_action_bar.dart`: lingkungan
      `IconButtonTheme` putih untuk seluruh aksi header gradient, lengkap dengan
      target sentuh 48 dp (tema lokal menggantikan tema global, bukan
      menggabungkan, jadi `minimumSize` ditulis ulang di sini).
- [x] `LargeTitleScaffold` merender aksi lewat `HeaderActionBar` sehingga aksi
      baru otomatis ikut aturan putih.
- [x] `SettingsAvatarButton(onGradient: true)`: lingkaran putih 16%, border
      putih 45%, inisial/ikon putih, lencana gear putih dengan ikon violet.
      Varian default (tanpa `onGradient`) tidak berubah.
- [x] Empat tab akar memakai `onGradient: true`; urutan aksi diseragamkan
      menjadi `penanda simulasi → aksi sekunder → avatar Pengaturan`.
- [x] `docs/ui_spec.md`: aturan warna/urutan aksi header + inventaris widget.
- [x] Test: kontras ikon aksi header, avatar mode gradient, target sentuh.
- [x] Golden empat tab + Statistik Riwayat diregenerasi dan diinspeksi.

**Bukti verifikasi:** `dart format .` bersih; `flutter analyze` No issues;
`flutter test` **402 lulus** (+3 test baru: kontras ikon header, judul/aksi
sebaris di header gradient, avatar `onGradient`); `flutter build apk --debug`
menghasilkan `app-debug.apk`. 8 golden diregenerasi dan diinspeksi manual.
Tanpa perubahan skema/rules/device/package.

**Commit (siap copy-paste oleh owner):**

- `fix(header): make root header actions readable on violet gradient`
- `test(header): lock header action contrast and gradient avatar`
- `docs(ui): document header action rules and batch plan`

---

## Batch 2 — Konsistensi tinggi & grid header (selesai 5 Des 2026)

**Masalah:** tinggi header berbeda antar tab (Beranda tanpa caption), header
Validasi berubah tinggi saat antrean muncul/hilang, isi header tidak mengikuti
`maxContentWidth` di tablet, dan judul header terpotong pada teks 1,3×–2,0×
saat penanda simulasi tampil.

**Pekerjaan:**

- [x] Caption header selalu ada → tinggi seragam: Beranda memakai
      `homeHeaderTagline`, Validasi memakai `validationHeaderSubtitle` saat
      antrean kosong dan progres "1 dari N" saat antrean ada.
- [x] Isi header dibungkus `maxContentWidth` + dipusatkan (`Center` +
      `ConstrainedBox`) agar judul dan avatar sejajar kolom body di tablet.
- [x] `GradientHeader(bottomInset: 3)` + `_HeaderWavePainter.bottomInset`:
      gelombang ditarik naik sebesar garis progres sehingga keduanya tidak
      bertumpuk; garis tetap `Positioned` (tidak mengubah tinggi header).
- [x] Judul header seragam lewat `LargeTitleScaffold` (satu `maxLines: 1` +
      ellipsis); override `headerTitle` duplikat di Beranda/Validasi dihapus.
      `SimulationBadge` menyusut menjadi ikon pada skala teks >≈1,4× atau lebar
      <360 dp, label Semantics tetap utuh.
- [x] Test: tinggi header empat tab sama, caption ada di setiap tab, garis
      progres tidak mengubah tinggi, header tablet sejajar kolom 640, badge
      ringkas pada teks 1,8×.
- [x] Golden `home_tab`, `home_tablet`, `device_tab*`, `history_*`,
      `validation_tab`, `validation_swipe` diregenerasi dan diinspeksi.

**Bukti verifikasi:** `dart format .` bersih; `flutter analyze` **No issues**;
`flutter test` **407 lulus** (+5 test baru); `flutter build apk --debug`
menghasilkan `app-debug.apk`; golden diinspeksi satu per satu. Tanpa perubahan
skema/rules/device/package.

**Commit (siap copy-paste oleh owner):**

- `fix(header): equalize header height and align with content grid`
- `test(header): lock equal header height and compact simulation badge`
- `docs(ui): document uniform header caption and grid`

---

## Batch 3 — Layar anak + Pengaturan v4 (selesai 5 Des 2026)

**Masalah:** `BackAppBar` menyatu dengan body (latar sama, elevation 0,
`scrolledUnderElevation` 0) sehingga tidak ada batas visual; delapan layar
belum dibatasi `maxContentWidth`; Log Koneksi menampilkan judul ganda
(AppBar dan tab pertama memakai `eventsTitle`); header terasa tinggi; kartu QR
Wi-Fi lebih kecil dari kartu Sinkronkan; Pengaturan belum di-refactor.

**Pekerjaan:**

- [x] `BackAppBar`: permukaan putih `surfaceContainerLowest` + hairline bawah
      `outlineVariant`, `elevation`/`scrolledUnderElevation` 0.
- [x] Widget bersama `ContentWidth` (640 dp, dipusatkan) diterapkan ke
      Pengaturan, Detail Perangkat, Kontrol, Detail Riwayat, Log Koneksi,
      Pasang Wi-Fi, Validasi, dan Riwayat.
- [x] Log Koneksi: tab pertama menjadi **Koneksi** (`eventsTabLabel`),
      menghilangkan judul ganda dengan app bar.
- [x] Header akar dirampingkan: padding atas 4 dp, jarak judul→caption 4 dp,
      padding bawah 12 dp.
- [x] Tagline Beranda dipersingkat: "Pantau, validasi, dan kelola perangkat".
- [x] Aksi cepat Perangkat: label **Sinkronkan** (`commandsSyncNowShort`) dan
      baris `IntrinsicHeight` + `Expanded` sehingga kartu QR Wi-Fi dan
      Sinkronkan sama tinggi.
- [x] Avatar Pengaturan: glyph gear penuh (`settings_rounded`) menggantikan
      inisial "S"/orang, dua varian warna (terang & gradient).
- [x] Pengaturan di-refactor v4: hero akun bergradient + cincin lensa,
      eyebrow AKUN, tombol Keluar outlined stadium; header seksi berikon;
      subtitle menyatu di saklar; kartu Tentang dengan `LogoMark`, tagline,
      dan versi; `ContentWidth` 640.
- [x] Test: `child_screen_shell_test` (ContentWidth 390/1000, tinggi
      diteruskan ke ListView, BackAppBar hairline + tombol kembali), tinggi
      kartu QR = Sinkronkan, Pengaturan v4 (hero, ikon seksi, kartu Tentang,
      tablet 640), label tab Koneksi.
- [x] Golden seluruh suite diregenerasi dan diinspeksi satu per satu.

**Bukti verifikasi:** `dart format .` bersih; `flutter analyze` **No issues**;
`flutter test` **418 lulus** (+11 test baru); `flutter build apk --debug`
menghasilkan `app-debug.apk`; golden diinspeksi satu per satu. Tanpa perubahan
skema/rules/device/package.

**Commit (siap copy-paste oleh owner):**

- `fix(ui): add child app bar boundary and content grid`
- `feat(settings): rebuild settings as v4 account hero and icon sections`
- `fix(devices): equalize quick action cards and shorten sync label`
- `test(ui): cover content width, child app bar, and settings v4`
- `docs(ui): document child screen shell and settings v4`

---

## Batch 4 — Perbaikan defect per halaman (selesai 6 Des 2026)

**Masalah:** ilustrasi hero Beranda diskalakan 1,2 sehingga menimpa teks di
tablet; lencana amber lupa sandi mengambang di tepi layar; istilah
"Terakhir terlihat" berbeda dari Beranda; chip "Saring" jatuh sendirian ke
baris kedua; tepi foto login masih terbaca sebagai kotak tempel.

**Pekerjaan:**

- [x] **Hero Beranda tablet:** hapus `Transform.scale` 1,2; ilustrasi memakai
      `BoxFit.contain` di kolomnya. Test geometri memastikan rect teks tidak
      beririsan dengan rect gambar dan gambar tetap di dalam kartu.
- [x] **Lupa kata sandi:** bingkai ilustrasi 132 dp dipusatkan; lencana amber
      menempel di sudut kartu, bukan mengambang di tepi layar. Test jarak
      pusat lencana ke pusat amplop.
- [x] **Istilah `lastSeen`:** `deviceLastSeenLabel` → **"Terakhir aktif"**
      (selaras dengan Beranda), termasuk l10n generated.
- [x] **Riwayat:** empat chip filter selalu satu baris pada 360 dp — chip
      kategori tanpa ikon avatar, padding 5/4, jarak 6 dp, tap target tetap.
- [x] **Login:** `AuthDeviceHero` memakai dua `ShaderMask` `dstIn`
      (horizontal + vertikal) dan `ClipRRect` radius hero; tepi foto memudar
      ke latar aurora sebenarnya, bukan ditutup lapisan warna solid.
- [x] Test baru (+3) dan `history_screen_test` memuat font aplikasi.
- [x] Golden Beranda ponsel/tablet, Login, Lupa Kata Sandi, Riwayat, dan tab
      Perangkat diregenerasi lalu diinspeksi satu per satu.
- [ ] **Opsional (keputusan owner):** banner status di bawah Beranda yang
      menduplikasi kartu status atas — belum diubah, menunggu keputusan.

**Bukti verifikasi:** `dart format .` bersih; `flutter analyze` **No issues**;
`flutter test` **421 lulus** (+3); `flutter build apk --debug` menghasilkan
`app-debug.apk`. Tanpa perubahan skema/rules/device/package.

**Commit (siap copy-paste oleh owner):**

- `fix(home): keep hero illustration inside its column on tablet`
- `fix(auth): anchor reset badge and feather login photo edges`
- `fix(history): keep all filter chips on one row at 360 dp`
- `fix(devices): align last active wording with home`
- `test(ui): lock hero geometry, reset badge, and chip row`
- `docs(ui): document batch 4 page fixes`

---

## Batch 5 — Test & dokumentasi (selesai 6 Des 2026)

- [x] Test path header gradient: cabang non-gradient dihapus dari
      `LargeTitleScaffold`, `gradientHeader`/`headerTitle`/`bottom` ikut dihapus,
      dan `large_title_scaffold_test` kini menguji jalur render yang dipakai
      aplikasi.
- [x] `DesignTokens.headerHeight` dihapus (tidak dipakai; tinggi header
      mengikuti isi).
- [x] `docs/ui_spec.md` disinkronkan: warna header `#3337D6 → #5558E8`, bullet
      "app bar tanpa gradien" dihapus, caption dijelaskan di header tetap,
      tinggi header mengikuti isi.
- [x] Golden Beranda ponsel/tablet diregenerasi setelah aset hero berubah;
      golden baru halaman Daftar dibuat dan diinspeksi. Golden lain tidak
      berubah sehingga tetap sama.
- [x] `progress.md` diperbarui.

**Permintaan owner tambahan (6 Des 2026) yang ikut diselesaikan:**

- [x] Daftar akun tidak lagi bottom sheet: `SignUpSheet` dihapus, diganti
      halaman penuh `SignUpScreen` di route `/daftar` (aurora, lockup merek,
      eyebrow AKUN PENDAMPING, strip manfaat, kartu form, kartu privasi,
      footer Masuk). Router mengizinkan tanpa sesi dan mengalihkan pengguna
      aktif ke Beranda.
- [x] Latar putih di belakang ilustrasi kacamata Beranda dihapus dari aset
      (`design_kacamata_beranda_trim.png`), sehingga gradient kartu tampil
      menembus rongga tali dan ilustrasi menyatu dengan kartu biru.

**Commit:**

- `test(ui): cover gradient header path and refresh tablet goldens`
- `docs(ui): sync header spec with implementation`
- `feat(auth): replace sign-up sheet with full page`

---

## Batch 6 — Offline banner (belum, butuh keputusan + menyentuh data layer)

**Masalah:** `OfflineBanner` tidak pernah dipakai dan `isFromCache` tidak pernah
dibaca, sehingga data cache tampil tanpa peringatan "mungkin sudah tidak
terbaru" (AGENTS §8).

- [ ] Stream repository mengembalikan status cache (`(items, isFromCache)`).
- [ ] Tampilkan `OfflineBanner` di empat tab akar dan layar anak yang memuat data.
- [ ] Test mapping `isFromCache` (data layer) + widget test banner.

**Commit:**

- `feat(offline): surface cached and stale data state`

---

## Keputusan owner yang masih terbuka

1. Isi header Beranda (tagline brand mockup / subtitle pendek / tetap kosong). **Diputuskan Batch 3: tagline pendek "Pantau, validasi, dan kelola perangkat".**
2. Header tetap saat scroll (rekomendasi) atau collapse. **Diputuskan Batch 2: tetap.**
3. Banner status bawah Beranda: pertahankan / hapus / ubah isi. **Diputuskan 6 Des 2026: dihapus** (duplikasi kartu status atas); waktu terakhir aktif dipindah ke kartu status.
4. Warna header: pertahankan sampel mockup + perbaiki dokumen (rekomendasi) atau
   selaraskan ke seed `#4A47D6`.
5. Batch 6 sekarang atau ditunda.
