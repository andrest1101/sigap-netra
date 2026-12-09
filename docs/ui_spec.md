# Spesifikasi UI — SIGAP-NETRA App (v4.4: identitas visual "Lensa", alur masuk aurora)

Dokumen ini adalah **sumber kebenaran sisi antarmuka (UI)**. Versi lama (tema teal) sudah dihapus; riwayat git tetap menyimpannya bila perlu dirujuk.

**v3.1 (27 Nov 2026):** penyegaran visual tanpa mengubah fungsi, data, atau skema. Perubahan inti: motif bukaan lensa dekoratif, soft shadow tipis **hanya** pada kartu ringkasan, angka KPI beranimasi, tren 7 hari, dan baris aktivitas yang dikelompokkan dalam kartu. Identitas warna, tipografi, radius, dan 4 tab tetap v3.

**v3.2 (27 Nov 2026):** penyempurnaan lanjutan atas persetujuan owner desain. Latar lavender sedikit lebih berwarna, gradient lembut dipakai pada banner salam & hero Beranda, dekorasi lensa divariasikan (tiga busur + blade diafragma + sapuan radial + busur tandingan), badge ikon KPI diperbesar, dan batang tren dirampingkan. **Fitur, data, skema, jumlah tab, dan Bahasa Indonesia tidak berubah.** Mockup menjadi acuan tema/komposisi, bukan spesifikasi literal — dekorasi sengaja dibedakan agar tetap identik dengan SIGAP-NETRA.

**v4.0 (28 Nov 2026):** owner meminta **~90% mirror mockup** dan secara eksplisit melonggarkan `ui_spec.md`/`PRD.md` untuk refactor ini. Prioritas: layout, style, tema, dan dekorasi mengikuti mockup; fitur & isi data tetap sama. Beranda memakai header gradient, status perangkat, hero kacamata, tiga KPI dan aktivitas. Validasi memakai header gradient, foto 16:9, kartu hasil bacaan, confidence/jarak/waktu hanya dari data yang tersedia, tombol keputusan Cocok/Tidak cocok, dan catatan info. Riwayat/Perangkat memakai header gradient yang sama. Yang **tidak** diambil dari mockup: bell, klaim `Live Preview`, `Waktu Proses`, delta `+12%/-1%`, tombol `Simpan Hasil`, dan ikon scan — semuanya tidak punya sumber data/fitur nyata. Keputusan ini menggantikan bagian dari v3 yang bertentangan; bagian lain tetap berlaku.

**v4.1 (29 Nov 2026):** penyempurnaan khusus tab Validasi tanpa mengubah fitur,
data, atau skema. Progres antrean pindah ke chrome header (subjudul + garis
3 dp); filter menjadi segmented 48 dp dengan thumb meluncur; kartu menjadi satu
lembar utuh (foto **4:3**, menggantikan sebutan 16:9 di catatan v4.0) yang
mengintip di carousel; dock aksi dipangkas menjadi dua pil 52 dp. Swipe tetap
hanya navigasi. Detail di §5.2 menggantikan deskripsi Validasi versi sebelumnya.

**v4.2 (30 Nov 2026):** penyegaran tab Riwayat agar mengikuti panel Riwayat
mockup tanpa mengubah fitur, data, atau skema. Segmen **Daftar | Statistik**
memakai track stadium dengan thumb meluncur (pola filter Validasi), dan daftar
kini berupa **satu kartu per pembacaan**: thumbnail, label `{jenis} — {nilai}`,
status berwarna, keyakinan/jarak sebagai teks tenang, nomor + jam, glyph status
bulat, dan chevron. Filter, grup per hari, geser-hapus, paginasi, ekspor, dan
detail tetap sama. Detail di §5.3.

**v4.3 (30 Nov 2026):** perbaikan proporsi kartu Validasi. Kartu antrean kini
**dipusatkan horizontal** (`padEnds: true`) sehingga jarak kiri/kanan sama di
layar ponsel maupun jendela desktop; tepi kartu tetangga tetap mengintip sebagai
isyarat geser. Panel "Gambar tidak diunggah" diganti menjadi **panel ringkas
148 dp** (bukan tinggi foto 4:3) agar kartu tanpa foto tidak melompong dan
metriknya tidak terdorong ke bawah lipatan. Foto asli tetap 4:3; fitur, data,
dan skema tidak berubah. Detail di §5.2.

**v4.4 (1 Des 2026):** alur masuk disegarkan mengikuti mockup owner tanpa
mengubah fungsi, data, atau skema. Login mendapat latar **aurora lavender**
(`SoftAuroraBackdrop`), foto device yang dilebur ke tema (`AuthDeviceHero`),
kartu tiga janji produk, field pil putih, CTA gradien (`GradientPillButton`),
baris **Ingat saya** (prefill email) + **Lupa kata sandi?**, bonus halaman
**`/lupa-sandi`** yang berfungsi penuh lewat Firebase Auth
`sendPasswordResetEmail`, dan **onboarding 3 halaman** (`/onboarding`) yang
tampil sekali per instalasi sebelum login. Tab utama tetap "Lensa" datar;
gradien/glow hanya dipakai di alur masuk. Detail di §5.7 dan §5.8.

**v4.5 (1 Des 2026):** area sentuh segmented Riwayat dan Validasi diperluas
menjadi seluruh tinggi track (48 dp) melalui widget bersama `SegmentedTrack`;
gaya visual dan perilaku pilihan tetap sama. Tab Perangkat disegarkan mengikuti
bahasa visual v4: kartu status hero dengan baterai, empat aksi cepat dalam grid,
kartu volume terpisah, dan timeline aktivitas berpermukaan terang. Semua aksi,
data, rute, dan kontrak cloud tetap sama. Detail di §5.2, §5.3, dan §5.4.

**Motion v1 (1 Des 2026):** navigasi push antarlayar memakai transisi bersama
fade + slide vertikal sangat ringan (8 dp, 250 ms, ease-out), menghormati
preferensi Reduce Motion sistem. Perpindahan empat tab tetap memakai
fade-through yang sudah ada; animasi khusus (Validasi, onboarding, QR, grafik,
angka, foto, status) tetap menjadi pemilik transisinya sendiri. Jangan
mengulang entrance pada setiap snapshot realtime dan jangan menganimasikan
dekorasi tanpa fungsi. Detail kebijakan dan matriks cakupan di §2.1.

**Motion Statistik v2 (1 Des 2026):** grafik Riwayat tumbuh halus ketika
pengguna berpindah antara 7 hari dan 4 minggu; pembaruan agregat realtime dalam
rentang yang sama tidak memutar ulang grafik. Ring akurasi dan angka KPI
berhitung menuju nilai baru. Motion mengikuti `MotionPolicy`/Reduce Motion dan
tidak mengubah data agregat, rumus, query, atau aksesibilitas label grafik.

**Motion v3 (8 Des 2026):** gerak dipertegas tanpa mengubah karakter tenang:
push 300 ms dengan geser 4% + skala 0,985 → 1, fade-through tab 2% + geser
horizontal 1,5% sesuai arah + dorongan naik 1%, `MotionSwitcher` 2,5% + skala
0,99, `StaggeredIn`
18 dp dengan kurva emphasized, dan tekan kartu 0,97/160 ms. Notice (banner
cache) tumbuh-memudar; garis progres header dan busur Lens Ring menganimasikan
perubahan nilai. Detail di §2.1.

**Tujuan:** semua **fungsi dan fitur sama** dengan aplikasi Kotlin lama, tetapi tampilan, warna, tata letak, dan widget dirancang ulang agar jelas aplikasi milik tim SIGAP-NETRA — bukan salinan aplikasi lama.

Pengguna: **pendamping / keluarga / peneliti** (bukan penyandang tunanetra). Platform: Android (prioritas uji), iOS (kode lintas platform). Material 3, **terang-saja** (keputusan produk 2026-10-18: mode gelap dihapus). Semua teks Bahasa Indonesia lewat `lib/l10n/app_id.arb`.

---

## 1. Konsep Desain: "Lensa"

SIGAP-NETRA = mata/lensa untuk pengguna. Identitas visual berangkat dari **lensa kamera**: bentuk lingkaran, cincin diafragma, fokus. Karakter: **tenang, jelas, modern, kontras tinggi** (konteks aksesibilitas), bukan dashboard "hijau-gradien".

Elemen khas (signature):

- **Lens Ring** — cincin lensa dengan dua bahasa bentuk: **nilai** (kecocokan, baterai) = track penuh + busur progres **kontinu** di atasnya dengan ujung membulat — terbaca "timbul keluar" (pola donut); **menunggu alat** = 24 segmen diafragma + cincin "fokus" berdenyut. Widget: `core/widgets/lens_ring.dart` (`CustomPainter`).
- **Motif bukaan lensa** — tiga **busur** dengan sudut/ketebalan berbeda, tujuh titik blade diafragma, titik fokus, sapuan radial lembut, dan satu busur tandingan di sudut kiri bawah. Opasitas rendah di latar/hero. Dekoratif, tidak menangkap sentuhan, tidak dibacakan screen reader. Widget: `ApertureBackdrop` (`CustomPaint`). Bukan lingkaran polos mockup — sengaja divariasikan.
- **Header gradient ungu yang menempel saat scroll** — gelombang dekoratif `GradientHeader`, judul 18/SemiBold sebaris aksi, caption kontekstual di bawahnya, dan avatar Pengaturan. Semua tab akar memakai satu jalur render ini; cabang app bar datar lama sudah dihapus.
- **Bento grid** untuk ringkasan angka (bukan baris 3 statistik), dengan angka yang berhitung halus saat nilai berubah (`AnimatedNumber`).
- **Kartu tonal** (warna permukaan M3 bertingkat) untuk semua permukaan. **Soft shadow tipis hanya untuk kartu ringkasan** (hero, KPI/bento, tren) agar terangkat dari scaffold lavender; kartu seksi dan baris daftar tetap hairline tanpa shadow. Ini pengecualian sadar v3.1, bukan kembalinya "kartu putih bershadow".

## 2. Design Tokens

### 2.1 Motion

- Navigasi push: fade + slide 4% + skala 0,985 → 1, 300 ms masuk dan 250 ms
  balik, kurva emphasized decelerate. Route tab tidak memakai transisi ini
  karena shell sudah mengelola fade-through.
- Komponen: cepat 200 ms, standar 250 ms, tekan 160 ms, penekanan maksimum
  300 ms; kurva standar `easeOutCubic` untuk perubahan state kecil, kurva
  emphasized untuk entrance dan transisi halaman.
- Hormati `MediaQuery.disableAnimations`: durasi navigasi menjadi nol dan
  motion non-esensial harus disederhanakan. Informasi/status tetap disampaikan
  secara visual dan semantik tanpa bergantung pada animasi.
- Entrance konten hanya saat masuk pertama, bukan pada setiap rebuild/snapshot.
  Perubahan realtime cukup menganimasi nilai/indikator yang benar-benar berubah.
- Konten tab dengan `LargeTitleScaffold` memakai satu entrance fade + slide
  10 dp/250 ms; `EmptyView`/`ErrorView` standalone mengikuti pola yang sama.
  Layar anak dan layar auth (pengaturan, detail, log, QR, perintah, login,
  onboarding, lupa sandi) memakai entrance satu kali yang sama pada body.
  `StaggeredIn` menggunakan token motion standar. Hindari membungkus konten
  `LargeTitleScaffold` sekali lagi dengan entrance yang sama.
- Pergantian state **di dalam** satu layar (loading → data, data → error,
  Daftar ↔ Statistik, tab log) memakai `MotionSwitcher`: cross-fade + geser
  masuk 2,5% + skala 0,99. Key anak mewakili **jenis state**, bukan isi data,
  sehingga snapshot realtime pada state yang sama tidak memutar ulang animasi.
  Transisi tab fade-through memakai skala masuk 2% (0,98 → 1), geser
  horizontal 1,5% sesuai arah tab, dan dorongan naik 1% agar terasa menguat
  tanpa menyamar sebagai push hierarkis, tanpa mengubah layout akhir.
- Aksi utama (validasi, QR, command) tidak boleh tertunda oleh animasi; feedback
  tidak boleh menutupi konfirmasi atau membuat target sentuh berubah posisi.
- Surface kartu yang memang interaktif memberi feedback tekan scale-in halus
  (0,97; 160 ms) dengan ripple/fokus InkWell tetap aktif; hanya saat ditekan,
  tanpa perubahan layout. Berlaku untuk tile beraksi, baris aksi aktif, kartu
  Riwayat/Validasi/Beranda/Perangkat, langkah Wi-Fi, dan tombol keputusan
  Validasi (bentuk pil via `customBorder`). Bukan kartu statis. Reduce Motion
  menghilangkan transformasi.
- Micro-interaction v2: tombol utama bergradien dan CTA bulat onboarding
  mengecil ringan saat pointer ditekan, tetap mempertahankan ripple dan target
  sentuh. Chip status memudarkan label/ikon saat status berubah dan
  menganimasikan warna latar tanpa mengandalkan warna sebagai satu-satunya
  informasi. Pesan error/sukses auth masuk dengan tinggi yang tumbuh halus;
  catatan informasi statis tidak dianimasikan.
- Notice (banner cache/offline) muncul dan hilang lewat `AnimatedNotice`:
  tinggi dan opacity dianimasikan, konten di bawah tidak melompat. Garis
  progres header dan busur Lens Ring menganimasikan **perubahan** nilai;
  build pertama tidak dianimasikan sehingga keadaan awal identik dengan
  sebelumnya.
- Angka akurasi KPI Beranda berhitung saat agregat berubah. Batang Statistik
  tumbuh berurutan dari kiri ke kanan dalam satu durasi standar; snapshot pada
  rentang sama tidak mengulang animasi. Baris Riwayat yang baru dimuat memakai
  entrance bertahap dengan key stabil agar kartu yang telah tampil tidak
  mengulang animasi pada rebuild; pola `Dismissible` dan pagination tetap
  dipertahankan.
- Provisioning Wi-Fi: garis progres bergerak di antara langkah; angka langkah
  berganti ke centang dengan fade/skala; panel QR muncul dengan skala tipis
  (area dan ukuran akhir QR tidak berubah). Countdown hanya memudarkan angka
  baru, sementara keadaan berhasil menumbuhkan cincin sekali dan menghadirkan
  centang. Tidak ada gerak berulang baru di luar Lens Ring fokus yang telah
  ada. Semua motion mengikuti `MotionPolicy`; Reduce Motion langsung
  menampilkan nilai/state akhir.

### Warna

| Token                                              | Nilai                                                  |
| -------------------------------------------------- | ------------------------------------------------------ |
| `brandSeed` (Netra Indigo)                         | `#4A47D6` (`ColorScheme.fromSeed`, varian _tonalSpot_) |
| `accent` (Lensa Amber, dipakai sebagai `tertiary`) | `#F5A524`                                              |
| `background`                                       | `#F3F1FC` (lavender terang, v3.2)                       |
| `welcomeGradient*`                                 | `#EDE9FF` → `#FAF8FF` (gradient lembut, v3.2)          |
| `headerViolet*`                                    | `#3337D6` → `#5558E8` (header gradient v4)             |
| `surfaceContainer*`                                | dari skema M3                                          |
| `ok` (Terhubung / Cocok)                           | `#1E9E63`                                              |
| `bad` (Terputus / Tidak cocok / Error)             | `#D64550`                                              |
| `warn` (Menunggu / Peringatan)                     | `#E5A00D`                                              |
| `neutral` (Belum / Tidak tersedia)                 | `#6B6F80`                                              |

`ok / bad / warn / neutral` didefinisikan sebagai `ThemeExtension` (`StatusColors`) — jangan memakai warna mentah di widget. Semua pasangan teks/latar harus lolos kontras WCAG AA (4.5:1 teks normal, 3:1 teks besar/ikon). Warna **tidak boleh** menjadi satu-satunya pembawa makna: selalu sertakan ikon atau label (✓ Cocok, ✕ Tidak cocok, • Belum).

Seed warna hanya berada di `core/theme/design_tokens.dart`; mengganti identitas warna = mengubah satu konstanta.

### Tipografi

Satu keluarga: **Plus Jakarta Sans** (di-_bundle_ sebagai asset di `assets/fonts/`, tanpa unduhan saat runtime; cek lisensi OFL). Angka statistik memakai `FontFeature.tabularFigures()`.

Tanda baca copy UI mengikuti Bahasa Indonesia baku: titik, koma, titik dua, dan titik tengah (`·`) sebagai pemisah metadata. **Hindari em dash (`—`)** agar teks tidak terasa hasil generate; tanda pisah panjang hanya boleh muncul di kutipan atau kode.

| Peran                             | Gaya                  |
| --------------------------------- | --------------------- |
| Judul tab akar (app bar)          | 18 / SemiBold         |
| Judul layar anak (app bar)        | 18 / SemiBold         |
| Title                             | 18 / SemiBold         |
| Body                              | 14 / Regular          |
| Label / chip                      | 12 / SemiBold         |
| Angka besar (bento, hasil bacaan) | 32–40 / Bold, tabular |

### Bentuk, spasi, elevasi

- Grid 4 dp; padding halaman 20; jarak antar-seksi 24.
- Radius: **hero card 28**, kartu 20, thumbnail 14, input 14, bottom sheet atas 28, tombol utama & chip **bentuk pil (stadium)**.
- Elevasi: **tonal** untuk kartu seksi dan daftar (garis 1 px `outlineVariant` bila perlu pemisah). Pengecualian v3.1: hero, KPI/bento, dan kartu tren memakai `DesignTokens.softShadow` (Netra Indigo 6%, blur 24, offset 8) agar hierarki "ringkasan vs daftar" terbaca. Jangan menambahkan shadow ke kartu lain.
- Ikon: set **rounded** (`Icons.*_rounded`), ukuran 24; ikon status 20.
- Tap target ≥ 48 dp. Dukungan _text scale_ hingga 1,3× tanpa overflow.

### Header seksi & kartu

- **Satu header seksi.** `SectionHeader` (bukan header privat) dengan varian `page`/`inset`, aksi kanan opsional, dan `dense`; judul `titleMedium` 16/SemiBold. Jarak ke konten 8, antar-seksi 24 (12 untuk `dense`). Varian `inset` tidak menambah padding horizontal karena body sudah memakai padding halaman 20.
- **Kartu seksi.** `SectionCard` tonal `surfaceContainerLow`, radius 20, hairline `outlineVariant`; divider inset 16 dan padding baris 12–16. Satu kartu = satu topik; jangan menumpuk `ListTile` telanjang tanpa pengelompokan.
- **Aksi berbentuk baris.** `ActionTile` untuk aksi di dalam kartu: leading 40 dp tonal, judul 14/SemiBold, keterangan 12/Regular, chevron 20; seluruh baris target sentuh. Chip mengambang hanya untuk filter/status, bukan daftar aksi.

### App bar

- **Empat tab akar** memakai `LargeTitleScaffold` dengan header gradient **rapat** 18/SemiBold dan aksi sebaris di kanan (pil `SIMULASI`, refresh, menu, avatar). Header menempel di atas saat konten digulir; tingginya mengikuti isi (safe area + baris judul + caption), bukan angka mati, sehingga teks 1,3× tidak terpotong.
- **Header ramping (Batch 3):** padding atas header gradient 4 dp, jarak judul→caption 4 dp, dan padding bawah 12 dp; caption `bodySmall` satu–dua baris. Tagline Beranda dipersingkat menjadi **"Pantau, validasi, dan kelola perangkat"** agar terbaca satu baris di 360 dp dan header tidak terasa tinggi.
- **Avatar Pengaturan** adalah satu-satunya pintu Pengaturan di tab akar: lingkaran 34 dp berisi **glyph gear penuh** (`settings_rounded`, bukan inisial nama/email), target sentuh 48 dp, tooltip "Buka pengaturan". Dua varian warna: `primaryContainer` di app bar terang layar anak dan putih transparan + gear putih di header gradient. Tidak ada tombol gear terpisah.
- **Layar anak** memakai `BackAppBar` dengan permukaan putih (`surfaceContainerLowest`), hairline bawah `outlineVariant`, dan `elevation`/`scrolledUnderElevation` 0 agar batas visual terhadap scaffold lavender selalu terlihat. Body layar anak dan tab akar dibatasi `ContentWidth` (640 dp, dipusatkan) sehingga di tablet konten tidak melebar sampai tepi layar.
- **Subjudul kontekstual** (tagline tab, progres validasi, atau jumlah riwayat) memakai 14/Regular dan berada **di dalam header tetap**, bukan area yang bergulir. Caption selalu ada di empat tab akar sehingga tinggi header seragam. Jangan memakai large-title 28 di tab akar: judul besar dan baris aksi terpisah mendorong konten ke bawah (koreksi review produk 20 Okt 2026). Nama class `LargeTitleScaffold` adalah historis.

### Gerak

Durasi 200–300 ms, `Curves.easeOutCubic` untuk state kecil dan kurva emphasized untuk entrance/transisi. Perpindahan tab: _fade-through_ 250 ms + skala 2% + geser arah horizontal 1,5% + dorongan naik 1%; hanya cabang asal dan tujuan tampil saat transisi, sementara navigator tab lain tetap tersimpan. Navigasi utama tetap langsung bila sistem meminta kurangi animasi. Skeleton berdenyut dan Lens Ring fokus juga menjadi statis; zoom dan petunjuk foto tetap berfungsi tanpa tween ketika gerak dikurangi. Thumbnail → detail: `Hero`. Haptic ringan saat Cocok/Tidak cocok; haptic sedang saat konfirmasi reset. Hormati "kurangi animasi" sistem.

v3.1 menambahkan gerak masuk yang tenang: `StaggeredIn` (fade + naik 18 dp, jeda bertahap per item, kurva emphasized) untuk hero, KPI, tren, baris aktivitas, kartu Pengaturan, dan Kontrol; `AnimatedNumber` untuk KPI; `StatusAura` berdenyut pelan di avatar perangkat saat online. Semua langsung tampil tanpa transformasi/tween saat "kurangi animasi" aktif — status tidak boleh hilang hanya karena animasi dimatikan.

### Mode data (kejujuran simulasi)

Data simulasi **tidak boleh** bisa tertukar dengan perangkat nyata. Sumber kebenaran bukan toggle di Pengaturan, melainkan hasil resolusi sekali di `main.dart` (`resolveDataSource`) yang dibagikan lewat `dataSourceSelectionProvider`:

| Kondisi                              | Sumber aktif | Alasan yang ditampilkan            |
| ------------------------------------ | ------------ | ---------------------------------- |
| Mode pengembang mati, Firebase siap  | Firebase     | —                                  |
| Mode pengembang mati, Firebase gagal | Simulasi     | "Firebase belum tersedia…"         |
| Mode pengembang aktif                | Simulasi     | "Mode pengembang dinyalakan…"      |

- **Pil `SIMULASI`** (bentuk stadium, tone `warn`, ikon `science_rounded`, huruf kecil tebal ber-tracking) tampil di deret aksi app bar **keempat tab**, sebelum avatar Pengaturan. Saat data live pil berukuran nol sehingga app bar dan golden test tidak bergeser. Satu label semantik utuh: "Mode simulasi: data demo, bukan perangkat nyata."
- **Layar masuk** menampilkan blok keterangan yang sama sebelum form: data demo, tidak ada koneksi cloud, akun apa pun hanya tersimpan di perangkat, plus alasan aktifnya.
- **Pengaturan → Lanjutan → Sumber data** membaca hasil resolusi nyata (bukan niat toggle) dan menyebut alasannya. Ini yang membuat build tanpa Firebase tidak lagi menulis "Firebase" saat data yang tampil sebenarnya simulasi.
- Penanda **tidak** mengubah query, skema, atau izin: ia hanya menyatakan kenyataan. Jangan menambahkan tombol tutup permanen pada penanda ini.

## 3. Arsitektur Informasi

**Bottom navigation: tepat 4 destinasi** (M3 `NavigationBar` standar, lebar penuh — **bukan** pil mengambang), label selalu tampil:

| Tab           | Isi                                                          |
| ------------- | ------------------------------------------------------------ |
| **Beranda**   | Hero perangkat, ringkasan bento, aktivitas terbaru           |
| **Validasi**  | Antrean validasi (tumpukan kartu)                            |
| **Riwayat**   | Daftar per hari · **Statistik** (segmen di dalam tab)        |
| **Perangkat** | Koneksi & sinkronisasi, QR Wi-Fi, kontrol, aktivitas & error |

**Pengaturan bukan tab:** dibuka lewat **avatar** di kanan app bar semua tab (`/settings`). Fitur baru (statistik, kontrol jarak jauh, ekspor, share) selalu bersarang di dalam tab ini — **tidak boleh menambah tab kelima.** Badge angka kecil (warna `warn`) hanya pada tab Validasi (batas "99+").

> Jika tim lebih suka tab "Pengaturan" seperti aplikasi lama, cukup tukar tab **Perangkat** ↔ **Pengaturan** di `app_router.dart`; isi layar tidak berubah.

**Alur masuk (di luar tab):** Splash → (belum pernah onboarding) **Onboarding 3 halaman** → Login → shell 4 tab. Pengguna yang sudah onboarding langsung ke Login; pengguna dengan sesi aktif langsung ke Beranda dan **tidak pernah** melihat onboarding/login. Status onboarding disimpan lokal (`onboarding_completed` di `shared_preferences`), sekali per instalasi. Login punya layar anak **`/lupa-sandi`** yang tetap dapat diakses tanpa sesi.

## 4. Tabel Kesetaraan Fungsi (lama → baru)

Setiap fungsi aplikasi lama **harus** ada. Centang saat selesai (lihat `progress.md`).

| Fungsi di aplikasi lama                                                                                                    | Lokasi baru                                                                 |
| -------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------- |
| Kartu status perangkat (nama, terhubung/terputus, baterai, menunggu, terakhir sinkron)                                     | Beranda → **Hero perangkat** + bento                                        |
| Alamat IP perangkat                                                                                                        | Perangkat → detail (hanya bila Mode pengembang aktif)                       |
| **Sinkronkan sekarang**                                                                                                    | Beranda → tombol utama Hero (`sync_now`)                                    |
| Kotak peringatan "perangkat belum tersambung…"                                                                             | Beranda → banner kontekstual di Hero saat offline, dengan 3 langkah ringkas |
| **Tampilkan QR hotspot**                                                                                                   | Beranda (saat offline) dan Perangkat → **Hubungkan** → layar `/perangkat/:deviceId/wifi` |
| **Tarik Rekaman Validasi**                                                                                                 | Digantikan sinkron otomatis + Sinkronkan sekarang (D9 di PRD)               |
| Ringkasan: menunggu divalidasi, % kecocokan                                                                                | Beranda → bento (Menunggu, Kecocokan Lens Ring)                             |
| Validasi: filter Gabungan/Uang/Menu-Teks, "1 dari N", gambar, TERBACA SEBAGAI, confidence, jarak, waktu, Cocok/Tidak cocok | Tab **Validasi**                                                            |
| Riwayat: filter, daftar, status Cocok/Belum, hapus                                                                         | Tab **Riwayat**                                                             |
| **Reset Status Validasi**                                                                                                  | Riwayat → menu ⋯ → konfirmasi                                               |
| Pengaturan → Tema                                                                                                          | Dihapus 2026-10-18 — aplikasi terang-saja (tanpa pemilih tema)              |
| Pengaturan → Koneksi dan sinkronisasi                                                                                      | Tab **Perangkat**                                                           |
| Pengaturan → Mode pengembang                                                                                               | Pengaturan → Lanjutan                                                       |
| Ikon QR + toggle tema di header                                                                                            | QR → Beranda/Perangkat; toggle tema dihapus (terang-saja)                   |

## 5. Layar

### 5.1 Beranda

1. **Header gradient v4** (`GradientHeader` sebagai panel tetap di atas konten): judul ringkas **"Beranda"** dengan caption tagline brand (`homeHeaderTagline`, **"Pantau, validasi, dan kelola perangkat"**) dan avatar Pengaturan. Dekorasi mengikuti mockup berupa bidang lengkung biru-violet yang tenang dan satu gelombang lavender/putih di tepi bawah; tanpa busur lensa, glow, atau branding berulang. Nama tab NavigationBar tetap "Beranda". **Aturan header bersama empat tab akar:** (a) caption selalu ada — tagline tab atau progres antrean — sehingga tinggi header sama dan konten tidak melompat saat berpindah tab; (b) judul, caption, dan aksi dibatasi `DesignTokens.maxContentWidth` (640) dan dipusatkan agar sejajar kolom body di tablet/landscape; (c) garis progres Validasi 3 dp memakai ruangnya sendiri di tepi bawah — gelombang dekoratif diberi inset sebesar itu sehingga keduanya tidak bertumpuk; (d) header dijaga ramping: padding atas 4 dp, jarak judul→caption 4 dp, padding bawah 12 dp. Semua aksi di header gradient memakai `HeaderActionBar`: ikon putih (kontras ≥4,5:1 terhadap violet header), target sentuh 48 dp, dan urutan tetap **penanda simulasi → aksi sekunder → avatar Pengaturan**; aturan ini berlaku untuk Beranda, Validasi, Riwayat, dan Perangkat. `SimulationBadge` menyusut menjadi ikon saja pada skala teks besar (>≈1,4x) atau lebar <360 dp agar judul tab tetap utuh; label semantiknya tidak berubah. Avatar pada header gradient memakai `SettingsAvatarButton(onGradient: true)` (lingkaran putih 16%, glyph gear putih) agar satu bahasa dengan ikon aksi lain.
2. **Kartu status ringkas** (v4): mark + titik status + aura, label konektivitas, nama perangkat, waktu relatif `lastSeen` ("Terakhir aktif …"), pil baterai, dan ikon Wi-Fi; tap kartu → detail perangkat. Istilah "Terakhir aktif" dipakai, bukan "Sinkron terakhir" — `lastSeen` adalah heartbeat, bukan bukti sinkronisasi cloud. Ring baterai besar tidak dipakai. **Banner status di bagian bawah Beranda dihapus** karena menduplikasi status + navigasi kartu ini; satu-satunya informasi uniknya (waktu terakhir aktif) dipindah ke kartu status.
3. **Aksi cepat:** dua pill sejajar **Sinkronkan sekarang** (filled) dan **QR Wi-Fi** (tonal) dengan teks 12/SemiBold. Saat offline, QR menjadi primer dan muncul panel 3 langkah: ① nyalakan hotspot/Wi-Fi ② tampilkan QR ③ arahkan ke kamera SIGAP-NETRA.
4. **Hero salam v4:** kartu gradient indigo-ke-lavender radius 28 dengan ilustrasi kacamata rancangan SIGAP-NETRA (`assets/images/design_kacamata_beranda_trim.png`, hasil pangkas transparan dari aset desain resmi); `ExcludeSemantics`, bukan indikator kamera aktif. Aksen biru pada bagian tali adalah perlakuan grafis ilustratif, bukan spesifikasi warna perangkat. Judul "Selamat datang" dan subjudul pemantauan. Tidak ada angka/status rekaan. **Ilustrasi menempati kolomnya sendiri tanpa `Transform.scale`**: skala 1,2 dulu memperlebar gambar melewati kolom sehingga menimpa subjudul di tablet; `BoxFit.contain` di dalam `Expanded` menjaga gambar selebar kolom tanpa pemotongan dan tanpa tumpang tindih (dikunci test geometri rect teks vs rect gambar). **Latar putih di dalam lingkar tali dihapus dari aset** (piksel putih opak dibuat transparan), sehingga gradient kartu benar-benar terlihat menembus rongga tali — ilustrasi menyatu dengan warna kartu di ponsel maupun tablet, bukan kotak putih tempel.
5. **Baris 3 KPI** (`_KpiCard`, `IntrinsicHeight` + `CrossAxisAlignment.stretch`): **Total** (dari sampel 100 pembacaan terbaru, caption "dari sampel terbaru" — bukan total server), **Kecocokan** (persen validasi manusia + footer "dari N validasi"), **Menunggu**. Badge ikon 40 dp bernada, angka 26/Bold tabular, `AnimatedNumber`, masuk bertahap via `StaggeredIn`.
6. **Aktivitas terbaru:** satu `SectionCard` berisi 5 baris realtime (thumbnail kategori bernada uang/teks, nilai, waktu relatif, chip status berikon, chevron) dengan divider inset 16. "Lihat semua" → Riwayat. Tap baris → detail pembacaan.
7. **Detail pendukung (di bawah aktivitas):** dua `BentoTile.small` (**Terakhir aktif** `HH.mm · d MMM`, **Hari ini** + breakdown) dan kartu **Aktivitas 7 hari** dengan `TrendSparkline` 7 batang ramping + garis dasar. Sumbernya maksimal 100 pembacaan terbaru yang sudah dimuat; caption menyebut ukuran sampel ("Dari N pembacaan terbaru") — bukan agregasi server.

### 5.2 Validasi

Validasi memakai header gradient ringkas yang sama tingginya dengan Beranda.
Progres antrean menjadi bagian dari chrome header, bukan dekorasi kartu.
Filter Gabungan/Uang/Menu-Teks berupa tiga segmen selebar sama dengan ikon +
label sebaris dan thumb aktif indigo. Kartu pembacaan menampilkan satu lembar
aktif (maksimal 20 pending terbaru); tombol panah di atas foto menavigasi
antrean tanpa menyimpan hasil, sehingga gulir vertikal untuk membaca kartu
penuh tidak pernah direbut gesture horizontal. Tombol Cocok dan Tidak cocok
tetap satu-satunya aksi yang mengirim validasi.

- **App bar:** "Validasi" + caption yang **selalu ada** agar tinggi header stabil:
  progres "1 dari N" saat antrean berisi, dan "Pastikan hasil deteksi sesuai"
  saat memuat / tanpa perangkat / antrean kosong. Garis progres 3 dp full-bleed
  di tepi bawah header hanya tampil saat antrean berisi; gelombang header
  di-inset 3 dp agar garis tidak bertumpuk dengan dekorasi.
- **Filter:** segmented track 48 dp ber-radius stadium dengan `surfaceContainerHigh`,
  tiga segmen sama lebar, thumb `surface` berbayang yang meluncur (250 ms,
  `Curves.easeOutCubic`) ke segmen aktif. Ikon 16 dp + label sebaris; warna
  depan `primary` saat aktif, `onSurfaceVariant` saat tidak. FittedBox menjaga
  label utuh pada teks sistem 1,3x. **Seluruh permukaan segmen** (termasuk
  area atas/bawah ikon-label) menjadi target sentuh; implementasi bersama
  `SegmentedTrack`.
- **Satu lembar kartu aktif:** foto 4:3 menyatu dengan panel "Hasil Pembacaan"
  dalam satu kontainer radius 20 + hairline, kategori + nama perangkat, nilai
  besar dengan kotak keyakinan, divider, metrik jarak/waktu baca, lalu catatan
  info di kaki kartu. Di atas foto ada tombol panah 48 dp (kiri/kanan) untuk
  pindah antrean; panah dinonaktifkan/disembunyikan di ujung antrean. Tap foto
  → detail via Hero `detection-{id}`, tombol zoom di sudut membuka **penampil
  foto layar penuh** `PhotoViewerScreen`: cubit/geser + ketuk dua kali
  beranimasi 2,5×, tombol reset saat diperbesar, tutup; tanpa paket tambahan.
  Tanpa foto, panel informatif memakai tinggi **ringkas 148 dp** (bukan 4:3
  foto) dan tetap tumbuh bila teks 1,3x butuh ruang — tidak memaksa konten
  meluap.
- **Satu kartu + navigasi panah:** hanya kartu aktif yang hidup di tree;
  perpindahan memakai fade + skala tipis (Reduce Motion: tanpa transformasi)
  dan memperbarui caption header "N dari M". Kartu pendek dipusatkan vertikal,
  kartu tinggi (teks 1,3x) bisa digulir penuh. Tidak ada `PageView` horizontal
  yang membungkus isi kartu, jadi drag ke bawah selalu menggulir.
- **Aksi:** dock bawah ber-surface dengan hairline atas, dua pil **48 dp**:
  **Cocok** (filled `ok.solid`, kiri) dan **Tidak cocok** (outlined `bad.solid`,
  kanan). Padding dock dirapatkan (8/12) supaya tidak mendominasi layar; catatan
  jujur pindah ke kaki kartu. **Navigasi antrean bukan pintasan penilaian** —
  hanya berpindah antrean; tombol tetap satu-satunya jalan mengirim validasi.
  Setelah memilih: snackbar **Urungkan** (5 dtk) dan kartu berikutnya masuk
  dengan fade + slide 250 ms.
- **Tanpa gambar** (unggah gambar dimatikan): area gambar menjadi panel
  informatif "Gambar tidak diunggah" + ajakan membuka pengaturan privasi;
  validasi tetap bisa.
- **Empty state (3 kasus, jujur):** ① belum ada perangkat → "Belum ada perangkat terhubung" + "Buka Perangkat"; ② antrean habis → "Semua pembacaan sudah diperiksa" + "Buka Riwayat"; ③ filter aktif kosong padahal kategori lain masih menunggu → "Tidak ada antrean di filter ini" + jumlah yang menunggu + "Tampilkan semua" (reset filter ke Gabungan).

### 5.3 Riwayat

- **App bar:** "Riwayat", subjudul jujur jumlah yang dimuat ("N pembacaan tersimpan"; "N+ pembacaan dimuat" bila masih ada halaman berikut), menu ⋯ (Reset status validasi…, Ekspor CSV, Bagikan ringkasan). **Ekspor CSV** membuka dialog persetujuan (teks OCR dapat memuat data pribadi) sebelum menulis berkas; isinya maksimal **500 pembacaan terbaru sesuai filter aktif** (kategori + status) sebagai CSV titik-koma + BOM UTF-8 (langsung rapi di Excel Indonesia); berkas dibuat di perangkat pengguna lalu dibuka lewat share sheet, dan bila filter memuat lebih banyak baris pengguna diberi tahu bahwa hasilnya terpotong.
- **Segmen:** **Daftar | Statistik** sebagai track stadium 48 dp dengan thumb `surface` berbayang yang meluncur 250 ms (`Curves.easeOutCubic`) ke segmen aktif — pola yang sama dengan filter Validasi §5.2, bukan `SegmentedButton` kotak bergaris. Ikon 16 dp + label sebaris; `FittedBox` menjaga label utuh pada teks sistem 1,3x. Seluruh permukaan segmen, bukan hanya area label, dapat diketuk melalui `SegmentedTrack`.
- **Header panel Statistik:** "Pembacaan per hari", "Jenis pembacaan", dan "Status validasi" memakai `SectionHeader` halaman (16/SemiBold) yang sama dengan tab lain — bukan header privat.
- **Daftar:** filter chip kategori (Semua · Uang · Menu/Teks) + chip Saring yang membuka sheet filter status (Semua · Belum · Cocok · Tidak cocok; tutup sheet tanpa memilih mempertahankan filter aktif — tidak me-reset diam-diam). Keempat chip memakai label teks saja (tanpa ikon avatar), padding 5/4 dan jarak 6 dp sehingga selalu satu baris pada 360 dp — "Saring" tidak jatuh sendirian ke baris kedua; tinggi tap target 48 dp tetap. **Dikelompokkan per hari** ("Hari ini", "Kemarin", tanggal) dengan nomor urut global. Header hari memuat ringkasan jujur di kanan dalam dua baris: `{N} pembacaan` lalu `{uang} uang · {teks} teks` untuk grup yang sudah lengkap, dan `{N}+ pembacaan` **tanpa** rincian jenis untuk grup terakhir yang masih terpotong halaman berikut — jangan mengklaim angka yang belum diambil. **Satu kartu per pembacaan** mengikuti panel "Detail Riwayat" mockup: kontainer radius 20, `surfaceContainerLowest` + hairline `outlineVariant`, padding 12, diapit 4 dp agar terbaca sebagai tumpukan kartu. Isi kartu: thumbnail 56/radius 14 (`ThumbnailTile`: foto bila ada, **ikon kategori uang/teks** bila tanpa gambar — bukan ikon "gambar rusak" yang menyesatkan, skeleton saat memuat; tanpa unduh di query daftar — lazy per kartu via `media/{id}`); label satu baris `{jenis}: {nilai}` (mis. "Uang: Rp 100.000") SemiBold; status validasi sebagai **teks berwarna** `ok/bad/warn.content` dan keyakinan + jarak sebagai teks tenang (`95% · 30 cm`, jarak dihilangkan bila tidak dikirim); baris `No. N · HH.mm`; lalu glyph status bulat 32 (`container` + `content`, ikon check/close/schedule — bukan warna saja) dan chevron 18. Status & metrik berada dalam `Wrap` supaya di layar 360 dp turun ke run berikutnya, bukan terpotong. Halaman berikutnya lewat tombol **Muat lagi** (`FilledButton.tonalIcon`); bila semua halaman sudah dimuat, muncul teks "Inilah seluruh riwayat.". **Geser untuk menghapus**: latar `bad.container`, konfirmasi SEBELUM hapus via `ConfirmSheet` (tanpa Undo — Firestore tak bisa undelete dan app dilarang membuat ulang deteksi, skema §1). Ketuk → detail (foto besar Hero bila ada thumbnail — ketuk foto atau tombol zoom di sudutnya untuk membuka penampil layar penuh `PhotoViewerScreen` — panel informatif bila tanpa thumbnail, label, kartu OCR + Salin, MetricChip, "Divalidasi oleh UID · waktu", tombol Cocok `ok.solid` / Tidak cocok `outlined bad.solid` sama seperti Validasi §5.2, Bagikan + Hapus di app bar).
- **Empty state (3 kasus, jujur — pola Validasi §5.2):** ① belum ada perangkat → "Belum ada perangkat terhubung" + "Buka Perangkat"; ② riwayat benar-benar kosong → "Belum ada pembacaan"; ③ filter aktif kosong → "Tidak ada hasil untuk filter ini" + "Tampilkan semua" (reset kategori + status sekaligus).
- **Statistik (P1):** pemilih rentang **7 hari terakhir | 4 minggu terakhir** (ChoiceChip). Semua angka dari `count()` agregat — grafik **tidak pernah** mengunduh dokumen (skema §7.3 poin 3): 7 hari = 17 hitungan, 4 minggu = 11 hitungan, dijalankan paralel.
- Saat rentang berubah, batang tumbuh dalam durasi motion standar; ring dan KPI
  berhitung ke hasil agregat baru. Pembaruan realtime pada jendela aktif tidak
  mengulang entrance grafik. Semua animasi non-esensial langsung disederhanakan
  ketika Reduce Motion sistem aktif.
  - **Polesan visual 2026-12-01:** pemilih rentang memakai `SegmentedTrack` penuh dengan ikon kalender. Hero akurasi memiliki eyebrow “Ringkasan periode”, gradien permukaan lembut, dan tiga KPI berikon; angka tetap hanya total, rata-rata/hari, dan menunggu (tanpa tren/perbandingan yang tidak didukung data). Header grafik menampilkan badge “Rincian”; bagan diperbesar dengan batang yang lebih tegas. Pertahankan desain responsif dan semua state di bawah.
  - **Hero akurasi:** `LensRing` 92 dengan warna `ok.solid`, persen besar di tengah, judul "Akurasi bacaan", keterangan "dari {N} validasi" (hanya validasi manusia); bila belum ada validasi di rentang itu → ring tanpa nilai + "Belum ada validasi pada rentang ini". Akurasi = `cocok / (cocok + tidak cocok)`; **menunggu tidak pernah dihitung benar** (integritas validasi).
  - **Strip KPI 3 sel:** Total pembacaan · Per hari (≈ rata-rata, dibulatkan) · Menunggu validasi (aksen `warn`).
  - **Grafik batang bertumpuk** per hari/minggu: uang = `primary`, teks = `tertiary`, label nilai di atas tiap batang, garis bantu + label sumbu, legenda kecil, dan **satu** label semantik untuk pembaca layar (batangnya di-exclude supaya tidak dibacakan berulang). Batang mingguan = blok 7 hari yang berakhir hari ini (4 × 7 = 28 hari, tidak ada blok terpotong).
  - **Kartu "Jenis pembacaan" & "Status validasi":** bar proporsi 12 dp + legenda berangka (`{jumlah} · {persen}%`), persen dari total jendela yang sama.
  - **State:** skeleton saat memuat; empty "Belum ada pembacaan pada rentang ini" + aksi "Lihat 4 minggu terakhir" (hanya bila rentang masih bisa diperpanjang); gagal → `ErrorView` + Coba lagi (bukan deretan nol yang menyesatkan).
  - **Catatan dependensi:** grafik digambar sendiri (`CustomPaint` + `ColoredBox`) **tanpa `fl_chart`**. `fl_chart 1.1.0` ternyata tidak dapat dikompilasi dengan SDK Flutter 3.32.8 — memakai `Matrix4.translateByDouble` yang baru ada di `vector_math ≥ 2.2`, sedangkan paket `flutter` menyematkan `vector_math 2.1.4` (constraint `fl_chart` sendiri hanya `^2.1.4` — bug hulu). Diputuskan **2026-10-17**: `fl_chart` dihapus dari `pubspec.yaml` (tidak diimpor siapa pun); jangan dipasang lagi sebelum ada versi yang kompatibel dengan SDK yang dipakai.
- **Reset Status Validasi:** dialog konfirmasi menjelaskan jumlah rekaman terdampak; eksekusi batch; haptic sedang.

### 5.4 Perangkat

- **Kepala:** kartu hero berpermukaan terang (`surfaceContainerLowest`), hairline dan soft shadow: titik + label status serta ikon Wi-Fi, nama perangkat, terakhir aktif, model/firmware bila tersedia, dan `BatteryRing` 56 dp bersama Beranda. Istilah **"Terakhir aktif"** sama dengan Beranda (`deviceLastSeenLabel`) — `lastSeen` adalah heartbeat, bukan "terakhir terlihat" atau bukti sinkronisasi cloud. Tap kartu membuka detail.
- **Detail perangkat:** hero identitas + tiga kartu seksi ber-`SectionHeader.inset`: **Informasi perangkat** (model, firmware, Wi-Fi, baterai, jumlah boot), **Privasi dan data** (status thumbnail dan catatan read-only), dan **Aksi**. Tindakan **Pasang Wi-Fi**, **Kontrol jarak jauh**, dan **Log koneksi** memakai `ActionTile` (bukan `ActionChip` mengambang).
- **Aksi cepat:** kartu grid 2×2 berisi **Sinkronkan**, **QR Wi-Fi**, **Ucapkan teks**, **Mulai ulang**. Setiap tile punya ikon tonal 40 dp, judul, keterangan singkat, dan target sentuh penuh. Label sinkron disingkat jadi **Sinkronkan** (bukan "Sinkronkan sekarang") dan tiap baris memakai `IntrinsicHeight` + `Expanded` sehingga kartu QR Wi-Fi dan Sinkronkan selalu sama tinggi/lebar di semua skala teks. Label QR disingkat jadi **QR Wi-Fi** (sama seperti aksi Beranda) agar tidak terpotong menjadi `Wi- / Fi` pada tile 390 dp; keterangan tetap menjelaskan tujuannya. Badge ikon memakai tone primer/sekunder/netral yang sejuk; QR **tidak** memakai `tertiaryContainer` (pink) supaya selaras dengan tiga tile lain dan tidak terkesan seperti status error. Perintah memakai `command_actions.dart`, QR membuka `/perangkat/:deviceId/wifi`; Ucapkan memakai sheet batas 200 karakter dan Mulai ulang tetap meminta konfirmasi.
- **Volume:** kartu terpisah dengan slider 0–100, angka tabular, dan satu perintah `set_volume` per penyesuaian selesai (bukan per geseran). Perintah boleh dikirim saat alat offline — diantre dan dieksekusi saat alat kembali; catatan offline tampil sekali di bawah Aksi cepat. Status menunggu selalu berbunyi **"Menunggu alat · {waktu}"**, tidak pernah "kedaluwarsa".
- **Timeline dua kartu terpisah (2026-10-20):** masing-masing kartu `surfaceContainerLowest` + hairline (selaras aktivitas Beranda), padding baris 12/16, leading ikon 40 dp bernada status, divider inset 16, tinggi baris ±56–64 dp.
  - **Kejadian terakhir:** maksimal **4 event terbaru**; pesan SemiBold + meta `waktu · kategori` (Jaringan/Perintah/Sistem/Pembacaan/Kejadian) + chip severity. **Kode mentah** (`wlan_disconnected`, `command_failed`) hanya tampil di Log koneksi, bukan di kartu. "Lihat semua" → Log koneksi.
  - **Perintah terakhir:** maksimal **3 perintah terbaru**; judul + baris waktu + chip status. "Lihat semua" → layar Kontrol jarak jauh. Kosong → "Belum ada perintah yang dikirim dari aplikasi".
  - Saringan severity **tidak** ditampilkan di tab ini: saringan di kartu hanya akan menyaring 50 event yang sudah dimuat. Saringan menyeluruh (query server + paginasi) ada di **Log koneksi**.
  - Loading/error/empty ditangani di dalam masing-masing kartu, bukan sebagai daftar mengambang. Dua seksi tidak boleh digabung dalam satu daftar tanpa label.
- **Sub-layar Kontrol jarak jauh:** konteks perangkat di atas (nama, chip konektivitas, terakhir aktif, catatan "Alat terhubung…" atau "Alat tidak terhubung. Perintah diantre…"), lalu **Aksi cepat** dengan satu CTA gradien **Sinkronkan sekarang** sebagai aksi utama dan `SectionCard` berisi empat `ActionTile` (Ucapkan · Volume · Restart · Pasang ulang Wi-Fi) dengan ikon 40, keterangan singkat, chevron, dan nada bahaya untuk Restart. Riwayat perintah = ringkasan status (Menunggu/Selesai/Gagal dari yang dimuat) + satu `SectionCard` berisi `CommandTile.embedded`; catatan "N perintah menunggu alat" muncul bila ada yang pending. Tanpa perangkat: notice **"Belum ada perangkat dipilih"** + tombol **Buka Perangkat**, CTA utama dan semua `ActionTile` nonaktif. Loading/empty/error ditangani di dalam kartu riwayat dan empty state punya aksi kirim perintah pertama. Pull-to-refresh memuat ulang stream. Tile perintah yang sama dipakai tab Kontrol di Log koneksi supaya bahasa status tidak pernah divergen.
- **Sub-layar Log koneksi:** app bar **"Koneksi & kontrol"** dengan `SegmentedTrack` dua segmen berikon **Koneksi** dan **Kontrol jarak jauh** (bukan tab garis bawah). Tab **Koneksi** punya dua mode jujur — **Semua** = streaming realtime 50 kejadian terbaru + catatan "Menampilkan N kejadian terbaru. Pilih saringan untuk menjelajah lebih jauh."; **saringan severity** = query server berhalaman (`getEventsPage`, indeks `severity + createdAt`, 25 per halaman) dengan strip **"Menjelajah riwayat · {severity}"** + tombol **Kembali ke realtime**, tombol **Muat lagi**, spinner saat memuat, retry inline tanpa menghapus daftar yang sudah tampil, dan "Semua kejadian pada saringan ini sudah dimuat." saat habis. Saringan severity disusun satu baris yang bisa digeser, bukan dua baris chip. Tile event: ikon severity di lingkaran tonal, pesan SemiBold, chip severity + waktu relatif + kode mentah monospace. Daftar dikelompokkan per hari (Hari ini/Kemarin/tanggal), memakai skeleton saat memuat, dan bisa ditarik untuk refresh. Tanpa perangkat terpilih saringan disembunyikan (schema tidak mengizinkan query lintas perangkat) dan empty state menawarkan **Buka Perangkat**. Kode mentah event tampil di sini untuk diagnosis. Tab **Kontrol jarak jauh** bersifat baca-saja: riwayat perintah berkelompok hari dengan tautan **Buka kontrol** ke layar Kontrol. Route Kontrol adalah anak top-level Log (bukan cabang shell Perangkat), sehingga tombol kembali mengembalikan ke Log dan shell tidak pernah tertumpuk dua kali.
- **[PERLU KONFIRMASI] Kontrol yang menunggu kontrak firmware — jangan bangun UI palsu:** slider ambang keyakinan, saklar deteksi aktif/nonaktif, dan saklar unggah thumbnail jarak jauh belum punya jenis perintah di `docs/firestore_schema.md` §4.5; ditahan sampai tim perangkat mengonfirmasi.
- Mode pengembang aktif → tampil IP, ID perangkat, versi.

### 5.5 QR Wi-Fi (`/perangkat/:deviceId/wifi`, layar penuh tanpa bottom nav)

Alur fokus tiga langkah di luar shell tab (bottom navigation disembunyikan, sama seperti layar masuk). Struktur visual (Batch 5):
- **App bar anak** `BackAppBar` + **kartu konteks perangkat**: ikon, label "Perangkat tujuan", nama perangkat, dan chip status konektivitas nyata dari `deviceProvider` (kartu tidak tampil sebelum data tersedia).
- **Kartu progres** berisi penanda 1-2-3 dengan garis progres (bukan `Stepper` Material). Langkah aktif terisi indigo, langkah selesai memakai centang dan dapat diketuk untuk kembali, langkah depan netral. Hanya isi langkah aktif yang dibangun.
- **Form dalam `SectionCard`** dengan judul seksi berikon; **bilah aksi lengket** di bawah (safe area) memakai `GradientPillButton` sebagai CTA, sehingga tombol utama selalu terlihat tanpa menggulir.

1. **Jaringan:** `SegmentedTrack` _Hotspot ponsel_ / _Wi-Fi rumah_ (bukan `SegmentedButton`); pilihan mode mengubah panduan isian. Isian SSID dan kata sandi berikon dengan helper "Minimal 8 karakter." dan toggle tampil/sembunyi. Tile **"Ingat nama jaringan"** memakai switch: SSID disimpan per mode di `shared_preferences` dan diprefill saat layar dibuka lagi; **kata sandi tidak pernah disimpan**.
2. **Tampilkan QR:** QR hitam di atas kartu putih (selalu putih agar terbaca kamera alat) dengan pil SSID, catatan privasi berikon perisai, dan penjelasan ramah pengguna. Tidak ada klaim fitur yang tidak ada.
3. **Menunggu alat:** Lens Ring dengan **progres hitung mundur** 2 menit + daftar periksa nyata. Tiga keadaan jujur: **menunggu**; **Terhubung ✓** (ring penuh `ok.solid` + centang, hanya saat `lastSeen` perangkat maju melewati patokan saat langkah dibuka — bukti detak baru, bukan klaim kosong); **Belum tersambung** (hitung mundur habis tanpa detak: ring "Wi-Fi off", penjelasan, aksi Kembali + Coba lagi yang mengambil patokan ulang). App tidak pernah mengklaim "terhubung" tanpa detak baru.
   ⚠️ Format payload QR **harus identik** dengan yang dibuat aplikasi lama/dipahami firmware (lihat `docs/device_protocol.md` §5). Format ZXing di app saat ini **belum diverifikasi** terhadap firmware; layar menyatakan hal ini jujur.

### 5.6 Pengaturan (`/settings`, via avatar)

- **Struktur v4 (Batch 3):** hero akun bergradient violet (`headerViolet → headerVioletLight`, radius hero 28, soft shadow, cincin lensa dekoratif) berisi avatar inisial 56 dp, eyebrow **AKUN**, identitas (nama tampilan → email tersamar → UID tamu), email tersamar sekunder, dan tombol **Keluar** outlined stadium di baris terpisah. Di bawahnya empat seksi ber-`SectionHeader.inset` dengan ikon penanda: **Privasi dan data** (shield), **Notifikasi** (bel), **Lanjutan** (tune), **Tentang** (info). Setiap seksi memakai `SectionCard` tonal + hairline, divider inset 16, leading 40, dan padding baris 16/8. Teks penjelas panjang menyatu sebagai `subtitle` saklar atau catatan ikon di bawahnya. Tidak ada label seksi biru/privat.
- **Kartu Tentang:** `LogoMark` 48 + **SIGAP-NETRA**, tagline "Aplikasi pendamping kacamata cerdas", dan baris versi (`kAppVersionDisplay`). Satu-satunya sumber versi tampil.
- **Lebar konten:** body dibungkus `ContentWidth` (640 dp, dipusatkan) sehingga di tablet Pengaturan tetap satu kolom terbaca.
- **Tampilan:** tidak ada pemilih tema — aplikasi terang-saja (keputusan produk 2026-10-18).
- **Privasi & data:** status unggah gambar (ubah/cabut) + penjelasan thumbnail maksimal 200 KB dan tanpa video/audio; catatan retensi jujur (data dapat dihapus kapan saja dari Riwayat; penghapusan otomatis 30 hari **belum aktif** — lihat `docs/firestore_schema.md` §7.4); hapus semua data perangkat (P1).
- **Notifikasi:** saklar **Notifikasi pembacaan** default mati. Menyalakannya meminta izin OS (Android 13+); bila ditolak, saklar tetap mati dan snackbar mengarahkan ke pengaturan sistem. Notifikasi hanya memuat nominal uang atau pemberitahuan teks generik — **isi OCR tidak pernah ditampilkan**, tanpa thumbnail. Catatan jujur di bawah saklar: berjalan selama aplikasi masih aktif, tanpa server push/Blaze.
- **Lanjutan:** **Mode pengembang** + catatan berlaku setelah mulai ulang; sumber data (Firebase / Simulasi). Baris **Sumber data** selalu melaporkan sumber yang benar-benar aktif beserta alasannya (lihat §2 "Mode data"); toggle hanya menyatakan niat dan baru berlaku setelah mulai ulang. ⚠️ "Uji kamera" pada aplikasi lama belum jelas maksudnya — tanyakan sebelum dibangun.
- **Akun & Tentang:** akun (email, keluar) ada di hero; **Tentang** hanya versi aplikasi.
- **Batas bawah aman:** isi Pengaturan dibungkus `SafeArea` bawah + padding gulir 24 dp. Pada Android edge-to-edge, baris **Tentang / versi** tidak boleh tertutup navigation bar dan harus masih punya ruang gulir setelah kartu terakhir.

### 5.7 Splash, Login, Daftar & Lupa Kata Sandi

Splash: logo lensa dengan animasi cincin "memfokus".

**Login v4.4 (aurora):** komposisi mengikuti mockup owner — latar lavender bergelombang (`SoftAuroraBackdrop`), lockup `LogoMark` + **SIGAP-NETRA**, foto device yang dilebur ke latar (`AuthDeviceHero` memakai dua `ShaderMask` `dstIn` — fade alpha horizontal + vertikal — plus `ClipRRect` radius hero, sehingga tepi foto memudar ke latar aurora yang sebenarnya, bukan ditutup lapisan warna solid), kartu tiga janji produk ("Bacaan uang & teks", "Validasi oleh pendamping", "Tanpa video, audio, GPS"), field pil putih (`AuthTextField`), baris **Ingat saya** + **Lupa kata sandi?**, CTA gradien indigo 52 dp (`GradientPillButton`), divider "atau", tombol **Masuk dengan Google** outlined putih, **Lanjutkan sebagai tamu**, dan footer "Belum punya akun? Daftar" + catatan privasi. Error tampil sebagai `AuthMessageCard` (ikon dalam lingkaran), bukan kotak polos. Blok **Mode simulasi aktif** tetap muncul sebelum form saat build memakai simulasi.

**"Ingat saya" bermakna prefill email** — bukan pengatur sesi. Firebase di Android selalu mempertahankan sesi (`setPersistence` hanya untuk web); checkbox ini menyimpan email setelah login berhasil dan mengisinya otomatis pada login berikutnya. Email salah tidak pernah diingat.

**Daftar akun (`/daftar`) — halaman penuh, bukan bottom sheet:** tautan **Daftar** di login mem-push layar ini, sehingga form empat field tidak terjepit keyboard dan hierarki navigasi tetap jelas. Komposisi: latar aurora yang sama, baris atas berisi tombol kembali bulat + lockup `LogoMark`/SIGAP-NETRA, chip eyebrow **AKUN PENDAMPING**, judul **"Buat akun pendamping"**, subjudul singkat, strip tiga manfaat berikon (Pantau perangkat · Validasi bacaan · Riwayat aman), lalu kartu form radius hero 28 berisi label seksi **DETAIL AKUN**, field Nama (opsional), Email, Kata sandi (dengan helper "Minimal 6 karakter."), Konfirmasi kata sandi, pesan error `AuthMessageCard`, dan CTA gradien **Buat akun**. Di bawahnya kartu jaminan privasi berikon perisai, lalu footer **"Sudah punya akun? Masuk"**. Validasi berlapis sama seperti alur lama (format field + use case `SignUpWithEmail`); error Firebase tampil di kartu, bukan menutup halaman. Halaman dapat diakses tanpa sesi dan langsung dialihkan ke Beranda oleh router setelah akun dibuat. Di 360 dp @1,3× form tetap dapat digulir sampai CTA dan tautan Masuk.

**Lupa kata sandi (`/lupa-sandi`):** layar anak top-level yang dapat diakses tanpa sesi, menerima `extra` email dari login agar terisi otomatis. Isi: tombol kembali bulat, ilustrasi amplop + badge kunci (komposisi Flutter, bukan aset; bingkai ilustrasi tetap 132 dp dan dipusatkan sehingga badge amber selalu menempel di sudut kartu, bukan mengambang di tepi layar), judul, subjudul, field email, CTA **Kirim tautan reset**, kartu info, dan tautan **Kembali ke login**. Fungsional penuh lewat `FirebaseAuth.sendPasswordResetEmail` (Spark-safe, tanpa Cloud Functions). Setelah berhasil, form diganti panel sukses berisi email tujuan + **Kirim ulang tautan**. Error dipetakan jujur: `invalid-email`, `user-not-found` ("Email ini belum terdaftar"), `too-many-requests`, dan jaringan.

**Layar masuk responsif:** hero ringkas dipakai saat tinggi < 900 dp atau text scale > 1,15× (foto lebih pendek, jarak dan padding kartu poin dipadatkan). Hero, form, CTA, tautan daftar, dan catatan privasi berada dalam satu `SingleChildScrollView` dengan padding bawah 32 dp di dalam `SafeArea`; footer memakai `Wrap` agar "Belum punya akun? / Daftar" tetap utuh di 360 dp @1,3×. Tautan daftar tidak boleh menempel atau tertutup navigation bar.

**Cangkang native:** splash OS berlatar `#F6F6FB` + cakram logo (senada splash dalam-app, transisi tanpa kedip); ikon launcher adaptive (Android) & penuh (iOS/legacy) dari mark; label perangkat **SIGAP-NETRA**; status bar ikon gelap + latar transparan dipasang di akar `lib/app.dart`. Aset di `assets/branding/` (dihasilkan `tool/generate_branding_icons.ps1`), konfigurasi tool di `pubspec.yaml`.

### 5.8 Onboarding (`/onboarding`, 3 halaman)

Tampil **sekali per instalasi**, hanya untuk pengguna yang belum onboarding dan belum masuk. Komposisi: lockup merek kecil di kiri atas, **Lewati** di kanan atas (halaman 1–2), ilustrasi full-width radius 28, judul 24/700, subjudul 14, indikator titik (titik aktif memanjang), nomor `1/3`, dan tombol panah bulat 56 dp. Halaman terakhir memakai CTA penuh **Mulai sekarang**, dan "Lewati" disembunyikan (opacity 0 + `IgnorePointer`) agar dua ajakan tidak bersaing.

- Halaman 1 — **Kontrol Perangkat, Kapan Saja, di Mana Saja** (`onboarding_control.jpg`).
- Halaman 2 — **Pantau Status secara Real-Time** (`onboarding_status.jpg`).
- Halaman 3 — **Validasi & Kelola Lebih Lengkap** (`onboarding_validation.jpg`).

Halaman dapat digeser; tombol Android kembali di halaman 2/3 mundur satu halaman (`PopScope`), bukan keluar aplikasi. "Lewati" dan "Mulai sekarang" sama-sama menulis `onboarding_completed=true`; router (bukan layar) yang mengalihkan ke Login. Titik indikator dibacakan screen reader sebagai "Halaman N dari 3"; ilustrasi `ExcludeSemantics`; animasi menghormati `MotionPolicy`. Ilustrasi dioptimalkan ke 1280 px JPEG (total < 1 MB, bukan ±6,6 MB aset mentah); aset mockup di `assets/ui_refactor/` tidak pernah dibundel.

## 6. Inventaris Widget Bersama (`lib/core/widgets/`)

`BackAppBar` · `LargeTitleScaffold` · `HeaderActionBar` · `GradientHeader` · `LensRing` · `BatteryRing` · `StatusDot` · `StatusChip` · `MetricChip` · `BentoTile` · `BentoNumber` · `SectionHeader` · `SectionCard` (termasuk `elevated` untuk kartu ringkasan) · `ActionTile` · `FilterChipRow` · `ThumbnailTile` · `PhotoViewerScreen` + `PhotoZoomButton` · `ConfirmSheet` · `ConsentSheet` · `EmptyView` · `LoadingView` · `ErrorView` · `Skeleton`/`SkeletonList` · `DayGroupHeader` · `OfflineBanner` · `LogoMark` · `FadeThroughBranchContainer` · `ApertureBackdrop` · `StatusAura` · `AnimatedNumber` · `StaggeredIn` · `TrendSparkline` · `SoftAuroraBackdrop` · `GradientPillButton`.

Widget khusus Beranda (`DeviceHeroCard`, `WelcomeHeroCard`, `HomeKpiRow`, `RecentActivitySection`) kini tinggal di `features/home/presentation/widgets/` dan diekspor ulang dari `home_screen.dart` agar API publik tidak berubah. Grup harian, tumpukan kartu geser, dan snackbar Urungkan bukan widget bersama; implementasinya privat di layar Riwayat, Validasi, dan detail Riwayat. Alur masuk punya widget privat fitur: `LoginHero`, `AuthDeviceHero`, `AuthTextField`, `AuthMessageCard` (`features/auth/presentation/widgets/`), dan `OnboardingScreen` (`features/onboarding/presentation/screens/`).

Semua widget menerima data lewat parameter; tidak ada akses Firebase di dalamnya.

`ConfirmSheet` dan `ConsentSheet` memakai kerangka bersama: isi (ikon, judul, pesan) scrollable, tinggi sheet maksimal 85% layar, baris aksi tetap di bawah dalam `SafeArea`, dan fokus awal pada Batal. Teks panjang pada 360×640 @1,3× tidak boleh mendorong tombol keluar dari layar.

## 7. State & Kasus Tepi (wajib di tiap layar)

Loading (skeleton) · kosong · error + coba lagi · data dari cache ("data mungkin lama") · alat offline · baterai tidak tersedia · pembacaan tanpa jarak · teks OCR panjang · tanpa gambar · `permission-denied` · koneksi pulih (pembaruan halus, tanpa kedip) · text scale besar.

**Data dari cache (Batch 6).** Status cache berasal dari metadata snapshot Firestore (`metadata.isFromCache`), bukan dari status online perangkat — keduanya bisa berbeda. Selama snapshot berasal dari cache, `OfflineBanner` tampil sebagai chrome tetap: di bawah header tab akar lewat slot `notice` (`LargeTitleScaffold`), dan di baris pertama daftar layar anak. Teksnya: "Mode luring" + "Menampilkan data dari cache perangkat." Halaman riwayat memakai flag `DetectionPage.isFromCache`; banner hilang sendiri saat snapshot segar tiba, tanpa kedip. Banner **tidak** boleh diganti dengan toast atau disembunyikan, karena pengguna bisa mengambil keputusan validasi dari angka lama.

## 8. Aksesibilitas

`Semantics` label untuk Lens Ring ("Kecocokan 96 persen"), tombol ikon, status chip, dan indikator onboarding ("Halaman N dari 3"); urutan fokus logis; target ≥ 48 dp; tidak mengandalkan warna saja; teks ≥ 14 sp; dukung TalkBack/VoiceOver; aksi geser selalu punya tombol setara. Ilustrasi onboarding dan foto device auth murni dekoratif (`ExcludeSemantics`).

## 9. Checklist Anti-Salinan (agent WAJIB menghindari tampilan lama)

- ❌ Header gradien teal dengan teks kecil di atas judul besar
- ❌ Warna utama teal/hijau `#00897B`; tombol aksi lebar penuh berwarna hijau
- ❌ Bottom nav berbentuk pil mengambang dengan badge merah
- ❌ Kartu putih bershadow dengan radius 16 dan ikon QR + toggle tema di setiap header
- ❌ Shadow tebal di semua kartu/daftar; v3.1 hanya memberi soft shadow tipis pada hero, KPI/bento, dan kartu tren
- ❌ Baris tiga statistik berdampingan di kartu perangkat
- ❌ Tab filter gaya "putih aktif" di atas daftar
- ❌ Tombol "Reset Status Validasi" lebar penuh di bawah daftar
- ✅ App bar rapat, tonal, Lens Ring, bento, daftar per hari, tumpukan kartu, 4 tab standar M3, pil

## 10. Fitur Rencana (dari spesifikasi lama) dan Statusnya

| Fitur                                     | Status                                                   |
| ----------------------------------------- | -------------------------------------------------------- |
| Notifikasi realtime                       | ✅ Fase 1 (26 Okt 2026) — lokal saat aplikasi aktif; isi OCR tidak tampil; push butuh Blaze |
| Grafik riwayat                            | ✅ P1 selesai — batang dari `count()` (digambar sendiri, tanpa `fl_chart`; §5.3) |
| Export CSV/PDF                            | ✅ CSV P1 selesai — 500 terbaru sesuai filter aktif, CSV titik-koma + BOM, consent sebelum menulis berkas (§5.3); PDF P2 |
| Multi-perangkat                           | P2 (pemilih perangkat di Hero)                           |
| Mode offline                              | ✅ Cache Firestore + banner `isFromCache` (7 Des 2026)    |
| TTS di aplikasi                           | P2 (`flutter_tts`, tombol "Dengarkan")                   |
| Ambang confidence untuk validasi otomatis | P2 — ditandai terpisah; tidak dihitung dalam % kecocokan |
