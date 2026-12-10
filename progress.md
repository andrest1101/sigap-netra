# Progress — SIGAP-NETRA App

## 2026-12-10 — Cuplikan README memakai file mentah 6000px

- **Keputusan pemilik:** gambar presentasi memakai berkas asli 6000×3375
  (3.632.023 byte) tanpa penurunan resolusi, menggantikan render 3200px
  kualitas 95 pada file yang sama (`assets/images/sigap_netra_presentation.jpg`).
  Gambar ini hanya untuk README dan tidak terbundel ke APK, jadi aplikasi
  tidak terpengaruh; biayanya hanya ukuran repo dan muat halaman README.
- **Verifikasi:** dimensi dan ukuran akhir dicek (6000×3375, 3.632.023 byte).
  Path dan teks README tidak berubah karena sudah menunjuk file ini dengan
  benar. Tanpa perubahan kode.

## 2026-12-10 — Cuplikan README diperbarui ke render HD yang lebih tajam

- **Sumber baru** `sigap-netra_presentation.jpg` (6000×3375) dirender ulang
  menjadi **3200×1800, kualitas JPEG 95 (680 KB)** menimpa file yang sudah
  di-track `assets/images/sigap_netra_presentation.jpg`. Di lebar tampil
  900px, hasil ini praktis setara ketajamannya dengan file mentah 3,6 MB
  karena browser tetap menurunkannya sekali tampil, tetapi repo tidak
  menanggung blob 3,6 MB. File mentah diamankan sebagai master di luar repo.
- **Alt-text dibetulkan.** Tiga ponsel pada gambar adalah Beranda, Riwayat,
  dan Perangkat; alt-text sebelumnya keliru menyebut Validasi.
- **Verifikasi:** dimensi dan ukuran file akhir dicek (3200×1800, 680.136
  byte) dan hasil render diinspeksi visual. Tanpa perubahan kode.

## 2026-12-10 — Pembersihan folder: hapus aset dan platform tak terpakai

- **Mockup `assets/ui_refactor/` dihapus dari disk** (7 file, ±11,9 MB,
  untracked). Gambar finalnya sudah berada di aset aplikasi, jadi tidak ada
  yang hilang dari produk. Komentar asal-usul aset yang menyebut folder itu
  ditulis ulang menjadi “mockup owner”.
- **Aset tidak terpakai dihapus dari repo:** `design_kacamata_beranda.png`
  versi tanpa trim (2,7 MB; aplikasi memakai versi trim), `hero_glasses.png`
  (terbundel di APK padahal tidak dirujuk kode; dikeluarkan juga dari
  `pubspec.yaml`), dan `logo.jpeg` sumber (yang dipakai `logo_mark.png`;
  komentar rujukannya disesuaikan).
- **Dokumen backlog usang dihapus:** `docs/ui_refinement_backlog.md` (batch
  UI sudah selesai; isinya hidup di `docs/ui_spec.md` + `progress.md`).
- **Platform yang tidak ditargetkan dihapus:** folder `web/` dan `linux/`
  (template Flutter). Android, iOS, dan Windows tidak berubah.
- **Sampah lokal dibersihkan:** `firestore-debug.log`. Penghapusan
  `todo.md` dan `planning_execution.md` yang sudah dilakukan pemilik ikut
  dicatat dalam commit pembersihan ini.
- **Verifikasi:** `flutter analyze` bersih, `flutter test` lulus penuh,
  `flutter build apk --debug` berhasil tanpa aset yang hilang. Tanpa perubahan
  perilaku aplikasi.

## 2026-12-10 — README: sederhanakan dua kalimat, hapus Roadmap, jelaskan MaixCAM

- **Paragraf package ID dihapus** dari Platform dan Kompatibilitas. Nama aplikasi
  sudah jelas dari judul, dan package final tetap tercatat di bagian Build.
- **Kalimat Spark dipersingkat** menjadi satu kalimat (“Backend memakai
  Firebase Spark agar tetap dapat berjalan tanpa biaya.”). Istilah Blaze,
  Cloud Functions, dan FCM tidak lagi tampil di README publik.
- **Section Roadmap dihapus total** beserta entri Daftar Isinya. Item
  Berikutnya tetap tercatat di `todo.md` dan “Nanti (P2)” tetap di `PRD.md`,
  jadi tidak ada informasi yang hilang.
- **Section MaixCAM ditulis ulang dengan bahasa awam:** apa itu MaixCAM,
  cara membaca uang (nominal + jarak), cara membaca teks dengan OCR, dan
  prinsip tetap bekerja tanpa internet. Blok kode `device/` tidak disertakan
  karena firmware berada di repo terpisah.
- **Verifikasi:** pencarian string lama bersih, anchor Daftar Isi cocok dengan
  heading yang ada, dan perubahan hanya dokumen (tanpa perubahan kode).

## 2026-12-10 — README: perbaiki cuplikan, Purpose, dan Roadmap

- **Gambar patah diperbaiki pada akarnya.** README menunjuk
  `assets/images/sigap_netra_presentation.jpg` (versi teroptimasi), tetapi yang
  ter-commit hanya `assets/images/SIGAP-NETRA_presentation.jpg` (asli 3,6 MB),
  sehingga di GitHub gambar tidak ditemukan. File asli dikeluarkan dari repo;
  yang dipakai adalah versi teroptimasi 207 KB.
- **Hero ditulis ulang.** Subtitle dan Purpose kini membuka dengan manfaat
  proyek bagi penyandang tunanetra (mengenali uang dan membaca teks/menu,
  dibacakan lewat headset), baru menjelaskan aplikasi pendampingnya. Badge
  "Status: Dalam Pengembangan" dihapus.
- **Roadmap dirampingkan.** Subbagian "Sudah tersedia di aplikasi" (duplikat
  Fitur Utama) dan item usang "Deploy rules 200 KB" dihapus; section menjadi
  dua daftar: Berikutnya dan Nanti (P2).
- **Status SHA diverifikasi.** Fingerprint yang diberikan pemilik cocok persis
  dengan debug keystore lokal, jadi README/`todo.md` kini menyatakan SHA
  debug terdaftar dan SHA release menyusul setelah release keystore dibuat.
  Placeholder Download APK dipersingkat.
- **Verifikasi:** path gambar cocok dengan file yang akan di-track, anchor
  Daftar Isi diperbarui ke `#roadmap`, dan tidak ada perubahan kode.

## 2026-12-10 — Cuplikan README + todo.md disinkronkan

- **Cuplikan dipasang di README.** `assets/images/SIGAP-NETRA_presentation.jpg`
  (6000×3375, 3,6 MB) dioptimasi menjadi
  `assets/images/sigap_netra_presentation.jpg` (1800×1013, **207 KB**, kualitas
  85) lalu ditampilkan terpusat dengan caption Beranda · Validasi · Riwayat.
  File asli dibiarkan tidak di-track sampai pemilik memutuskan nasibnya.
- **`todo.md` ditulis ulang.** Versi lama ter-indent 6 spasi sehingga dirender
  sebagai satu blok kode. Sekarang memakai Markdown normal dan menandai selesai:
  config MaixCAM, dokumen `devices/sigap-maixcam-01`, membership/`authUid`/
  `settings`, `device_id` final, login owner, dan cuplikan README. Yang tersisa:
  bukti perintah & log di app, release signing, tabel APK, verifikasi QR,
  TalkBack, retensi, dan peningkatan pembacaan perangkat.
- **Verifikasi:** tanpa perubahan kode. Ukuran/dimensi gambar dicek ulang
  (`1800×1013`, 207 KB), path README cocok dengan file yang ada, dan tidak ada
  em dash di README.

## 2026-12-09 — Package ID final + daftar kerja lanjutan

- **Package ID diselaraskan** dengan aplikasi Firebase yang baru:
  `android/app/build.gradle.kts` memakai `id.sigapnetra.companion`,
  `MainActivity.kt` dipindah ke `kotlin/id/sigapnetra/companion/`, dan
  `lib/firebase_options.dart` memakai `appId`
  `1:409661614037:android:ebceb991cba856f4837f5c` (bukan app lama).
- **README** menyebut package final (tanpa status "sementara") dan roadmap
  build tidak lagi menunggu keputusan package ID.
- **`todo.md` dibuat** berisi sisa pekerjaan: konfigurasi MaixCAM + membership
  owner, release keystore/signing, cuplikan tiga halaman, tabel APK, verifikasi
  QR, TalkBack, retensi, dan item iOS/opsional.
- **Verifikasi:** `dart format` bersih; `flutter analyze` **No issues**;
  `flutter test` **457 lulus**; `flutter build apk --debug` berhasil dengan
  applicationId baru (google-services cocok). Tanpa perubahan skema, rules,
  protokol perangkat, atau package.

## 2026-12-09 — README profesional

- **README ditulis ulang** mengikuti bahasa aplikasi sendiri, bukan menyalin
  referensi: hero + badge + Purpose, placeholder cuplikan tiga halaman dan APK,
  tabel platform, penjelasan untuk siapa dan cara kerja singkat (safety first,
  cloud second), tabel fitur dan teknologi, pohon struktur + aturan layer,
  prasyarat, mode simulasi/Firebase, konfigurasi Firebase, sisi perangkat
  MaixCAM, testing (457 Flutter + 29 rules), build/distribusi, keamanan &
  privasi, status/roadmap, dokumentasi, kontributor, dan lisensi.
- **Klaim diverifikasi:** setiap path yang dirujuk ada, angka test dihitung
  ulang, dan catatan lama yang keliru ("firebase_options.dart belum ada")
  dihapus karena file itu sudah tersedia untuk Android.
- **Placeholder jujur:** cuplikan aplikasi menyusul setelah terhubung alat
  asli; APK menyusul setelah rilis. Tidak ada tautan unduhan palsu.
- **Verifikasi:** tanpa perubahan kode; `flutter analyze` dan test suite tidak
  tersentuh. README ditinjau ulang untuk konsistensi heading, tautan daftar isi,
  dan ketiadaan em dash.

## 2026-12-09 — Poles akhir: copy, em dash, header hari, dan motion tambahan

- **Copy diperbaiki.** `signUpSubtitle` tidak lagi memuat klausa
  "tanpa mengubah cara kerja perangkat"; `historyNoDeviceBody` memakai
  "Riwayat bacaan" (bukan "Riwayat membaca"); `validationHeaderSubtitle`
  menjadi kalimat lengkap; kapitalisasi "Potongan" pada consent thumbnail
  diperbaiki.
- **Em dash dihapus dari seluruh copy UI:** `historyRowLabel` memakai titik dua,
  catatan offline dan tiga baris sumber data memakai titik/titik dua, dan empat
  teks OCR demo memakai tanda hubung. Aturan baru di `ui_spec.md`: copy UI tidak
  memakai em dash. Komentar kode tidak disentuh karena tidak tampil ke pengguna.
- **Header hari Riwayat dua baris.** `{N} pembacaan` dan `{uang} uang ·
  {teks} teks` dipisah, sehingga rincian jenis tidak lagi terpotong menjadi
  "1..." di 360 dp/1,3x. Test baru memastikan kedua teks utuh.
- **Motion tambahan.** Helper `staggeredChildren` membungkus tiap blok dengan
  `StaggeredIn`; diterapkan di Detail Perangkat, Detail Riwayat, Daftar Akun,
  dan Lupa Sandi. Batang komposisi Statistik Riwayat kini tumbuh sekali dari
  kiri (Transform.scale, layout akhir tidak berubah).
- **Tidak diubah (keputusan):** tiga kartu KPI Beranda tetap rata kiri; caption
  antrean Validasi tetap statis karena animasi konten header butuh perubahan
  API `LargeTitleScaffold` yang risikonya tidak sebanding.
- **Golden diregenerasi (perlu inspeksi owner):** Beranda ponsel/tablet,
  Pengaturan, Daftar Akun, dan tab Riwayat. Penyebabnya entrance StaggeredIn
  yang baru dan header hari dua baris; keadaan akhir fitur tidak berubah.
- **Verifikasi:** `dart format .` bersih; `flutter analyze` **No issues**;
  `flutter test` **457 lulus** (+1); `flutter build apk --debug` berhasil.
  Tanpa perubahan skema, rules, protokol perangkat, atau package.

## 2026-12-08 — Transisi tab: fade-through dengan dorongan naik 1%

- **Keputusan gerak.** Tab bottom navigation adalah tujuan sejajar, jadi tetap
  memakai fade-through (bukan shared-axis Y penuh seperti push hierarkis).
  Cabang masuk kini mulai dari **kanan-bawah**: geser horizontal 1,5% sesuai
  arah tab + dorongan naik 1%; cabang keluar memudar sambil bergeser sedikit ke
  kiri-atas. Skala masuk tetap 2%.
- **Alasan.** Naik penuh dari bawah untuk semua perpindahan tab akan terasa
  seperti menumpuk halaman baru, dan kembali ke tab sebelumnya tetap bergerak
  naik. Kombinasi horizontal-arah + naik tipis memberi sensasi kartu "menguat"
  tanpa menyalahi makna navigasi.
- **Test (+1, total 456):** cabang masuk harus punya `dx > 0` dan `dy > 0`
  (dari kanan-bawah) saat transisi berjalan. Reduce Motion tetap tanpa fade.
- **Verifikasi:** `dart format .` bersih; `flutter analyze` **No issues**;
  `flutter test` **456 lulus**; `flutter build apk --debug` berhasil. Tanpa
  perubahan skema, rules, protokol perangkat, atau package.

## 2026-12-08 — Motion v3: transisi dan entrance lebih terasa

- **Fondasi bersama.** `DesignTokens` menambah `motionCurveEmphasized`
  (Material emphasized decelerate) dan `animationPress` 160 ms;
  `MotionPolicy.emphasizedCurve` menjadi jalur kurva untuk entrance/transisi.
- **Transisi halaman** (`motionPage`): geser 2,5% → 4% + skala 0,985 → 1,
  300 ms masuk / 250 ms balik.
- **Pindah tab** (`FadeThroughBranchContainer`): fade + skala 2% + geser
  horizontal 2,5% sesuai arah tab, bukan sekadar cross-fade.
- **Pergantian state** (`MotionSwitcher`): geser 2,5% + skala 0,99.
  `StateEntrance` 10 dp, `StaggeredIn` 18 dp dengan kurva emphasized.
- **Umpan balik sentuh** (`PressableSurface`/`PressScale`): skala tekan
  0,985 → 0,97 dengan durasi 160 ms.
- **Notice beranimasi.** Widget baru `AnimatedNotice` (tinggi + fade) dipakai
  slot `notice` `LargeTitleScaffold` dan banner cache di Log koneksi, Kontrol,
  detail perangkat/riwayat, serta QR Wi-Fi supaya muncul/hilang tanpa
  melompatkan konten.
- **Progres & ring.** Garis progres header menganimasikan perubahan nilai.
  Busur `LensRing` kini menganimasikan perubahan nilai (baterai/akurasi);
  build pertama tidak dianimasikan agar golden dan keadaan awal identik.
- **Stagger diterapkan** di kartu seksi Pengaturan, blok Kontrol jarak jauh,
  hero/notice layar masuk, dan pergantian catatan realtime ↔ strip riwayat Log.
- **Sengaja tidak ditambah:** animasi berulang di kartu data, hero baru dari
  daftar Riwayat (tag `detection-{id}` bisa ganda antar cabang `IndexedStack`),
  bounce/confetti/partikel, dan stagger pada daftar panjang atau pembaruan
  realtime. Detail layar (detail perangkat/riwayat) tetap memakai
  `StateEntrance`/`MotionSwitcher` yang sudah ada.
- **Test (+2, total 455):** `animated_notice` (muncul/hilang, Reduce Motion);
  test tekan diperbarui ke 0,97; durasi `motionPage` diperbarui; test
  Pengaturan dan golden memakai `pumpAndSettle` agar pengukuran tidak terjadi
  di tengah entrance.
- **Verifikasi:** `dart format .` bersih; `flutter analyze` **No issues**;
  `flutter test` **455 lulus**; `flutter build apk --debug` berhasil. Golden
  commands dan Statistik Riwayat lulus tanpa regenerasi karena keadaan akhir
  tidak berubah. Tanpa perubahan skema, rules, protokol perangkat, atau package.

## 2026-12-08 — Perbaikan navigasi "Buka kontrol" dari Log koneksi

- **Gejala:** mengetuk **Buka kontrol** di tab Kontrol jarak jauh (Log koneksi)
  melempar assertion Flutter
  `keyReservation.contains(key) is not true` (`navigator.dart`).
- **Akar masalah:** Log koneksi adalah route top-level
  (`/pengaturan/koneksi/:deviceId`), sedangkan target lama
  `/perangkat/:deviceId/perintah` berada di dalam `StatefulShellRoute`.
  Mem-`push` route cabang shell dari luar shell menumpuk instance shell kedua
  di root Navigator; page key shell (`ValueKey(route.hashCode)`) sama dengan
  shell yang sudah ada. Assertion hanya aktif di mode debug, tetapi navigasinya
  memang salah di semua mode.
- **Perbaikan:** route Kontrol dipindah menjadi anak top-level Log
  (`/pengaturan/koneksi/:deviceId/kontrol`) lewat helper baru
  `ConnectionControlPath`; `CommandsScreen` menerima `fallbackRoute` agar
  tombol kembali saat deep-link kembali ke Log. `DeviceCommandsPath` tetap
  dipakai dari Detail Perangkat (jalur di dalam shell).
- **Test regresi:** `connection_control_navigation_test` memakai router asli,
  mem-push Log di atas shell, mengetuk Buka kontrol, memastikan layar Kontrol
  tampil tanpa exception, lalu kembali ke Log. Test sudah dibuktikan **gagal
  dengan assertion yang sama** saat CTA dikembalikan sementara ke jalur lama.
- **Verifikasi:** `dart format .` bersih; `flutter analyze` **No issues**;
  `flutter test` **453 lulus**; `flutter build apk --debug` berhasil. Tanpa
  perubahan skema, rules, protokol perangkat, atau package.

## 2026-12-07 — Koneksi & Kontrol jarak jauh: refactor UI/UX

- **Tab garis bawah diganti `SegmentedTrack`** dua segmen berikon di Log koneksi;
  `TabBarView` tetap aktif sehingga geser antar tab masih bekerja. Judul app bar
  menjadi **"Koneksi & kontrol"** karena halaman ini memuat dua modul.
- **Saringan severity satu baris** yang bisa digeser (`FilterChipRow.scrollable`,
  opsi baru; tab Perangkat tetap memakai Wrap). Saat severity dipilih, strip
  **"Menjelajah riwayat · {severity}"** + tombol **Kembali ke realtime**
  menjelaskan bahwa daftar bukan lagi streaming realtime.
- **`EventTile` diekstrak** ke `features/events/presentation/widgets/`:
  ikon severity di lingkaran tonal, pesan SemiBold, chip severity + waktu
  relatif + kode mentah monospace, latar tonal tipis untuk peringatan/gangguan.
  Semantik membacakan severity, pesan, dan waktu absolut.
- **Pengelompokan harian bersama:** `core/utils/day_groups.dart` (fungsi murni
  `groupByDay`) + `core/widgets/day_group_header.dart` ("Hari ini"/"Kemarin"/
  tanggal) dipakai timeline event dan riwayat perintah.
- **Log koneksi:** skeleton saat memuat, empty state kontekstual (tanpa
  perangkat → **Buka Perangkat**), pull-to-refresh (realtime dan halaman
  server), catatan realtime bertitik status, footer paginasi tonal dengan
  retry inline, dan tab Kontrol baca-saja dengan tautan **Buka kontrol**.
- **Kontrol jarak jauh:** kartu konteks perangkat (nama, chip konektivitas,
  terakhir aktif, catatan online/offline), CTA gradien **Sinkronkan sekarang**
  sebagai aksi utama, empat `ActionTile` sekunder (Restart bernada bahaya,
  Pasang ulang Wi-Fi bernada peringatan), catatan perintah menunggu alat,
  ringkasan status riwayat, empty state dengan aksi, dan pull-to-refresh.
- **Test (+9, total 452):** 4 unit `groupByDay`, 2 widget `EventTile`, dan 3
  widget Log koneksi (strip mode riwayat + kembali realtime, empty state tanpa
  perangkat, 360×800 @1,3× tanpa overflow). Golden
  `commands_phone_light.png` diregenerasi karena tata letak berubah.
- **Verifikasi:** `dart format .` bersih; `flutter analyze` **No issues**;
  `flutter test` **452 lulus**; `flutter build apk --debug` menghasilkan
  `app-debug.apk`. Tanpa perubahan skema, rules, protokol perangkat, atau
  package.
- **Catatan:** inspeksi visual golden commands tetap perlu dilakukan owner
  sebelum presentasi (agent tidak dapat memastikan tampilan gambar).

## 2026-12-07 — Batch 6: status cache Firestore tampil jujur (offline banner)

- **Satu pembungkus lintas lapisan:** `core/entities/cached_snapshot.dart`
  (`CachedSnapshot<T>`) membawa data hasil pemetaan **dan** `isFromCache`.
  Domain, data, dan presentasi memakainya tanpa mengimpor Flutter/Firebase.
- **Data layer membaca metadata Firestore:** stream perangkat, pembacaan
  terbaru/detail, antrean validasi, event, dan perintah memakai
  `.snapshots(includeMetadataChanges: true)` lalu meneruskan
  `metadata.isFromCache`. Sumber simulasi selalu mengirim `isFromCache: false`;
  `DetectionPage` mendapat `isFromCache` untuk halaman riwayat.
- **Presentasi tidak berubah tipe publik:** provider mentah (`raw*Provider`)
  menyimpan `CachedSnapshot`, sedangkan provider yang dibaca layar tetap
  `AsyncValue<List<T>>`. Penanda cache dibaca lewat provider terpisah
  (`devicesFromCacheProvider`, `latestDetectionsFromCacheProvider`,
  `pendingDetectionsFromCacheProvider`, `eventsFromCacheProvider`,
  `commandsFromCacheProvider`, `deviceFromCacheProvider`,
  `detectionFromCacheProvider`) sehingga pemanggil lama dan test tidak perlu
  tahu soal metadata.
- **Banner terpasang nyata:** `LargeTitleScaffold` mendapat slot `notice` tetap
  di bawah header (tidak ikut tergulir). `OfflineBanner` kini tampil di Beranda
  (cache perangkat **atau** pembacaan), Validasi, Riwayat (flag halaman), dan
  Perangkat, serta di layar anak detail riwayat, log koneksi, kontrol perintah,
  detail perangkat, dan QR Wi-Fi. Tombol "Coba lagi" meng-invalidate provider
  mentah yang benar.
- **Test baru (+8):** `CachedSnapshot` (default/map), `DetectionPage` (default
  dan kesetaraan), banner Perangkat untuk snapshot cache vs segar, serta slot
  `notice` pada `LargeTitleScaffold` (posisi tetap saat konten digulir). Total
  **443 lulus**, `flutter analyze` bersih, `flutter build apk --debug` berhasil.
  Tanpa perubahan skema, rules, protokol perangkat, atau package.

## 2026-12-06 — Validasi: gulir vertikal bebas, navigasi antrean lewat panah

- **Konflik gestur dihapus:** `PageView` horizontal yang membungkus seluruh isi kartu diganti satu kartu aktif + tombol panah 48 dp di atas foto (fade + skala tipis, Reduce Motion tanpa transformasi). Drag vertikal di mana pun selalu menggulir; tidak ada lagi swipe ke bawah yang berubah jadi geser kartu.
- **Dock aksi dirapatkan:** pil keputusan 48 dp (tetap target sentuh minimum) dengan padding 8/12, sehingga area kartu bertambah ±20 dp.
- **Kartu dirapatkan:** padding panel info dan jarak antar-blok dikurangi tanpa membuang data; foto tetap 4:3 agar nominal uang tidak terpotong.
- **Test:** test swipe lama diganti test tombol panah + test regresi "drag vertikal di foto menggulir, bukan pindah kartu". Golden Validasi (kartu & langkah berikutnya) diregenerasi dan diinspeksi. Total **435 lulus**, analyze bersih, APK debug terbangun.

## 2026-12-06 — QR Wi-Fi: halaman profesional + bottom nav disembunyikan

- **Alur fokus penuh:** route `/perangkat/:deviceId/wifi` dipindah keluar
  `StatefulShellRoute`, jadi bottom navigation tidak lagi tampil selama wizard
  tiga langkah (sama seperti layar masuk). Deep link dan tombol kembali tidak
  berubah.
- **Konteks nyata:** kartu "Perangkat tujuan" menampilkan nama perangkat dan
  chip status konektivitas dari `deviceProvider`; tidak tampil sebelum data ada
  (tanpa placeholder rekaan).
- **Visual:** stepper kustom kini berada di `SectionCard` dengan penanda aktif
  terisi, langkah selesai bercentang; form dikelompokkan dalam kartu berjudul
  seksi, memakai `SegmentedTrack` (bukan `SegmentedButton`), field berikon
  dengan helper sandi, dan `GradientPillButton` di **bilah aksi lengket**.
- **Cacat fitur diperbaiki:** "Ingat nama jaringan" dulu tidak berefek apa pun.
  Sekarang SSID disimpan per mode (hotspot/rumah) di `shared_preferences` dan
  diprefill saat layar dibuka; kata sandi tetap tidak pernah disimpan.
  Pilihan mode kini mengubah panduan isian, bukan sekadar dekorasi.
- **Langkah QR:** kartu putih besar + pil SSID + catatan privasi berikon;
  catatan teknis payload diganti bahasa pengguna.
- **Langkah menunggu:** `LensRing` menampilkan progres hitung mundur (bukan
  sekadar denyut), dengan daftar periksa nyata; state terhubung/timeout memakai
  kartu dan aksi yang sama jelasnya.
- **Test:** +4 (mode mengubah panduan, simpan/prefill SSID, golden form, golden
  QR). Total **434 lulus**, `flutter analyze` bersih, APK debug terbangun.
  Tanpa perubahan skema, rules, protokol perangkat, atau package.

## 2026-12-06 — Batch 5 UI + halaman Daftar + aset hero menyatu

- **Satu jalur header:** cabang app bar datar `LargeTitleScaffold` yang tidak
  pernah dipakai aplikasi dihapus (parameter `gradientHeader`, `headerTitle`,
  `bottom`, dan method render non-gradient). Empat tab akar kini benar-benar
  melewati satu jalur render; test `large_title_scaffold_test` diarahkan ke jalur
  itu sehingga menguji tampilan yang dilihat pengguna. Token
  `DesignTokens.headerHeight` yang tidak dipakai dihapus — tinggi header memang
  mengikuti isi (safe area + judul + caption).
- **Dokumen header disinkronkan:** `docs/ui_spec.md` memakai warna sebenarnya
  `#3337D6 → #5558E8` (bukan `#4534D8 → #6C5DF0`), bullet "app bar tanpa
  gradien" dihapus, dan caption dijelaskan berada di header tetap (tidak ikut
  tergulir).
- **Aset hero Beranda:** latar putih di dalam lingkar tali pada
  `design_kacamata_beranda_trim.png` dibuat transparan (piksel putih opak
  dibersihkan dengan dilasi 2 px agar tepi tidak menyisakan garis putih).
  Gradient kartu sekarang terlihat menembus rongga tali, jadi ilustrasi menyatu
  di ponsel maupun tablet. Test baru `hero_asset_test` memeriksa alpha 0 di
  rongga tali dan alpha 255 di badan alat.
- **Halaman Daftar (`/daftar`) baru:** `SignUpSheet` (bottom sheet) dihapus dan
  diganti `SignUpScreen` halaman penuh bergaya aurora — baris atas tombol
  kembali + lockup merek, chip eyebrow **AKUN PENDAMPING**, judul "Buat akun
  pendamping", strip tiga manfaat berikon, kartu form radius hero (Nama, Email,
  Kata sandi + helper, Konfirmasi), `AuthMessageCard` untuk error, CTA gradien,
  kartu privasi, dan footer "Sudah punya akun? Masuk". Form dapat digulir;
  validasi dan use case `SignUpWithEmail` tidak berubah. Router mengizinkan
  `/daftar` tanpa sesi dan mengalihkan pengguna yang sudah masuk ke Beranda.
- **l10n:** 12 kunci baru (`signUp*`) + `AuthTextField.helperText` untuk aturan
  kata sandi. Tidak ada string hardcoded.
- **Test baru (+9):** 6 test `SignUpScreen` (render, email invalid, konfirmasi
  beda, akun valid, 360×640 @1,3×, golden baru), 2 test redirect `/daftar`, dan
  1 test aset hero. Test login yang semula membuka sheet diperbarui menjadi
  navigasi halaman.
- **Golden:** Beranda ponsel/tablet diregenerasi setelah aset hero berubah; golden
  baru `sign_up_light.png` diinspeksi. Riwayat, Perangkat, Login, dan Lupa Sandi
  tetap sama (tidak ada perubahan visual).
- **Banner status bawah Beranda dihapus (keputusan owner 6 Des 2026):**
  `DeviceStatusBanner` menduplikasi kartu status atas (status konektivitas +
  navigasi ke detail perangkat). Satu-satunya informasi uniknya — waktu
  terakhir aktif — dipindah ke kartu status atas sebagai baris kecil berikon
  di bawah nama perangkat. Dua kunci l10n yang hanya dipakai banner dihapus
  (`homeLastActiveBanner` tetap dipakai di kartu atas).
- Verifikasi: `dart format .` bersih; `flutter analyze` **No issues**;
  `flutter test` **430 lulus**; `flutter build apk --debug` menghasilkan
  `app-debug.apk`. Tanpa perubahan skema, rules, protokol perangkat, atau package.
- **Masih terbuka:** Batch 6 (offline banner) menunggu keputusan owner.

## 2026-12-06 — Batch 4 UI: defect per halaman (hero, lupa sandi, istilah, chip, login)

- **Hero Beranda tablet:** `WelcomeHeroCard` tidak lagi memakai `Transform.scale`
  1,2 pada ilustrasi kacamata. Skala itu melebarkan gambar melewati kolomnya dan
  menimpa subjudul di tablet; `BoxFit.contain` di dalam `Expanded` kini menjaga
  gambar tetap di kolomnya. Dikunci test geometri: rect teks salam tidak
  beririsan dengan rect gambar, dan gambar tetap di dalam kartu hero.
- **Lupa kata sandi:** bingkai ilustrasi amplop dikunci 132 dp dan dipusatkan,
  jadi lencana amber `lock_reset` menempel di sudut kartu — bukan mengambang di
  tepi kanan layar seperti sebelumnya (dulu `Positioned` relatif terhadap lebar
  kolom penuh). Test mengunci jarak pusat lencana ke pusat amplop.
- **Istilah `lastSeen`:** `deviceLastSeenLabel` di tab Perangkat berubah dari
  "Terakhir terlihat" menjadi **"Terakhir aktif"**, sama dengan Beranda
  (`homeLastActiveBanner`) — `lastSeen` adalah heartbeat, bukan bukti
  sinkronisasi cloud. l10n ARB + hasil generate ikut diperbarui.
- **Chip Riwayat:** empat chip filter kini selalu satu baris pada 360 dp (lebar
  konten 320 dp). Chip kategori tidak lagi memakai ikon avatar, padding baris
  dirapatkan (5/4) dan jarak 6 dp; tinggi tap target 48 dp tetap. Test
  mengukur baseline keempat label sama.
- **Login:** tepi foto hero dilebur dengan dua `ShaderMask` `dstIn` (fade alfa
  horizontal + vertikal) plus `ClipRRect` radius hero, menggantikan lapisan
  warna solid. Foto memudar ke latar aurora yang sebenarnya sehingga tidak lagi
  terbaca sebagai kotak tempel, termasuk saat warna latar berubah.
- **Test baru (+3):** geometri hero tablet, posisi lencana lupa sandi, dan chip
  Riwayat satu baris. `history_screen_test` kini memuat font aplikasi agar
  pengukuran chip memakai metrik Plus Jakarta Sans yang sebenarnya.
- **Golden terdampak** diregenerasi dan diinspeksi satu per satu: Beranda
  ponsel/tablet, Login, Lupa Kata Sandi, Riwayat, dan tab Perangkat (istilah
  "Terakhir aktif").
- `docs/ui_spec.md` (§5.1 hero, §Riwayat daftar, §5.4 Perangkat, §5.7 Login &
  Lupa Kata Sandi) disinkronkan.
- Verifikasi: `dart format .` bersih; `flutter analyze` **No issues**;
  `flutter test` **421 lulus** (+3); `flutter build apk --debug` menghasilkan
  `app-debug.apk`. Tidak menyentuh skema, rules, protokol perangkat, atau
  menambah package.
- **Belum diputuskan owner:** banner status di bawah Beranda yang menduplikasi
  informasi kartu status atas (tetap dipertahankan sampai ada keputusan).

## 2026-12-05 — Batch 3 UI: layar anak, header ramping, Pengaturan v4

- **Batas visual layar anak:** `BackAppBar` kini berpermukaan putih
  (`surfaceContainerLowest`) dengan hairline bawah `outlineVariant` dan
  `elevation`/`scrolledUnderElevation` 0, sehingga judul dan konten tidak lagi
  menyatu dengan scaffold lavender.
- **Grid konten:** widget bersama `ContentWidth` (maks 640 dp, dipusatkan)
  diterapkan ke Pengaturan, Detail Perangkat, Kontrol, Detail Riwayat,
  Log Koneksi, Pasang Wi-Fi, Validasi, dan Riwayat agar di tablet konten tetap
  satu kolom terbaca dan sejajar header.
- **Judul ganda Log Koneksi:** tab pertama kini **Koneksi** (`eventsTabLabel`);
  app bar tetap "Koneksi dan sinkronisasi".
- **Header lebih ramping:** padding atas 4 dp, jarak judul→caption 4 dp,
  padding bawah 12 dp. Tagline Beranda dipersingkat menjadi
  **"Pantau, validasi, dan kelola perangkat"** (lebih mudah dipahami, satu baris).
- **Aksi cepat Perangkat:** label **Sinkronkan** (`commandsSyncNowShort`) dan
  baris `IntrinsicHeight` + `Expanded` sehingga kartu QR Wi-Fi sama tinggi
  dengan kartu Sinkronkan.
- **Avatar Pengaturan:** glyph **gear penuh** (`settings_rounded`) menggantikan
  inisial "S"/ikon orang, dengan dua varian warna (app bar terang & header
  gradient).
- **Pengaturan v4:** hero akun bergradient violet dengan cincin lensa, eyebrow
  AKUN, identitas tersamar, tombol Keluar outlined stadium; header seksi
  berikon (shield/bel/tune/info); keterangan menyatu sebagai subtitle saklar;
  kartu Tentang memuat `LogoMark`, tagline, dan versi; body dibatasi 640 dp.
- **Test baru (+11):** `child_screen_shell_test` (ContentWidth 390/1000 +
  tinggi diteruskan ke ListView, BackAppBar hairline dan tombol kembali), tinggi
  kartu QR = Sinkronkan, Pengaturan v4 (hero, ikon seksi, kartu Tentang, tablet
  640), dan label tab Koneksi.
- **Golden** seluruh suite (commands, device detail, device tab, history,
  home, settings, validation) diregenerasi setelah perubahan yang disengaja dan
  diinspeksi satu per satu.
- `docs/ui_spec.md` (§ App bar, 5.1, 5.4, 5.6) disinkronkan.
- Verifikasi: `dart format .` bersih; `flutter analyze` **No issues**;
  `flutter test` **418 lulus** (+11); `flutter build apk --debug` menghasilkan
  `app-debug.apk` (exit code PowerShell 1 hanya dari peringatan Android x86).
  Tidak menyentuh skema, rules, protokol perangkat, atau menambah package.

## 2026-12-05 — Batch 2 UI: tinggi & grid header konsisten

- **Masalah:** tinggi header berbeda antar tab karena Beranda tanpa caption
  (≈72 dp vs ≈95 dp), header Validasi berubah tinggi saat antrean muncul/hilang,
  isi header tidak dibatasi `maxContentWidth` sehingga di tablet judul di kiri
  layar sementara avatar menempel kanan, dan garis progres 3 dp menumpuk di atas
  gelombang dekoratif.
- **Caption selalu ada:** Beranda memakai `homeHeaderTagline` ("Pendamping
  Cerdas, untuk Akses yang Lebih Inklusif" — key lama yang sebelumnya orphan);
  Validasi memakai `validationHeaderSubtitle` saat antrean kosong/memuat dan
  progres "1 dari N" saat antrean berisi. Tinggi header empat tab kini sama
  (test mengukur 95 dp di 390 dp).
- **Grid:** isi header (judul + caption + aksi) dibungkus `Center` +
  `ConstrainedBox(maxContentWidth: 640)`, jadi di tablet judul dan avatar
  sejajar kolom body (x = 100 pada layar 800).
- **Progres vs gelombang:** `GradientHeader` dan `_HeaderWavePainter` menerima
  `bottomInset`; garis progres 3 dp memakai ruangnya sendiri sehingga tidak
  bertumpuk dengan gelombang. Garis tetap `Positioned` agar kemunculannya tidak
  mengubah tinggi header.
- **Judul seragam:** override `headerTitle` duplikat di Beranda/Validasi dihapus;
  semua tab memakai jalur judul `LargeTitleScaffold` (18/SemiBold, putih,
  `maxLines: 1` + ellipsis). `SimulationBadge` menyusut menjadi ikon saja pada
  skala teks >≈1,4× atau lebar <360 dp agar judul tab tetap utuh; label
  Semantics tetap membacakan "Mode simulasi".
- **Test baru (+5):** tinggi header empat tab sama, caption ada di setiap tab,
  garis progres tidak mengubah tinggi header, isi header sejajar kolom 640 di
  tablet, dan badge ringkas pada teks 1,8×. `navigation_back_test` kini memuat
  font aplikasi agar pengukuran memakai metrik nyata (bukan Ahem).
- **Golden** `home_tab`, `home_tablet`, `device_tab`, `device_tab_phone`,
  `history_tab`, `history_stats`, `validation_tab`, `validation_swipe`
  diregenerasi karena perubahan tinggi/caption header yang disengaja, lalu
  diinspeksi satu per satu.
- `docs/ui_spec.md` §5.1/§5.2 disinkronkan (caption selalu ada, grid 640,
  progres terpisah dari gelombang, perilaku badge).
- Verifikasi: `dart format .` bersih; `flutter analyze` **No issues**;
  `flutter test` **407 lulus** (+5); `flutter build apk --debug` menghasilkan
  `app-debug.apk` (exit code PowerShell 1 hanya dari peringatan Android x86).
  Tidak menyentuh skema, rules, protokol perangkat, atau menambah package.

## 2026-12-05 — Batch 1 UI: aksi header gradient terbaca

- **Masalah:** ikon `refresh` (tab Perangkat) dan menu `⋯` (tab Riwayat) memakai
  warna tema `onSurfaceVariant` di atas violet `#3337D6` → kontras **≈1,2:1**,
  jauh di bawah WCAG 1.4.11 (≥3:1 untuk komponen antarmuka). Avatar Pengaturan
  memakai `primaryContainer` terang sehingga tidak satu bahasa dengan ikon
  header.
- Widget baru `lib/core/widgets/header_action_bar.dart`: `IconButtonTheme`
  putih untuk **seluruh** aksi header gradient. Tema lokal *menggantikan* tema
  global, jadi target sentuh 48 dp ditulis ulang di dalamnya agar audit U6 tetap
  terjaga. `LargeTitleScaffold` merender aksi lewat widget ini, sehingga aksi
  baru otomatis ikut aturan tanpa mengingat `color:` per pemanggil.
- `SettingsAvatarButton` mendapat varian `onGradient` (lingkaran putih 16%,
  border putih 45%, isi putih, lencana gear putih + ikon violet). Varian bawaan
  untuk app bar terang **tidak berubah**. Empat tab akar memakai varian gradient
  dan urutan aksi diseragamkan: penanda simulasi → aksi sekunder → avatar
  (sebelumnya avatar mendahului menu di tab Riwayat).
- `docs/ui_spec.md`: aturan warna/urutan aksi header + inventaris
  `HeaderActionBar`.
- Test baru: warna ikon aksi header gradient = putih (kontras putih↔violet
  **7,9:1**), target sentuh 48 dp tetap ada, judul/aksi sebaris, dan avatar
  `onGradient` berisi putih.
- Golden `home_tab`, `home_tablet`, `device_tab_phone`, `device_tab`,
  `history_tab`, `history_stats`, `validation_tab`, `validation_swipe`
  diregenerasi karena perubahan warna aksi yang disengaja, lalu diinspeksi satu
  per satu.
- Verifikasi: `dart format .` bersih; `flutter analyze` **No issues**;
  `flutter test` **402 lulus** (+3 test baru); `flutter build apk --debug`
  menghasilkan `app-debug.apk` (exit code PowerShell 1 hanya dari peringatan
  Android x86, seperti entri sebelumnya). Tidak menyentuh skema, rules,
  protokol perangkat, atau menambah package.

## 2026-12-04 — Fase 3: refactor Beranda

- `lib/features/home/presentation/home_screen.dart` menyusut dari **1.289 ke 123
  baris**. Widget dipindah ke `presentation/widgets/`: `home_status_cards.dart`
  (kartu status, pill baterai, langkah offline, banner status), `home_hero_kpi.dart`
  (hero salam, baris KPI, kartu KPI), `home_recent_activity.dart` (aktivitas +
  skeleton/error/empty/baris/thumbnail/badge), `home_states.dart` (loading &
  tanpa perangkat), dan `home_failure_text.dart` (pesan error bersama).
- API publik dipertahankan lewat `export` di `home_screen.dart`, sehingga router dan
  test yang mengimpor file lama tidak berubah. Tidak ada perubahan query,
  provider, `limit`, string, rute, atau logika animasi.
- Verifikasi: `dart format .` bersih, `flutter analyze` No issues,
  `flutter test` **399 lulus** tanpa golden diregenerasi (`git diff` pada golden
  Beranda kosong), dan `flutter build apk --debug` menghasilkan `app-debug.apk`.

## 2026-12-04 — Fase 2: aksesibilitas U6 (bagian otomatis)

- Test baru `test/core/accessibility_u6_test.dart`: `SectionHeader` membuka satu
  node header, `StatusChip` berlabel + ikon (bukan warna saja), kontras AA
  `StatusColors.content` di atas `container`/`surfaceContainerLow`/
  `primaryContainer`, dan avatar Pengaturan memiliki target 48 dp.
- Test text scale **2,0×** ditambahkan di Beranda, Validasi, Riwayat, dan Login.
  Satu overflow nyata (79 px) muncul di kartu Validasi pada baris kategori +
  nama perangkat: kini memakai `Wrap` hanya saat faktor teks > 1,5×, sehingga
  tampilan 1,0×/1,3× dan golden tetap identik — teks tidak disembunyikan.
- Backlog U6 diperbarui. Uji **TalkBack alur penuh belum diklaim selesai** —
  memerlukan perangkat fisik; pohon Semantics sudah diuji di widget test.
- Verifikasi: `dart format .` bersih, `flutter analyze` No issues,
  `flutter test` **399 lulus**, dan `flutter build apk --debug` menghasilkan
  `app-debug.apk` (exit code PowerShell 1 hanya dari peringatan Android x86,
  seperti entri sebelumnya).

## 2026-12-04 — Kontrak jujur: QR & waktu (tanpa perubahan perilaku)

- **QR Wi-Fi tidak lagi diklaim "format legacy terverifikasi".** `buildWifiQrPayload()`
  tetap merender ZXing `WIFI:T:WPA;S:…;P:…;;`, tetapi komentar kode, doc layar,
  dan test characterization menyatakan format itu **belum diverifikasi** terhadap
  aplikasi Kotlin/firmware (PRD §14). Sumber kebenaran tetap `docs/device_protocol.md` §5.
- Teks status QR dipindah dari konstanta hardcode `kWifiQrPayloadNote` ke
  `l10n.provisioningQrFormatNote` (`app_id.arb` + generated), sesuai aturan semua
  string UI lewat ARB. Payload dan alur provisioning tidak berubah; kata sandi
  tetap tidak disimpan.
- **Selisih kontrak waktu didokumentasikan, bukan ditutup:** draf device memakai
  heartbeat 60 dtk dan poll 30 dtk, `AGENTS.md` §7 menulis 30 dtk, PRD D4
  menargetkan poll 10 dtk, dan draf device masih mengisi `createdAt`/`lastSeen`
  dari jam perangkat. Ambang online aplikasi tetap 90 dtk — tidak diperlonggar.
- Dokumen diselaraskan: `docs/device_protocol.md` (rules v0.4, §2, §5, §8.4,
  §11 #7/#11/#14/#33), `docs/firestore_schema.md` §7.2, `docs/ui_spec.md` §5.5,
  dan `planning_execution.md` (koreksi 3.6 + 2 blocker baru). **Tidak ada**
  perubahan schema, rules, indexes, atau kode device.
- Verifikasi: `dart format .` 251 berkas, 0 berubah; `flutter analyze` No issues;
  `flutter test` **390 lulus**. Golden tidak diregenerasi.

## 2026-12-04 — Kartu QR Wi-Fi selaras di Aksi cepat

- Tile **QR Wi-Fi** di tab Perangkat tidak lagi memakai `tertiaryContainer`
  (pink dari palet seed) — kini `primaryContainer`/`onPrimaryContainer`, sama
  seperti **Sinkronkan sekarang**. Tiga tile lain tetap memakai tone sejuk
  masing-masing; aksi, rute, dan payload tidak berubah.
- Label tile disingkat dari "Tampilkan QR Wi-Fi" menjadi **QR Wi-Fi** (sama
  seperti aksi Beranda) agar tidak terpotong menjadi `Wi- / Fi` pada lebar
  390 dp. Subtitle penjelas tetap tampil.
- Test regresi warna badge ditambahkan; golden `device_tab_light` dan
  `device_tab_phone_light` diregenerasi lalu diinspeksi manual (ikon lavender,
  judul satu baris, tidak ada overflow).
- `docs/ui_spec.md` §5.4 diperbarui. Verifikasi: `dart format .` 251 berkas,
  0 berubah; `flutter analyze` No issues; `flutter test` **391 lulus**.

## 2026-12-03 — Micro-interaction motion v3

- Menambahkan `PressScale` untuk tombol gradien dan CTA bulat tanpa mengganti
  InkWell/ripple/fokus; Reduce Motion dan tombol nonaktif tidak mengecil.
- StatusChip kini menghaluskan pergantian warna/label, pesan error/sukses auth
  tumbuh halus (catatan informasi statis tetap tanpa entrance), dan KPI akurasi
  Beranda berhitung saat agregat berubah.
- Grafik Statistik menumbuhkan batang berurutan kiri→kanan; baris Riwayat yang
  baru muncul memakai entrance bertahap dengan key per deteksi, tanpa mengubah
  query, pagination, atau perilaku `Dismissible`.
- Provisioning memperhalus progres/centang langkah, kemunculan QR, perubahan
  angka countdown, dan cincin sukses satu kali. Ukuran QR, payload, alur, serta
  timer koneksi tidak berubah. Reduce Motion langsung menampilkan hasil.
- Menambahkan tes `PressScale`; tes terkait Riwayat, Statistik, provisioning,
  command, auth lulus. `flutter analyze` bersih dan seluruh **390 tes lulus**.
  Golden command kembali stabil setelah membuang stagger yang tidak perlu pada
  riwayat statis; catatan info lupa sandi juga tidak lagi tumbuh saat halaman
  pertama kali dibuka.

## 2026-12-03 — Motion menyeluruh v2 (navigasi, state, entrance, tekan)

- `PressableSurface` diperluas: `customBorder` untuk bentuk pil dan
  `pressedScale` yang dapat diatur. Diterapkan pada kartu Riwayat, foto
  Validasi/Detail Riwayat, langkah stepper Wi-Fi, tombol keputusan Validasi,
  serta banner status Beranda — ripple/fokus native tetap aktif dan layout tidak
  bergeser. `dart format`, `flutter analyze`, seluruh tes, dan build APK debug
  diverifikasi.
- Menambahkan `MotionSwitcher` untuk pergantian state di dalam layar:
  cross-fade + geser 2% dengan token motion. Dipakai di Riwayat (Daftar ↔
  Statistik + loading/error/empty/data), Validasi, Log Koneksi, dan Detail
  Perangkat. Key mewakili jenis state sehingga snapshot realtime tidak
  memutar ulang animasi.
- Entrance satu kali dipasang pada body Pengaturan, Detail Perangkat, Detail
  Riwayat, QR Wi-Fi, Perintah, Log Koneksi, Login, Onboarding, dan Lupa Sandi;
  konten `LargeTitleScaffold` tidak dibungkus entrance ganda.
- Transisi tab fade-through kini menambahkan skala masuk tipis 1,5%. Durasi,
  kurva, dan animasi status memakai `MotionPolicy`; Reduce Motion meniadakan
  transformasi tanpa menghilangkan informasi/status.
- Tes baru `MotionSwitcher` mencakup transisi antar-state, pembaruan key sama
  tanpa fade ulang, dan Reduce Motion. Tes golden disesuaikan agar menunggu
  entrance selesai (`pumpAndSettle`).
- `docs/ui_spec.md` §2.1 diperbarui. `dart format` bersih,
  `flutter analyze` tanpa isu, seluruh **388 tes** lulus, dan
  `flutter build apk --debug` berhasil.

## 2026-12-01 — Feedback tekan kartu

- Menambahkan `PressableSurface`: kartu/baris aksi interaktif mengecil halus
  1,5% selama ditekan, tetap memakai InkWell untuk ripple/fokus native dan
  tidak mengubah ukuran layout atau target sentuh. Kartu non-interaktif tidak
  dianimasikan.
- Diterapkan pada `BentoTile` yang punya aksi dan seluruh `ActionTile` aktif;
  Reduce Motion meniadakan transformasi. Tes mencakup tekan-lepas dan Reduce
  Motion.
- Diterapkan juga pada kartu status/aktivitas Beranda dan kartu status/aksi
  cepat Perangkat; ripple InkWell tetap dipertahankan. `dart format` bersih,
  `flutter analyze` tanpa isu, seluruh **385 tes** lulus, dan build APK debug
  berhasil.

## 2026-12-01 — Animasi Statistik Riwayat

- Grafik batang tumbuh ketika jendela statistik berganti; perubahan count
  realtime dalam jendela yang sama tidak mengulang animasi.
- Ring akurasi dan KPI memakai animasi nilai yang ada/berdurasi standar untuk
  menuju hasil agregat baru. `MotionPolicy` menonaktifkan gerak grafik/ring saat
  sistem meminta Reduce Motion; kontrak data dan query tidak berubah.
- Tes menegaskan grafik berada dalam progres tumbuh setelah ganti rentang.
- `dart format` bersih, `flutter analyze` tanpa isu, seluruh **383 tes** lulus,
  dan `flutter build apk --debug` berhasil.

## 2026-12-01 — Motion konten & state v1

- `LargeTitleScaffold` menganimasikan konten saat pertama kali dipasang dengan
  fade + gerak vertikal 8 dp/250 ms. Transisi satu kali pada mount; perubahan
  snapshot realtime tidak mengulang entrance.
- `EmptyView` dan `ErrorView` memakai transisi yang sama saat menjadi state
  halaman mandiri. Skeleton tetap memakai shimmer yang sudah ada.
- `StaggeredIn` kini mengikuti token durasi/kurva motion dan menghormati Reduce
  Motion (sebelumnya durasinya tetap 420 ms). Tidak ada perubahan data/aksi.
- Tes widget memverifikasi entrance tidak berulang setelah rebuild dan konten
  langsung tampil saat Reduce Motion aktif. `dart format` bersih,
  `flutter analyze` tanpa isu, seluruh **382 tes** lulus, dan build APK debug
  berhasil.

## 2026-12-01 — Motion sistematis v1

- Transisi push lintas layar kini memakai helper `motionPage`: fade + slide
  vertikal halus 8 dp/250 ms dengan kurva desain bersama. Diterapkan pada
  login/onboarding, lupa sandi, pengaturan/log, detail riwayat/perangkat, QR,
  dan perintah; perpindahan tab tetap memakai fade-through shell.
- Durasi menjadi nol ketika OS meminta Reduce Motion. Tidak mengubah route,
  isi data, aksi perangkat, atau animasi khusus yang sudah berjalan.
- Tes helper memeriksa durasi standar dan Reduce Motion; tes router/back-nav
  lulus. `dart format` bersih, `flutter analyze` tanpa isu, dan seluruh **380
  tes** lulus (`flutter test`).

## 2026-12-01 — Polesan profesional Statistik Riwayat

- Pemilih 7 hari/4 minggu memakai `SegmentedTrack` bersama, dengan ikon
  kalender dan target sentuh penuh yang konsisten dengan Riwayat/Validasi.
- Hero akurasi kini punya eyebrow periode dan gradien lembut; KPI dilengkapi
  ikon untuk pemindaian cepat. Header grafik mendapat badge konteks, grafik
  diperbesar dengan batang lebih tegas, dan struktur kartu tetap konsisten.
- Angka, rumus akurasi, sumber `count()` agregat, biaya query, serta state
  loading/kosong/error tidak berubah. Tidak ada tren rekaan atau metrik baru.
- Golden Statistik diperbarui. Verifikasi: `dart format` bersih,
  `flutter analyze` tanpa isu, dan seluruh **378 tes** lulus (`flutter test`),
  termasuk tes responsif dan golden Statistik.

## 2026-12-01 — Perangkat v4.5 + area sentuh segmented penuh

- **Riwayat / Validasi:** ekstrak widget reusable `SegmentedTrack<T>`.
  `InkWell` sekarang mengisi seluruh tinggi segmen; tap pada pojok atas/bawah
  memilih opsi, bukan hanya tap tepat pada label. Semantics button/selected,
  animasi thumb, tampilan, dan label 1,3× tetap terjaga.
- **Perangkat:** kartu status hero lebih menonjol (status + Wi-Fi, nama, waktu,
  model/firmware, `BatteryRing` bersama), empat aksi cepat 2×2, kartu Volume
  tersendiri, dan timeline dengan permukaan serasi Beranda. Aksi tetap memakai
  helper/rute yang sama; tidak ada perubahan query, skema, atau perilaku cloud.
- **State/responsif:** skeleton mengikuti layout baru; empty/error dipertahankan;
  catatan offline tampil sekali; konten tablet dibatasi 640 dp. Tidak mengubah
  detail perangkat, autentikasi/onboarding, atau file aset mockup.
- **Tes:** test `SegmentedTrack` memeriksa sudut area sentuh, tap label, semantics,
  lebar/tinggi segmen, dan layar 360×640 @1,3×. Test Perangkat meliputi layout
  360×640 @1,3×, status offline, dan aksi Sinkron/Volume. Golden Perangkat
  diperbarui; Riwayat/Validasi tetap cocok tanpa perubahan golden.
- **Verifikasi:** `dart format` bersih, `flutter analyze` tanpa isu, seluruh
  **378 tes** lulus. `flutter build apk --debug` berhasil. Build Windows belum
  dapat dituntaskan karena `sigap_netra_app.exe` sedang berjalan dan mengunci
  berkas output (`LNK1168`); saya tidak menghentikan proses aplikasi pengguna.

## 2026-12-01 — Alur masuk v4.4 (aurora login, onboarding, lupa kata sandi)

- **Login dirombak** mengikuti mockup owner: latar `SoftAuroraBackdrop`,
  lockup `LogoMark` + nama aplikasi, foto device `AuthDeviceHero` yang dilebur
  ke tema lewat mask gradient, kartu tiga janji produk, field pil putih,
  CTA gradien `GradientPillButton`, kartu error `AuthMessageCard`, tombol
  Google outlined putih, tamu, dan footer daftar/privasi. Fitur, data, dan
  skema tidak berubah.
- **"Ingat saya" bermakna prefill email**, bukan pengatur sesi (Firebase
  Android selalu mempertahankan sesi). Email disimpan hanya setelah login
  berhasil lewat preferensi lokal; email salah tidak diingat.
- **Lupa kata sandi (`/lupa-sandi`) baru dan berfungsi penuh** memakai
  `FirebaseAuth.sendPasswordResetEmail` (Spark-safe, tanpa Cloud Functions):
  domain `SendPasswordResetEmail`, data source + repository, pemetaan error
  khusus (`user-not-found` = belum terdaftar), layar dengan panel sukses dan
  kirim ulang. Tautan dari login membawa email yang sudah diketik.
- **Onboarding 3 halaman (`/onboarding`)** tampil sekali per instalasi sebelum
  login: ilustrasi mockup (dioptimalkan 1280 px JPEG, total < 1 MB), "Lewati",
  dot indicator berlabel screen reader, panah bundar / CTA "Mulai sekarang",
  geser halaman, dan `PopScope` untuk kembali satu halaman. Status disimpan di
  `shared_preferences` (`onboarding_completed`); router memperluas
  `redirectFor` dan memantau provider tanpa membangun ulang `GoRouter`.
- **Aset:** `assets/images/auth/auth_device_hero.jpg` dan tiga
  `assets/images/onboarding/*.jpg` (dari ±6,6 MB mentah menjadi ±343 KB);
  mockup di `assets/ui_refactor/` tetap tidak dibundel dan tidak di-stage.
- **Tes:** unit `SendPasswordResetEmail`; widget login (prefill email + buka
  layar reset), lupa sandi (validasi, sukses, 360×640 @1,3×), onboarding
  (navigasi, lewati/mulai menyimpan pref, semantics, 360×640 @1,3×), dan
  matriks redirect onboarding. Golden baru `forgot_password_light` dan
  `onboarding_light`; `login_light` diregenerasi.
- **Dok:** `docs/ui_spec.md` v4.4 (§3 alur masuk, §5.7, §5.8, inventaris widget,
  aksesibilitas) dan `AGENTS.md` (baris fitur `auth`/`onboarding`).
- **Verifikasi:** `dart format .` bersih, `flutter analyze` tanpa isu, seluruh
  **370 tes** lulus (`flutter test`), dan `flutter build apk --debug` berhasil
  (exit code PowerShell 1 hanya dari peringatan Android x86).

## 2026-11-30 — Validasi v5.1 (kartu dipusatkan, panel tanpa foto ringkas)

- Kartu antrean Validasi kini **dipusatkan horizontal** (`padEnds: true`):
  jarak kiri/kanan sama di ponsel maupun jendela desktop, bukan rata kiri.
  Tepi kartu tetangga tetap mengintip tipis sebagai isyarat geser.
- Panel "Gambar tidak diunggah" / gagal memakai **tinggi ringkas 148 dp**
  (bukan 4:3 foto), sehingga kartu tanpa foto tidak melompong dan metrik
  jarak/waktu tidak terdorong ke bawah lipatan. Foto asli tetap 4:3 dan
  panel tetap tumbuh saat teks 1,3x.
- Tes baru: kartu aktif berpusat horizontal + panel tanpa foto < 240 dp.
  Golden Validasi (`validation_tab_light`, `validation_swipe_light`)
  diregenerasi.
- Verifikasi: `dart format .` bersih, `flutter analyze` tanpa isu, seluruh tes
  lulus, dan `flutter build apk --debug` berhasil.

## 2026-11-30 — Riwayat v4.2 (kartu pembacaan + segmented modern)

- Tab **Riwayat → Daftar** kini menampilkan **satu kartu per pembacaan**
  mengikuti panel Riwayat mockup: kontainer radius 20 putih + hairline,
  thumbnail 56, label `{jenis} — {nilai}`, status validasi sebagai teks
  berwarna, keyakinan/jarak sebagai teks tenang, `No. N · HH.mm`, glyph status
  bulat 32, dan chevron. Titik status menempel di thumbnail dihapus karena
  status sudah dibawa teks + glyph.
- Segmen **Daftar | Statistik** diganti track stadium 48 dp dengan thumb
  meluncur (pola filter Validasi §5.2), bukan `SegmentedButton` bergaris.
- Data & fungsi tidak berubah: filter kategori/status, grup per hari, ringkasan
  harian, geser-hapus + konfirmasi, Muat lagi, ekspor CSV, dan buka detail.
- ARB: string baru `historyRowLabel`. Tes kartu + glyph status diperbarui,
  regresi 360x640 @1,3x ditambah; golden Daftar dan Statistik Riwayat
  diregenerasi.
- Verifikasi: `dart format .` bersih, `flutter analyze` tanpa isu, seluruh tes
  lulus, dan `flutter build apk --debug` berhasil.

## 2026-11-29 — Validasi v5 (UI/UX modern, isi fitur tidak berubah)

- **Progres keluar dari kartu:** subjudul "1 dari N" rata dengan judul di header
  gradient + garis progres 3 dp full-bleed di tepi bawah header (opsional di
  `LargeTitleScaffold`, default null untuk tab lain). Blok teks/bar 6 dp di badan
  dihapus. Subjudul header kini rata kiri dengan judul di semua tab gradient.
- **Filter segmented modern:** track stadium 48 dp, tiga segmen sama lebar,
  ikon + label sebaris, thumb `surface` berbayang meluncur 250 ms ke segmen
  aktif. Label memakai `FittedBox` agar utuh pada teks 1,3x.
- **Satu lembar kartu:** foto 4:3 menyatu dengan panel "Hasil Pembacaan" + catatan
  info di kaki kartu, jadi deskripsi ikut bergeser bersama foto. Carousel
  `PageView.builder` `viewportFraction: 0.94`, `padEnds: false`, kartu dipusatkan
  vertikal dan tepi kartu berikutnya mengintip sebagai isyarat swipe dua arah.
  Hint swipe hanya dibacakan screen reader (`Semantics.hint`).
- **Dock aksi ringkas:** dua pil 52 dp (Cocok filled `ok.solid`, Tidak cocok
  outlined `bad.solid`) + hairline atas; caption tombol dihapus dan catatan info
  dipindah ke kartu. Chrome tetap turun ~230 dp → ~88 dp, area kartu naik dari
  ~214 dp ke ~390 dp. Swipe tetap murni navigasi, penilaian tetap eksplisit.
- **Perbaikan 1,3x:** panel tanpa foto/gagal di `validation_photo.dart` memakai
  4:3 sebagai tinggi minimum dan tumbuh mengikuti konten (sebelumnya meluap
  76 px saat kartu mengecil). String caption tombol yang tidak dipakai dihapus
  dari ARB + generated l10n.
- **Dok & aset:** `docs/ui_spec.md` §5.2 diselaraskan; golden Validasi (2),
  golden header Perangkat/Riwayat (4) diregenerasi.
- **Verifikasi:** `dart format .` bersih, `flutter analyze` tanpa isu, seluruh
  343 tes lulus (`flutter test`), APK debug berhasil dibangun.

## 2026-11-28 — Penyegaran UI Validasi

- Header tab Validasi memakai konfigurasi ringkas yang sama dengan Beranda.
- Filter Gabungan/Uang/Menu-Teks kini tiga segmen selebar sama, ikon dan label
  rata serta state aktif indigo.
- Kartu antrean menjadi carousel `PageView.builder` lazy dengan maksimal 20
  bacaan pending terbaru. Swipe hanya menelusuri bacaan, bukan mengirim validasi;
  keputusan tetap eksplisit lewat tombol Cocok/Tidak cocok.
- Tes Validasi terkait lulus setelah golden diperbarui; `flutter analyze` bersih.
- Verifikasi penuh: `dart format .` bersih, `flutter analyze` tanpa isu,
  seluruh 343 tes lulus (`flutter test`), dan APK debug berhasil dibangun
  (`flutter build apk --debug`).

## 2026-11-28 Perbaikan UI v4 lanjutan — Beranda / Validasi / header tab

- **Polish header & ilustrasi Beranda:** header Beranda diringkas menjadi judul
  "Beranda" + avatar Pengaturan; dekorasi disederhanakan menjadi bidang
  lengkung biru-violet dan satu gelombang lembut di bawah, mendekati mockup
  tanpa tagline/branding berulang atau ornamen berlebihan. Segmen tengah tali
  ilustrasi kacamata diberi aksen biru sebagai perlakuan grafis, bukan klaim
  warna hardware.
- **Verifikasi final polish:** `dart format .` bersih, `flutter analyze` tanpa
  isu, seluruh 343 tes lulus (`flutter test`), dan APK debug berhasil dibangun
  (`build/app/outputs/flutter-apk/app-debug.apk`). Golden lima tab terkait
  berhasil diregenerasi dan diverifikasi.

- **Aset hero resmi:** `assets/images/design_kacamata_beranda.png` menjadi sumber;
  varian crop/transparan `assets/images/design_kacamata_beranda_trim.png`
  dipakai di kartu “Selamat Datang” supaya bidang latar studio menyatu dengan
  gradient. Aset sumber tidak diubah. Proporsi ilustrasi diperbesar dan warna
  kartu/header digeser ke indigo-biru seperti mockup.
- **Header dekoratif:** gelombang putih/lavender, glow radial dan sapuan lengkung
  disesuaikan agar lebih dekat dengan header mockup, sementara identitas dan aksi
  tiap tab tetap benar.
- **Verifikasi aset:** golden Beranda dan tes header lulus setelah regenerasi;
  golden phone/tablet Beranda berhasil diperbarui; analyze dan suite penuh
  dijalankan lagi setelah penyesuaian akhir ini.
- **Perbaikan layout header:** padding vertikal yang sebelumnya diperbesar
  menyebabkan overflow pada panel Riwayat. Dikembalikan ke padding responsif
  semula; tes navigasi/Riwayat serta golden tab Beranda, Validasi, Riwayat,
  Statistik, dan Perangkat lulus.

- **Bug kartu hero Beranda diperbaiki:** gambar tidak lagi memakai lebar minimum
  yang dapat menyisakan ruang teks hampir nol. Row hero menggunakan rasio lebar
  teks/gambar yang responsif; screenshot/golden tidak lagi membungkus teks per
  karakter. Gambar kacamata tetap dekoratif dan tanpa klaim kamera aktif.
- **Beranda:** gradient hero horizontal dan KPI pastel (lavender/mint/peach)
  lebih dekat ke mockup; aktivitas terbaru menjadi baris bersih tanpa kartu
  pembungkus bertumpuk. Data sampel/validasi tetap berasal dari provider nyata.
- **Validasi:** header gradient dan subjudul; antrean tetap dapat difilter/di-swipe.
  Foto 16:9 terpisah dari kartu hasil bacaan; kartu menampilkan label pembacaan,
  confidence (jika tidak ada ditandai "–"), jarak ("–" bila null), dan waktu
  baca—tanpa Live Preview, waktu proses, atau aksi Simpan Hasil. Tombol Cocok /
  Tidak cocok menjadi dua kartu status besar dengan keterangan; catatan info
  menjelaskan validasi. Alur simpan/undo tetap sama.
- **Header root tab:** Riwayat dan Perangkat kini memakai gradient panel tetap
  yang sama; subtitle Riwayat tetap menunjukkan jumlah sampel yang termuat.
  Pengaturan tetap melalui avatar, tanpa bell.
- **Verifikasi:** analyze bersih; semua 343 tes widget/domain lulus setelah
  pembaruan UI. Golden Beranda, Validasi, Riwayat, Statistik, dan Perangkat
  diregenerasi.
- **Riwayat:** tab Daftar/Statistik dipertahankan agar fitur lengkap; kedua panel
  kini berbagi area isi terbatas dan bergulir dengan header/filter tetap.
  Pagination daftar/statistik tetap utuh. Golden Riwayat/Statistik diperbarui.
- **Verifikasi terbaru:** `dart format .` dan `flutter analyze` bersih; seluruh
  343 tes lulus (`flutter test`); APK debug berhasil dibuat
  (`build/app/outputs/flutter-apk/app-debug.apk`). Tes cakupan penuh selesai
  setelah assertion Riwayat diperbarui untuk konten yang dapat digulir.
- **Batas pekerjaan:** tidak mengubah rules/protokol/schema/perilaku produk;
  belum ada commit/push.

## 2026-11-28 Batch UI v4 (6A) — Beranda ~90% mirror mockup

Owner meminta tema/layout/style/dekorasi mengikuti mockup ~90% dan secara
eksplisit melonggarkan `ui_spec.md`/`PRD.md` untuk refactor ini. **Fitur dan isi
data tetap sama**; schema, rules, indexes, protokol/perangkat, dan paket tidak
berubah. Semua string tetap Bahasa Indonesia via `app_id.arb`.

- **Aset.** `hero_glasses.png` di-crop dari mockup yang dikirim owner
  (Pillow lokal) → `assets/images/`, `pubspec.yaml`, dan `kHeroGlassesAsset`.
  Screenshot mockup utuh tidak ikut masuk repo. Hero hanya dekoratif
  (`ExcludeSemantics`), bukan bukti kamera aktif.
- **Header v4.** `GradientHeader` (ungu `#4534D8 → #6C5DF0` + dua pita gelombang
  + busur lensa) dipasang lewat opsi baru `LargeTitleScaffold`
  (`gradientHeader`, `headerTitle`, `tagline`; default false). Brand SIGAP-NETRA
  + tagline, avatar Pengaturan **tanpa bell**. Judul dibungkus
  `FittedBox(scaleDown)` setelah ditemukan overflow 188 dp di 360 @1,3×.
- **Komposisi Beranda.** Kartu status ringkas (Status/Baterai/Terakhir aktif) →
  dua aksi cepat → hero "Selamat datang" + kacamata → 3 KPI
  (Total/Kecocokan/Menunggu) → aktivitas → detail pendukung (tile + tren 7 hari).
  `Sinkronkan sekarang`/`QR Wi-Fi` tetap berfungsi; grid KPI dibungkus
  `IntrinsicHeight` agar tidak overflow pada `Column` bertinggi tak terbatas.
- **Kejujuran data.** Tidak mengambil `Live Preview`, `Waktu Proses`, delta
  `+12%/-1%`, `Simpan Hasil`, atau ikon scan dari mockup. "Total" diberi caption
  "dari sampel terbaru" (maks. 100 pembacaan yang dimuat), bukan total server.
  Ring akurasi besar dihapus dari Beranda; golden test disesuaikan.
- **Verifikasi.** `dart format .` bersih (230 file); `flutter analyze`
  **No issues found!**; `flutter test` **351 lulus**; golden ponsel & tablet
  diinspeksi manual; `flutter build apk --debug` sukses. Belum ada commit/push.
- **Berikutnya.** 6B Validasi ~90% mirror mockup → 6C Riwayat/Statistik → 6D
  Perangkat/Pengaturan & tablet → 6E aksesibilitas.

## 2026-11-27 Batch UI v3.2 (5A2) — tema mockup, Beranda lebih kaya

Persetujuan owner: tema/warna mengikuti mockup, gradient diperbolehkan, dan
dekorasi sengaja **divariasikan** (tidak disalin 1:1). Fitur, data, skema,
rules, indexes, kode perangkat, paket, dan 4 tab **tidak berubah**. Semua string
tetap Bahasa Indonesia via `app_id.arb`.

- **Warna & gradient.** `BrandColors.background` `#F6F6FB` → **`#F3F1FC`**;
  token `welcomeGradientStart/End` (`#EDE9FF → #FAF8FF`). Hero Beranda
  memakai gradient lembut `primaryContainer → surfaceContainerLowest`.
- **Dekorasi.** `ApertureBackdrop` kini tiga busur berbeda sudut/tebal, tujuh
  titik blade Amber, titik fokus, sapuan radial, dan busur tandingan kiri bawah.
  Regresi ditemukan dan diperbaiki: `Color.withValues` **mengganti** alpha
  (bukan mengalikan), sehingga sapuan awalnya 0.9 dan menggelap kartu — kini
  memakai `color.a * 0.9`.
- **Beranda.** Banner salam baru di atas hero: "SIGAP-NETRA / Selamat datang /
  Pantau perangkat pendamping Anda" + lensa mini dekoratif. Judul halaman di
  app bar tetap "Beranda". Badge ikon KPI diperbesar jadi 40 dp bernada.
  `TrendSparkline` dirampingkan (lebar maks 22 dp, ujung 6 dp) + garis dasar.
  Angka tren tetap dari sampel 100 pembacaan terbaru dengan caption jujur.
- **Dokumentasi & test.** `ui_spec.md` naik ke v3.2 (latar, gradient, motif,
  komposisi Beranda bernomor ulang); backlog mencatat 5A2 selesai. Test widget
  asersi salam ditambahkan; **semua golden diregen** karena perubahan latar.
- **Verifikasi.** `dart format .` bersih; `flutter analyze` **No issues found!**;
  `flutter test` **351 lulus**; golden ponsel/tablet Beranda diinspeksi manual.
  Belum ada commit/push.
- **Berikutnya.** 5B dek validasi horizontal → 5C Riwayat/Statistik → 5D
  Perangkat/Pengaturan & tablet → 5E aksesibilitas.

## 2026-11-27 Batch UI v3.1 (5A) — fondasi visual + Beranda

Penyegaran tampilan agar tidak terasa polos, tetap setia pada identitas v3
"Lensa". **Tidak ada perubahan** schema Firestore, rules, indexes, protokol/
kode perangkat, perilaku data, daftar tab, atau paket baru. Mockup hanya
dipakai sebagai acuan komposisi; tidak ada fitur palsu (uptime/IP/processing
time/"Tarik Rekaman"/pemilih tema bahasa).

- **Token & widget bersama baru.** `DesignTokens`: `softShadow` (Netra Indigo
  6%, blur 24, offset 8 — hanya untuk ringkasan), `apertureOpacity`,
  `trendHeight`, `staggerStep`. Widget baru: `ApertureBackdrop` (motif bukaan
  lensa dekoratif), `StatusAura` (denyut status; statis pada reduced motion),
  `AnimatedNumber`, `StaggeredIn`, `TrendSparkline`. `BentoTile` memakai
  `surfaceContainerLowest` + soft shadow; `SectionCard` mendapat opsi
  `elevated` untuk kartu tren. Kartu seksi/daftar tetap hairline tanpa shadow.
- **Beranda.** Hero dengan motif lensa + aura avatar + strip tiga stat
  berlabel **Status / Baterai / Terakhir aktif**; KPI menunggu beranimasi;
  kartu **Aktivitas 7 hari** (total + sparkline); aktivitas terbaru kini satu
  `SectionCard` berisi lima baris dengan thumbnail kategori bernada dan chip
  status berikon. Masuk bertahap (`StaggeredIn`) tanpa mengubah data.
- **Bahasa & kejujuran.** "Sinkron terakhir" diganti **"Terakhir aktif"** karena
  nilai berasal dari heartbeat `lastSeen`, bukan bukti sinkronisasi cloud.
  Tren 7 hari dihitung dari maksimal 100 pembacaan yang sudah dimuat Beranda
  dan caption menyebut ukuran sampel ("Dari N pembacaan terbaru") — tidak
  mengklaim total server.
- **Tablet/landscape.** Konten Beranda dibatasi `maxContentWidth` (640) dan
  dipusatkan; golden tablet 800×1280 ditambahkan.
- **Aksesibilitas/regresi.** `ApertureBackdrop` di-`ExcludeSemantics`;
  `TrendSparkline` satu label semantik; reduced motion mematikan tween.
  Chip status ikonnya dilewat saat text scale > 1,15× agar label "Tidak cocok"
  tetap utuh di 360 dp (mencegah overflow 13 px). Semua state loading/empty/
  error tetap memakai jalur lama.
- **Dokumentasi & test.** `docs/ui_spec.md` naik ke v3.1 (elevasi, gerak,
  komposisi Beranda, inventaris widget); `docs/ui_refinement_backlog.md`
  mencatat Batch 5A selesai dan 5B–5E terbuka; semua string baru lewat
  `app_id.arb` + `flutter gen-l10n`. Test widget tren/sampel dan golden tablet
  ditambahkan.
- **Verifikasi.** `dart format .` bersih (229 file, 0 berubah);
  `flutter analyze` **No issues found!**; `flutter test` **351 lulus** (dari
  349; +2); `flutter build apk --debug` sukses
  (`build/app/outputs/flutter-apk/app-debug.apk`). Golden
  `home_tab_light.png` dan `home_tablet_light.png` diinspeksi manual. Rules
  200 KB tetap belum dideploy (aksi owner). Belum ada commit/push.
- **Berikutnya.** Batch 5B: dek validasi horizontal (swipe Cocok/Tidak cocok,
  tap kartu samping untuk fokus, kartu selesai tetap terlihat + Urungkan),
  lalu 5C Riwayat/Statistik, 5D tablet tab lain, dan 5E aksesibilitas.

## 2026-10-26 Notifikasi pembacaan — Fase 1 lokal, tanpa Blaze

Notifikasi OS untuk pembacaan uang/teks baru. Architektur yang disetujui owner adalah **Fase 1**: `flutter_local_notifications` + stream Firestore yang sudah ada, tanpa FCM, Cloud Functions, atau layanan berbayar. Notifikasi berjalan selama proses aplikasi masih aktif; menjamin notifikasi saat aplikasi ditutup tetap butuh foreground service Android atau FCM + Blaze/relay (belum dipilih).

- **Fitur baru `notifications`.** Domain murni: `NotificationGateway`, `NewDetectionTracker` (emisi pertama hanya primes, bukan backlog), `selectNotifiableDetections` (umur maksimum 10 menit, maksimum 3 notifikasi per emisi, urut terbaru), dan `notificationIdFor` (FNV-1a 31-bit). Data layer membungkus `flutter_local_notifications`; presentation menyusun judul/isi dan koordinator akar.
- **Privasi notifikasi.** Uang menampilkan nominal berformat `Rp …`; teks hanya "Teks terdeteksi oleh …" dan **tidak pernah** memuat `ocrText`, label, atau thumbnail. Nama kanal dan seluruh teks berasal dari `app_id.arb`.
- **Anti-banjir & kuota.** Hanya perangkat utama yang dipantau; query memakai `limit: 100` yang sama dengan Beranda agar Riverpod memakai subscription Firestore yang sama. ID yang sudah dikenal tidak dinotifikasikan ulang saat status validasi berubah; pembacaan lama yang baru tersinkron diabaikan.
- **Pengaturan.** Seksi **Notifikasi** baru dengan saklar **Notifikasi pembacaan** default **mati**. Menyalakannya meminta izin OS (Android 13+); bila ditolak, saklar tetap mati dan snackbar mengarahkan ke pengaturan sistem. Catatan UI jujur: berjalan selama aplikasi aktif, tanpa server push.
- **Android/iOS.** Tambah `flutter_local_notifications` 20.1.0, core library desugaring 2.1.4, `POST_NOTIFICATIONS`, ikon notifikasi monokrom `ic_stat_sigap_netra.xml`, dan delegate `UNUserNotificationCenter` di `AppDelegate.swift`. Tidak ada izin alarm/foreground service karena belum dibutuhkan.
- **Wiring.** `notificationGatewayProvider` di-override di `main.dart`; `DetectionNotificationCoordinator` dipasang di `builder` `MaterialApp.router` agar hidup lintas tab. Kegagalan plugin ditelan dengan sengaja: notifikasi pelengkap tidak boleh menjatuhkan aplikasi.
- **Verifikasi.** `dart format .` bersih (224 file); `flutter analyze` No issues; `flutter test` **349 lulus** (dari 324; +25 test notifikasi/pengaturan); golden Pengaturan diperbarui dan diperiksa (seksi Notifikasi tampil utuh, tanpa overflow); `flutter build apk --debug` sukses. Tanpa perubahan schema/rules/indexes/kode device/perilaku data. Rules 200 KB tetap belum dideploy (aksi owner).
- **Berikutnya.** Bila notifikasi harus tetap masuk saat aplikasi ditutup: pilih foreground service Android (notifikasi permanen, baterai) atau FCM + Blaze/relay. Batch 4B/4C, U6, dan U7 tetap terbuka.

## 2026-10-26 Batch 4A — Bersih-bersih l10n, rute, dan sinkron dokumen

Batch pertama dari Batch 4 (backlog UI). Fokusnya menutup utang yang tidak terlihat di layar: kunci terjemahan mati, token/komentar basi, path rute mentah, dependency tak terpakai, dan dokumen yang sudah menyimpang dari kode.

- **l10n.** 62 kunci non-`@` tanpa referensi di `lib/` + `test/` dihapus dari `app_id.arb` dan generated l10n (444 → 382 entri; 344 kunci + 38 metadata). Audit memakai pencarian prefiks `l10n.` **dan** nama getter telanjang, karena `failure_message.dart` memakai `switch` getter langsung — lima kunci login (`loginWrongPassword`, `loginTooManyAttempts`, `loginAccountDisabled`, `loginEmailInUse`, `loginWeakPassword`) tetap dipertahankan.
- **Token & komentar.** `DesignTokens.radiusBottomNav` dihapus (nol referensi); komentar `radiusPill` yang menunjuk konstanta tidak ada diganti dengan penjelasan `StadiumBorder`.
- **Rute.** `ConnectionLogsPath` kini menerima `deviceId` opsional dan membangun `/pengaturan/koneksi/:deviceId`; `device_detail_screen.dart` tidak lagi memakai path mentah. Dua test baru mengunci path dengan dan tanpa `deviceId`.
- **Dependency.** `cupertino_icons` dihapus (tidak dipakai); `mocktail` dan `firebase_auth_mocks` dipertahankan karena tercantum di `AGENTS.md` sebagai dev dependency yang diharapkan. `pubspec.lock` ikut menyesuaikan.
- **Dokumentasi.** README menyebut 29 test rules (bukan 25); `docs/firestore_schema.md` naik ke v0.4 selaras rules v0.4; `docs/ui_spec.md` §6 memakai nama class nyata (`EmptyView`, `LoadingView`, `ErrorView`, `Skeleton`/`SkeletonList`, `FilterChipRow`, `BatteryRing`, dst.) dan mencatat grup harian/tumpukan geser/Urungkan sebagai implementasi privat layar; komentar thumbnail demo di `pubspec.yaml` menjadi 200 KB; status `docs/ui_refinement_backlog.md` menjadi 26 Okt 2026 dengan Batch 4A selesai.
- **Sengaja dipertahankan.** `OfflineBanner` dan tiga kunci l10n-nya tetap ada karena merupakan implementasi yang ditunggu U7 (`isFromCache`), bukan kode mati yang dibuang.
- **Verifikasi.** `dart format .` bersih (210 file); `flutter analyze` No issues; `flutter test` **324 lulus** (dari 322; +2 test rute); golden tidak berubah; `flutter build apk --debug` sukses (`build/app/outputs/flutter-apk/app-debug.apk`). Tanpa perubahan schema/rules/indexes/kode device/perilaku data. Rules 200 KB tetap belum dideploy (aksi owner).
- **Berikutnya.** Batch 4B (tablet/landscape), 4C (navigasi layar anak — butuh keputusan produk), U6 (aksesibilitas), U7 (banner cache), lalu rencana notifikasi pembacaan ke ponsel (butuh keputusan paket/izin).

## 2026-10-23 Selaraskan batas thumbnail 200 KB

- Berdasarkan persetujuan owner, batas maksimum JPEG dinaikkan dari 60.000 menjadi 200.000 byte; panjang Base64 maksimum menjadi 273.000 karakter. Batas berlaku di konstanta/model Flutter, Firestore Rules, dan dokumentasi PRD/skema/protokol/UI.
- Flutter sebelumnya mengubah media yang lebih besar dari 60 KB menjadi `null`, sehingga thumbnail yang diizinkan Rules dapat tampil seolah-olah tidak diunggah. Tambah tes penerimaan tepat 200 KB; tes emulator memverifikasi batas maksimum dan penolakan di atasnya.
- **Risiko kuota:** 200 KB adalah batas, bukan target. Pada asumsi 300 gambar/hari selama 30 hari, ukuran maksimum teoretis sekitar 1,8 GB (melampaui penyimpanan Spark 1 GiB); pantau ukuran aktual dan retensi.
- **Verifikasi.** Test media lulus; Firebase Rules emulator **29/29 lulus**; `flutter analyze` bersih; `flutter test` **322 lulus**. Golden Pengaturan diperbarui karena teks persetujuan kini menyebut batas 200 KB.
- **Operasional.** Rules belum dideploy. Jangan unggah firmware 200 KB ke produksi sampai Rules versi baru dideploy dan aplikasi dengan batas baru tersedia.

## 2026-10-23 Login lebih ringkas

- Menghapus sapaan "Selamat datang kembali" yang terasa generik; hero brand tetap menjadi pengenal layar masuk.
- Merapatkan jarak antara blok mode simulasi dan field email, menghapus kunci l10n yang tidak lagi dipakai, serta memperbarui regresi dan golden login.
- **Verifikasi.** `dart format` bersih; golden login diperbarui; test login lulus; `flutter analyze` bersih; `flutter test` **321 lulus**.

## 2026-10-22 Koneksi live MaixCAM — query perangkat, rules, dan retry

Aplikasi kini membaca data asli dari `devices/sigap-maixcam-01`; tidak ada lagi error `PERMISSION_DENIED` di Beranda/Perangkat setelah rules baru dideploy.

- **Akar masalah.** Query Beranda `where('members.<uid>', isNull: false)` dievaluasi terhadap aturan `devices/{deviceId}` yang memanggil `get()` dengan `deviceId` wildcard. Emulator menolaknya dengan `Null value error ... for 'list'`; produksi menerjemahkannya menjadi `Missing or insufficient permissions`. Keanggotaan perangkat sendiri sudah benar.
- **Rules.** `devices/{deviceId}` sekarang memakai `isMemberOfResource()` (`resource.data.members[request.auth.uid] != null`), setara untuk read dokumen tunggal, bisa dievaluasi untuk query list, dan tidak menambah biaya `get()`. Subkoleksi tetap memakai `isMember(deviceId)` karena parent path-nya terikat. Regresi ditutup test list query untuk `devices`, `detections`, `events`, dan `commands`.
- **Error & retry.** `mapFirebaseStreamErrors`/`mapFirebaseFutureErrors` memetakan error Firebase dari stream dan operasi satu kali menjadi `AppFailure` di seluruh data source Firestore. Tombol Coba lagi di Beranda, Perangkat, dan Detail perangkat sekarang meng-invalidate provider stream mentah (`rawDevicesProvider`/`rawDeviceProvider`), bukan hanya provider turunan.
- **Verifikasi.** Firebase emulator **29/29 lulus**; rules dideploy ke `sigap-netra`; `flutter analyze` bersih; `flutter test` **321 lulus**. APK debug dipasang ulang di A15 tanpa menghapus sesi. Logcat setelah restart tidak memuat `PERMISSION_DENIED`. Widget tree runtime (VM service) menampilkan **Kacamata Cerdas 01**, Sinkron terakhir 21.03, bacaan asli Rp 20.000/Rp 1.000 dengan jarak 18/21/207 cm, dan 9 validasi menunggu — bukan data simulasi.
- **Catatan.** Sesi aplikasi saat verifikasi masih memakai akun perangkat; monitoring dan validasi berjalan, tetapi kontrol jarak jauh tetap memerlukan akun owner karena rules menolak `commands` dari UID device. Tanpa perubahan schema, indeks, paket, atau kode perangkat. Belum ada commit/push.

## 2026-10-21 Batch 3 — Alur masuk, QR, sheet, dan gestur

Batch ketiga menutup kasus layar pendek dan teks besar yang masih memotong CTA atau petunjuk. Fokusnya aksesibilitas alur masuk, QR provisioning, sheet konfirmasi, gestur Validasi, state kosong/error, dan batas bawah Pengaturan di Android edge-to-edge.

- **Layar masuk.** Hero ringkas aktif saat tinggi < 900 dp atau text scale > 1,15×; seluruh hero, form, CTA, tautan daftar, dan catatan privasi berada dalam satu `SingleChildScrollView` dengan padding bawah 32 dp di dalam `SafeArea`. Footer memakai `Wrap`, jadi "Belum punya akun? / Daftar" tetap utuh di 360 dp @1,3×. Test 360×640 dan 390×844 @1,3× memastikan CTA + Daftar dapat dicapai tanpa terpotong; golden login diperbarui.
- **QR provisioning.** `Stepper` Material diganti header langkah kustom 3 langkah dengan penanda 1-2-3, garis progres, label tetap terlihat, langkah aktif disorot, dan langkah selesai dapat diketuk. Hanya isi langkah aktif yang dibangun dalam `AnimatedSwitcher`; panel scrollable, intro QR, dan scroll-to-top saat pindah langkah. Urutan langkah, nama field, dan payload `WIFI:T:WPA;S:<ssid>;P:<sandi>;;` tidak berubah. Kunci l10n `provisioningStepProgress` ditambahkan.
- **ConfirmSheet / ConsentSheet.** Satu kerangka bersama: isi (ikon, judul, pesan) scrollable, tinggi maksimal 85% layar, baris aksi tetap di bawah dalam `SafeArea`, fokus awal pada Batal. Teks panjang pada 360×640 @1,3× tidak lagi mendorong tombol keluar layar.
- **Validasi.** Label "Tidak cocok"/"Cocok" kini pil mengambang di atas kartu selama geseran; latar status hanya ikon. Label tidak tertutup kartu pada geseran awal dan tetap terbaca di viewport ponsel. Golden petunjuk geser diperbarui.
- **State kosong/error.** `EmptyView`/`ErrorView` diuji langsung pada 360×640 @1,3× dengan CTA yang dapat digulir dan disentuh. Validasi, Riwayat, dan Perangkat mendapat cakupan state tanpa perangkat/error pada ukuran yang sama; tidak ada CTA tersembunyi di bawah lipatan tanpa jalur gulir.
- **Pengaturan / navigation bar.** Body dibungkus `SafeArea` bawah + padding minimum 16 dp, di atas padding gulir 24 dp. Baris **Tentang / versi** tidak lagi tertutup navigation bar Android edge-to-edge dan masih punya ruang gulir; diuji pada 360×800 @1,3× dengan inset 48 dp.
- **Test & golden.** Test baru/diperluas untuk login, QR, sheet, Validasi, Pengaturan, `EmptyView`/`ErrorView`, state Perangkat, dan state tanpa perangkat Riwayat. Dua golden diperbarui dan diinspeksi: `login_light.png` dan `validation_swipe_light.png`.
- **Verifikasi.** `dart format .` bersih (209 file); `flutter analyze` No issues; `flutter test` **314 lulus**.
- **Catatan.** Tanpa paket baru dan tanpa perubahan schema/rules/kode perangkat/perilaku data. Batch 4 dan U6 tetap ditunda.

## 2026-10-21 Batch 2 — Satu bahasa header seksi & kartu

Batch kedua poles UI/UX menyatukan bahasa visual layar pengaturan, detail perangkat, dan kontrol jarak jauh. Fokusnya bukan sekadar merapikan jarak, tetapi menghapus header privat dan tumpukan `ListTile` telanjang agar tiga layar terasa berasal dari produk yang sama.

- **Primitif bersama.** `SectionHeader` dipindah dari `bento_tile.dart` ke `lib/core/widgets/section_header.dart` dengan varian halaman/`inset`, aksi kanan opsional, dan `dense`. Header privat `_SectionTitle` di Pengaturan dan panel Statistik serta `_SectionLabel` di Detail perangkat dihapus. `SectionCard` (kartu tonal + hairline, divider inset opsional) dan `ActionTile` (baris aksi 40 dp, judul/keterangan, chevron atau kunci) ditambahkan sebagai primitif Batch 2.
- **Pengaturan.** Header akun tetap hero `primaryContainer`; Privasi dan data, Lanjutan, serta Tentang menjadi tiga kartu seksi. Teks penjelas panjang (thumbnail, retensi, mode pengembang) pindah ke lebar penuh di bawah saklar, bukan subtitle yang terhimpit switch. Sumber data tetap melaporkan hasil resolusi, bukan niat toggle. Masih terang-saja, tanpa pemilih tema.
- **Detail perangkat.** Hero + tiga kartu: Informasi perangkat (model, firmware, Wi-Fi, baterai, jumlah boot), Privasi dan data (status thumbnail + catatan read-only), dan Aksi. QR/Kontrol/Log kini `ActionTile`, bukan chip mengambang.
- **Kontrol jarak jauh.** Kartu **Aksi cepat** berisi lima `ActionTile` dan kartu **Riwayat perintah** berisi `CommandTile.embedded`. Status pindah ke baris judul; waktu/hasil memakai lebar penuh agar tidak terpotong di 360 dp. Tanpa perangkat: notice jelas, tombol Buka Perangkat, dan semua aksi nonaktif dengan ikon kunci serta alasan.
- **Beranda.** Strip hero memakai `RelativeTime.timeOnly` (`22.15`) sehingga tidak lagi memotong tanggal di 390 dp; tanggal lengkap tetap di Bento. Stat strip diberi label semantik.
- **l10n & teks.** Kunci Batch 2 ditambahkan, termasuk `deviceLogActionTitle`; keterangan aksi Kontrol dipendekkan agar terbaca penuh pada 360×800 @1,3×.
- **Test & golden.** +11 test (dari 289): golden Pengaturan/Detail perangkat/Kontrol, test widget Detail perangkat, keadaan tanpa perangkat, 360×800 @1,3× untuk tiga layar, dan test `RelativeTime.timeOnly/timeAndDate`. Golden Beranda diperbarui untuk jam saja dan golden Statistik untuk header 16/SemiBold. Seluruh golden diinspeksi manual.
- **Verifikasi.** `dart format .` bersih (206 file, 0 berubah); `flutter analyze` No issues; `flutter test` **300 lulus**.
- **Catatan.** Tanpa paket baru dan tanpa perubahan schema/rules/protokol perangkat/perilaku data. Batch 3 (layar masuk, QR, sheet, gestur) menjadi fokus berikutnya.

## 2026-10-20 Koreksi header — kembali ke app bar rapat

Review produk menemukan header tab akar terlalu turun: Batch 1 sempat memakai large-title 28/Bold dan menaruh deret aksi di baris terpisah di atas judul. Akibatnya judul berada jauh di bawah tepi atas dan konten ikut terdorong.

- **Kembali ke pola sebelumnya.** `LargeTitleScaffold` sekarang memakai `SliverAppBar` rapat: judul 18/SemiBold sebaris dengan aksi (pil simulasi/refresh/menu/avatar) di app bar paling atas, pinned saat scroll.
- **Subjudul di bawah app bar.** Nama perangkat / progres validasi / jumlah riwayat memakai 14/Regular, berada tepat di bawah toolbar dan ikut tergulir — bukan bagian dari header besar.
- **Large-title dihapus.** Varian judul 28→18, titik amber, hairline, dan `SliverPersistentHeader` kustom dibuang agar layout tidak turun lagi.
- **Test & golden.** Test header diubah menjadi kontrak app bar rapat (judul/aksi sebaris, judul di atas, tetap menempel saat scroll, 360×800 @1,3×). Golden Beranda, Riwayat, Statistik, Validasi, dan Perangkat diregenerasi serta diinspeksi.
- **Verifikasi.** `dart format .` bersih; `flutter analyze` No issues; `flutter test` **289 lulus**.

## 2026-10-20 Batch 1 — Fondasi app bar, avatar Pengaturan, tipografi nyata

Batch pertama poles UI/UX setelah audit. Fokusnya fondasi yang dipakai semua tab: hierarki judul, satu pintu Pengaturan, dan golden yang benar-benar menampilkan font/ikon aplikasi — bukan kotak Ahem.

- **Header tab akar.** Percobaan large-title 28/Bold menyusut dibatalkan setelah review; header akhir adalah app bar rapat yang sudah ada sebelumnya (lihat entri koreksi di atas).
- **Avatar Pengaturan.** `SettingsAvatarButton` menggantikan gear: inisial nama/email (atau ikon orang), lencana gear 14 dp, target sentuh 48 dp, tooltip "Buka pengaturan". Dipasang di Beranda, Validasi, Riwayat, dan Perangkat. `settings_gear_button.dart` dihapus.
- **Hierarki judul.** `AppBarTheme.titleTextStyle` layar anak menjadi 18/SemiBold. Plus Jakarta Sans kini diterapkan ke seluruh peran `TextTheme` (sebelumnya `bodySmall` dkk. jatuh ke fallback), tombol, chip, dan label navigation bar.
- **Golden jujur.** Helper `test/helpers/app_fonts.dart` memuat empat berkas Plus Jakarta Sans + Material Icons dari SDK, sehingga golden 390×844 menampilkan teks/ikon nyata. Golden ponsel dibuat untuk Beranda, Riwayat, Validasi (termasuk geser), Perangkat, dan layar masuk.
- **Golden deterministik.** `nowProvider` (`lib/core/time/now_provider.dart`) menjadi sumber waktu tampilan; default produksi tetap `DateTime.now`. Golden meng-override-nya dengan `goldenNow` (20 Okt 2026 22.15), dan `FakeAppGraph`/`DemoDeviceRepository` menerima waktu tetap yang sama untuk data demo. Tick sumbu Y teratas grafik Statistik yang sebelumnya terpotong (tampak seperti "~") kini dimulai dari tepi atas.
- **Test.** 4 test header (judul/aksi sebaris, tetap menempel, tanpa subjudul, 360×800 @1,3×), 3 test kontrak tema (judul anak + font semua peran + tombol/chip/nav), test 360×800 @1,3× untuk empat tab + avatar, dan golden ponsel. Total **289 lulus**.
- **Verifikasi.** `dart format .` bersih; `flutter analyze` No issues; `flutter test` **289 lulus**. Golden dijalankan ulang setelah jeda >1 menit untuk membuktikan tidak ada drift waktu.
- **Catatan.** Tanpa paket baru, tanpa perubahan schema/rules/protokol perangkat/perilaku data. Backlog Batch 2–4 + U6 ada di `docs/ui_refinement_backlog.md`. Ditunda: tautan daftar layar masuk 390×844, `Stepper` QR, sheet panjang, label geser Validasi yang terpotong, navigasi layar anak, tablet, dan tanggal strip hero yang terpotong ("22.15 · 2...").

## 2026-10-20 U4 — Sumber data jujur + penanda mode simulasi

Batch ini menutup kontradiksi yang bisa menyesatkan: `main.dart` memakai `developer_mode ?? true` sementara toggle Pengaturan memakai `?? false`, sehingga instalasi baru menampilkan data demo sambil Pengaturan menulis "Firebase". Sekarang sumber data adalah **hasil resolusi**, bukan niat toggle, dan UI menandainya secara permanen.

- **Satu kebenaran sumber data.** `DataSourceSelection` + `SimulationReason` (`developerMode` / `firebaseUnavailable`) di domain settings. `resolveDataSource` mengembalikan selection lengkap dengan alasan; default `developer_mode` kini `false` di `main` dan controller. Firebase hanya dipakai bila toggle mati **dan** init berhasil; kegagalan tetap jatuh ke simulasi, tetapi dengan alasan yang bisa dibaca pengguna.
- **Provider app-wide.** `dataSourceSelectionProvider` di-override sekali di `main.dart`, lalu dibaca UI. Default `firebase` hanya untuk widget test/preview; build produksi selalu meng-override. UI tidak pernah menyimpulkan mode dari preferensi.
- **Pil `SIMULASI`.** `SimulationBadge` tampil di deret aksi app bar **Beranda, Validasi, Riwayat, Perangkat** (sebelum gear): stadium tone `warn`, ikon `science_rounded`, huruf kecil tebal ber-tracking, satu label semantik utuh. Saat data live ukurannya nol, jadi app bar dan golden tidak bergeser. Test 360 dp memastikan pil + gear + menu Riwayat tetap muat.
- **Layar masuk jujur.** `SimulationNotice` di bawah hero menjelaskan data demo, tidak ada koneksi cloud, akun apa pun hanya tersimpan di perangkat, plus alasan aktifnya — sebelum pengguna memasukkan kredensial.
- **Pengaturan tidak lagi berbohong.** Baris **Sumber data** membaca `dataSourceSelectionProvider` dan menyebut alasannya ("Simulasi — mode pengembang aktif." / "Simulasi — Firebase belum tersedia pada build ini." / "Firebase — data tersinkron ke cloud."), bukan menyimpulkan dari nilai toggle.
- **Test.** +15 (dari 262): 6 aturan `resolveDataSource` (termasuk prioritas mode pengembang), 4 `simulation_badge_test` (live nol ukuran, dua alasan, semantik), 2 sumber data Pengaturan, 1 notice login, 6 penanda di tab + batas 360 dp. Golden tab/layar masuk **tidak berubah** karena default test adalah data live.
- **Verifikasi.** `dart format .` bersih (193 file, 0 berubah); `flutter analyze` No issues; `flutter test` **277 lulus**.
- **Catatan.** Tanpa paket baru, tanpa perubahan schema/rules/device. **Ditunda:** kesegaran data `isFromCache` (butuh threading metadata lewat data layer; `OfflineBanner` masih kode mati) dan temuan U5 bahwa `PhotoViewerScreen` dibuka lewat branch navigator sehingga bottom nav tetap terlihat di layar "penuh" — jangan dipindah ke root tanpa menguji ulang Hero. Berikutnya: audit U5 pada 360–390 dp + text scale 1,3×.

## 2026-10-20 U2 — Motion terarah dan hormati preferensi sistem

- **Fade-through tab yang menjaga state.** `FadeThroughBranchContainer` menganimasikan keluar/masuk hanya cabang navigator lama dan baru (250 ms), menjaga stack tiap tab, dan menonaktifkan input, ticker, serta semantik untuk cabang tak aktif. Saat animasi berkurang, pergantian langsung tanpa fade.
- **Kebijakan gerak terpusat.** `MotionPolicy` membaca `MediaQuery.disableAnimations`; `NavigationBar` memakai durasi sesuai preferensi sistem. Lens Ring fokus dan skeleton shimmer berhenti/menjadi statis ketika diminta, lalu pulih bila preferensi berubah.
- **Penampil foto.** Transisi layar, zoom programatik, dan petunjuk zoom memakai durasi/kurva token; zoom langsung bila gerak dikurangi. Interaksi pinch/pan dan hasil zoom tetap sama.
- **Test.** Ditambahkan test transisi cabang (incoming/outgoing) dan reduced motion; seluruh test aplikasi lulus.
- **Verifikasi.** `dart format` bersih; `flutter analyze` No issues; `flutter test` **262 lulus**.
- **Catatan.** Tanpa paket baru, perubahan schema/rules/device, maupun perubahan fungsi produk. Urutan poles selanjutnya: U4 strip simulasi → U5 audit 360–390 dp → U6 aksesibilitas.

## 2026-10-20 U3 — Zoom foto layar penuh (Validasi + detail Riwayat)

Foto hasil bacaan kini bisa diperiksa lebih dekat tanpa paket pihak ketiga. Penampil baru memakai `InteractiveViewer` bawaan Flutter, jadi tidak ada unduhan tambahan dan bytes tetap berasal dari `thumbnailProvider` yang sudah ada.

- **`PhotoViewerScreen`** (`lib/core/widgets/photo_viewer.dart`): latar `scrim`, foto `BoxFit.contain` dengan Hero dari foto asal, pinch/geser (`minScale` 1, `maxScale` 5), ketuk dua kali beranimasi ke 2,5× di titik ketukan, tombol reset saat diperbesar, tombol tutup 48 dp, dan `SystemUiOverlayStyle.light` selama layar gelap. Petunjuk "Cubit atau ketuk dua kali untuk memperbesar" memudar saat zoom agar tidak menutupi foto.
- **`PhotoZoomButton`**: area sentuh 48 dp dengan visual lingkaran 36 dp di sudut foto, dipakai di kartu Validasi dan detail Riwayat. Di Validasi, ketuk foto tetap membuka detail (alur lama); tombol zoom membuka penampil langsung tanpa meninggalkan antrean. Di detail, ketuk foto besar atau tombol zoom sama-sama membuka penampil.
- **Semantik foto Validasi**: parameter `semanticsLabel` yang sebelumnya tidak terpakai kini dipasang pada `Image.memory`; label detail memakai `detection.displayLabel`, bukan teks generik.
- **l10n**: 4 kunci baru (`photoViewerZoom`, `photoViewerClose`, `photoViewerReset`, `photoViewerHint`).
- **Test**: +6 — 4 `photo_viewer_test` (render, double-tap + reset, golden ponsel 390×844, tutup kembali), 1 `validation_photo_test` (tombol zoom membuka penampil), 1 `history_detail_test` (ketuk foto membuka penampil). Total **260 lulus**.
- **Verifikasi**: `dart format .` bersih; `flutter analyze` No issues; `flutter test` 260 lulus. Golden `photo_viewer_light.png` diperiksa manual; golden Validasi tidak berubah karena tombol berada di bawah viewport 800×600.
- **Catatan**: tanpa paket baru, tanpa perubahan schema/rules/device. Lanjut U2 motion.

## 2026-10-20 P1 — Rapikan tab Perangkat + hentikan data demo menyesatkan

Poles UI/UX lanjutan sebelum hardware (setelah U1). Dua keluhan nyata pengguna: thumbnail demo "AYAM GORENG" tampak seperti gambar rusak, dan kartu Kejadian/Perintah di tab Perangkat terasa sesak serta tidak berstruktur. Sekaligus menutup saringan severity yang menyesatkan (hanya menyaring 50 event yang sudah dimuat).

- **Demo thumbnail jujur.** `det-text-menu` tidak lagi membawa `thumbnailId`; generator PNG prosedural (`buildDemoThumbnailBytes` + encoder zlib/CRC) dihapus. `FakeMediaDataSource` hanya menyajikan dua foto uang asli (`demo_money_100k.jpg`, `demo_money_50k.jpg`); ID tanpa aset mengembalikan `null`, bukan gambar karangan. Test media diperbarui (evict/cache memakai ID uang; item teks tanpa aset diuji `null`).
- **Placeholder tanpa gambar = ikon kategori.** `ThumbnailTile.unavailable` menerima `icon`; baris Riwayat memakai ikon uang/teks, bukan `image_not_supported_outlined`. Ikon kategori kecil di sudut thumbnail dihapus (dulu duplikat). Panel tanpa gambar di detail Riwayat juga memakai ikon kategori. `broken_image_outlined` tetap dipakai hanya saat decode gambar benar-benar gagal.
- **Tab Perangkat: dua kartu terpisah.** `Kejadian terakhir` (maks 4 event) dan `Perintah terakhir` (maks 3 perintah) kini masing-masing berupa kartu tonal `surfaceContainerLow` + hairline, dengan anatomi baris konsisten: leading ikon 40 dp berlatar tonal, judul SemiBold, meta `waktu · kategori`, chip status, divider inset 16, padding 12/16. Loading/error/empty ditangani di dalam kartu.
- **Aksi "Lihat semua" jelas.** Header Kejadian → Log koneksi; header Perintah → layar Kontrol jarak jauh. Aksi "Lihat semua" di kartu Kontrol dihapus karena membuka daftar perintah, bukan kontrol.
- **Saringan severity pindah tempat.** Filter severity dihapus dari tab Perangkat (dulu hanya menyaring 50 event yang sudah dimuat); satu-satunya saringan menyeluruh tetap di Log koneksi (query server + paginasi). Test navigasi mengunci perilaku baru ini.
- **Kode event manusiawi.** Helper murni `eventCategoryLabel` memetakan prefiks (`wlan`/`wifi` → Jaringan, `command` → Perintah, `boot`/`config`/`storage`/`auth` → Sistem, `camera`/`lidar`/`sensor` → Pembacaan, fallback → Kejadian) + 5 kunci l10n. Kode mentah hanya tampil di Log koneksi. 2 unit test baru.
- **Verifikasi.** `dart format .` bersih (186 file, 0 berubah); `flutter analyze` No issues; `flutter test` **254 lulus** (dari 253; −1 test generator media, +2 test kategori). Golden `device_tab_light.png` & `history_tab_light.png` diregenerasi dan diperiksa manual (kartu terpisah, ikon kategori, tanpa gambar bergaris).
- **Catatan.** Tanpa paket baru, tanpa perubahan schema/rules/device. Urutan poles lanjut: U3 zoom foto → U2 motion → U4 strip simulasi → U5 audit per layar → U6 a11y.

## 2026-10-19 U1 — Cangkang native & brand: ikon launcher, splash OS, label perangkat, status bar

Batch pertama poles UI/UX sebelum menyentuh hardware (urutan rencana: U1 cangkang native → U3 zoom foto → U2 motion → U4 strip simulasi → U5 audit per layar → U6 a11y). Tujuan: aplikasi berhenti tampil sebagai "Flutter default" sejak ikon, splash, dan labelnya — bukan sekadar layar dalam.

- **Aset branding build-time.** Skrip baru `tool/generate_branding_icons.ps1` menghasilkan `assets/branding/{app_icon,app_icon_foreground,splash_logo}.png` dari satu sumber `assets/images/logo_mark.png` (konten mark terukur 486×342 px di dalam 512²; skala diatur lewat "lebar konten = % kanvas": ikon 86%, foreground adaptive 58% — aman di safe zone 66/108 dp, cakram splash 62.5% agar tampil ±160 dp). Latar kanvas ikon `#FFFDFB` (titik tengah gradasi latar sumber) — batas gambar tak terlihat, terukur selisih ≤4/255. Folder `assets/branding/` sengaja **tidak** didaftarkan di `pubspec.assets` (murni build-time).
- **Ikon launcher** (`flutter_launcher_icons` 0.14.4, dev): ikon Android legacy + **adaptive icon** (`mipmap-anydpi-v26`, background `#FFFDFB` via `colors.xml`, `inset="0%"` karena aset sudah dihitung sendiri) + ikon iOS penuh (`remove_alpha_ios`). Catatan: tool 0.14.x juga menulis nilai mencurigakan ke `ios/Runner.xcodeproj/project.pbxproj` (`GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS = AppIcon`; `ASSETCATALOG_COMPILER_APPICON_NAME = AppIcon` sudah ada sebelumnya) — perubahan itu **direvert**; kemungkinan muncul lagi bila tool dijalankan ulang.
- **Splash native** (`flutter_native_splash` 2.4.7, dev): latar `#F6F6FB` (= `BrandColors.background`) + cakram logo, varian gelap disetel sama (terang-saja); Android 12+ memakai ikon launcher bawaan di lingkaran putih (`windowSplashScreenIconBackgroundColor`) sehingga transisi ke splash dalam-app tanpa kedip warna. Cakram digambar lewat `SetClip`: percobaan `TextureBrush` + transformasi matriks menghasilkan cakram terpotong garis lurus — ketangkap uji titik bentuk, bukan mata; uji itu kini gagal-cepat bila bentuknya salah.
- **Label perangkat.** `android:label` (AndroidManifest) + `CFBundleDisplayName`/`CFBundleName` (Info.plist) = **SIGAP-NETRA**.
- **Status bar eksplisit.** Gaya system UI terang-saja (ikon gelap, status bar transparan, navigation bar senada scaffold) dipasang di akar `lib/app.dart` lewat `AnnotatedRegion` — berlaku juga di layar tanpa AppBar (splash, login); AppBar bawaan tidak menimpa selama tema tidak menyetel `systemOverlayStyle` sendiri.
- **Optimasi aset.** `google_g_logo.png` 3840²/190 KB → 96²/**4 KB** (bicubic); `cacheWidth/cacheHeight: 80` di `login_screen.dart` dihapus — aset sudah kecil, satu resample lebih sedikit. Golden login **lolos tanpa regenerasi** (temuan R1 "190 KB untuk tampilan 20dp" selesai).
- **Verifikasi.** `dart format` bersih (0 dari 184 file); `flutter analyze` No issues; `flutter test` **253 lulus** tanpa perubahan golden; `flutter build apk --debug` **sukses** (JAVA_HOME jdk-21). Hasil generator diperiksa manual satu per satu: mipmap xxxhdpi legacy, adaptive foreground, iOS 1024, drawable-xxxhdpi/splash.
- **Dokumentasi:** `docs/ui_spec.md` §5.7 (paragraf cangkang native), `AGENTS.md` §5 (tool build-time) + §6 (baris `tool/` dan `assets/`).
- **Masih terbuka:** R2 (63 kunci l10n mati), R3 (dependensi dev tak terpakai), R4 (helper rute log koneksi), `applicationId` `com.example.*`; rencana poles lanjut: U3 zoom foto → U2 motion → U4 strip simulasi → U5 audit per layar → U6 a11y.

## 2026-10-19 R1 — Bersih-bersih kode mati & file sampah (audit repositori penuh)

Audit read-only penuh atas permintaan user (file tak perlu + hal lain), lalu eksekusi batch yang disetujui user: **R1 saja**. Semua yang dibuang terverifikasi **nol referensi** di `lib/` + `test/` (di luar generated) dan **nol test** yang menyentuhnya. R2 (63 kunci l10n mati), R3 (dependensi tak terpakai), dan R4 (helper rute log koneksi) ditunda atas keputusan user.

- **File sampah dibersihkan.** `$null` di root (130 B — hasil salah redirect `> $null` di PowerShell, ter-commit tak sengaja di `4736e98`) dihapus lewat `git rm`; `firestore-debug.log` (163 KB sisa uji emulator) + `sigap_netra_app.iml` dihapus dari disk (keduanya sudah di-ignore, murni lokal).
- **Kode mati dihapus (9 file).** `DeviceCard` (`device_card.dart`); `ValidateWifiCredentials` (layar QR memvalidasi per-field dengan `kMinWifiPasswordLength`, komentar use case itu juga sudah basi); rantai preferensi settings yang tak tersambung (`AppPreferences`, `PreferencesRepository`, `WatchPreferences`/`UpdatePreferences`, `PreferencesRepositoryImpl`, `PreferencesDataSource`, `SharedPreferencesDataSource`) — `settings_providers.dart` memang menyimpan langsung via `sharedPreferencesProvider` (`developer_mode`, `upload_thumbnails_privacy`).
- **`StatusPill` dirapikan.** Enum `AppStatusTone` pindah ke `core/theme/status_colors.dart` (rumah semantik status); widget `StatusPill` yang mati + file `core/widgets/status_pill.dart` dihapus; 10 importer disesuaikan (6 hapus impor karena `status_colors` sudah diimpor, 4 pindah jalur impor).
- **Arsip spec teal dihapus.** `docs/ui_spec_legacy_teal.md` (58 KB, ditandai tidak berlaku) — riwayat git tetap menyimpannya; kalimat rujukan di awal `docs/ui_spec.md` diperbarui. Entri historis `progress.md` lama sengaja tidak diubah (jurnal).
- **Dokumen disinkronkan.** `AGENTS.md`: tabel fitur — `provisioning` tanpa `ValidateWifiCredentials`; `settings` = `DataSource` + catatan "preferensi lokal via `sharedPreferencesProvider` (tanpa layer domain/data)"; komentar pohon `core/widgets/` kini memuat daftar yang nyata.
- **Verifikasi.** `dart format` bersih (0 dari 184 file berubah); `flutter analyze` No issues; `flutter test` **253 lulus** — tetap sama karena semua yang dibuang memang tak diuji.
- Temuan audit lain yang dicatat & sengaja ditunda: 63 kunci l10n mati (~17%), `cupertino_icons`/`mocktail`/`firebase_auth_mocks` tak terpakai, `OfflineBanner` menunggu sinyal `isFromCache` Firestore nyata, rute mentah `/pengaturan/koneksi/:deviceId` di detail Perangkat (belum helper), aset `google_g_logo.png` 190 KB untuk tampilan 20dp, `applicationId` masih `com.example.*`.

## 2026-10-18 P1 — Rumah tangga dokumen, audit Pengaturan, ekspor CSV, dan aturan device diperbaiki + diuji emulator

Sesi lanjutan setelah Batch A/B (keduanya sudah di-commit user). Fokus: menyelaraskan dokumen dengan kenyataan kode, menutup kopi basi (retensi, nama use case, indeks ganda), mewujudkan menu "Ekspor CSV" yang tadinya snackbar kosong, dan membuktikan `firebase/firestore.rules` benar-benar jalan di emulator — bukan hanya "ditulis".

- **Dokumen diselaraskan (K1).** `AGENTS.md`: rujukan `device/AGENTS.md` diperbaiki (aturan root berlaku sampai file itu ada), pohon `device/` disinkronkan (baru `sigap_cloud.py` + `config.example.py`), tabel fitur memakai nama kelas nyata — `validation`: `WatchPendingDetections/SubmitValidation/UndoValidation/GetValidationSummary` (bukan `GetAccuracy`), `history`: `GetDetectionsPage/DeleteDetection/ResetValidation/ResetAllValidations/GetHistoryInsights/BuildDetectionsCsv` (bukan `GetDailySummary`), `settings` tanpa pemilih tema (+`DataSource`), `provisioning` = fungsi murni `buildWifiQrPayload` + `ValidateWifiCredentials`, `auth` +`SignUpWithEmail/SignInAnonymously`, `commands` = `WatchCommands/WatchCommand/SendCommand`. `README.md` ditulis ulang (jalankan, mode pengembang, deploy Firebase, tes, struktur).
- **`docs/firestore_schema.md`.** §4.2 `label` resmi **opsional** (Opsi A: device hari ini tidak mengirimnya; `amount`+`currency` yang otoritatif untuk uang). §7.3 angka limit nyata: Beranda = satu listener `latestDetections(limit: 100)` untuk kartu "Hari ini" sekaligus 5 aktivitas, Validasi 20, Riwayat 25, Log 50 realtime / 25 berhalaman, Command 20. §7.4 catatan UI retensi. §8 penjelasan peta indeks fisik: 8 baris pemakaian → **5 definisi unik** (duplikat identik membuat deploy mencoba create dua kali). §9 dua temuan emulator; §11 item 1 (bootstrap create) dan item 24 **SELESAI**.
- **`docs/device_protocol.md`.** §2.2 tidak lagi menyajikan Opsi A/B sebagai pilihan terbuka — keputusan 2026-10-13 tercatat (Opsi B sementara + `Document.updateTime` sebagai kebenaran cadangan). §4.4.2 `label` opsional selaras skema. §11: #10 DIPUTUSKAN, #13 PRD §9 ada, #19 batas sisi app (teks 1–200, volume 0–100) vs skala audio firmware tetap terbuka, #20/#21 rules ditulis + diuji emulator.
- **`PRD.md`.** Ringkasan model data diselaraskan ke skema (kategori `money|text`, `amount`/`label`, `distanceCm`/`ocrText`; retensi 30 hari ditandai **target** — TTL tidak tersedia di Spark). F12 ditulis sesuai implementasi.
- **`firebase/firestore.indexes.json` dedupe (K3).** 8 definisi duplikatif → **5 unik** (#1–#3 satu indeks `validationStatus+createdAt DESC`; #4–#5 satu indeks `type+createdAt DESC`) + komentar pemetaan ke skema §8.
- **Audit Pengaturan (K4).** Kunci l10n mati `settingsLanguage`/`settingsPrivacy` dihapus (+regenerate); teks retensi diganti jujur: *"Pembacaan dan thumbnail dapat dihapus kapan saja dari Riwayat. Penghapusan otomatis 30 hari belum aktif."* Suite baru `settings_screen_test` (5 test: retensi jujur & "Bahasa" hilang, Batal consent tidak mengubah preferensi, Ya menyimpan `upload_thumbnails_privacy`, mode pengembang menulis `developer_mode`, versi `1.0.0+1` sinkron `kAppVersionDisplay`).
- **Ekspor CSV (F12) nyata — bukan snackbar "segera hadir" lagi.** Domain murni `buildDetectionsCsv`: header `waktu;jenis;nilai;mata_uang;teks;keyakinan;jarak_cm;status`; pemisah **titik-koma** + BOM UTF-8 supaya langsung rapi di Excel Indonesia; angka polos desimal koma (`NumberFormatId.plain`); baris baru OCR dinormalkan ` · `; escape RFC 4180; status memakai kata UI. Berkas `sigap-netra-riwayat-yyyyMMdd-HHmmss.csv` ditulis ke folder sementara lalu dibagikan lewat `share_plus` (`XFile`) — **tidak ada upload**, consent lewat `ConsentSheet` dulu. Alur Riwayat: consent → satu query `limit(500)` **sesuai filter aktif** → share sheet; kosong → snackbar jujur; terpotong >500 → diberi tahu setelah sheet ditutup; `_snack` menyembunyikan pesan lama (tidak mengantre). Kunci l10n baru (consent/preparing/empty/truncated/failed) + `historyExportComingSoon` dihapus. Test: 7 unit builder + 3 widget (Batal tidak menulis; isi header + nama berkas regex; filter kosong).
- **`firebase/firestore.rules` v0.3 — dua bug nyata ketangkap emulator:** (a) **`create` device selalu ditolak** karena `isDevice()` memanggil `get()` dokumen yang belum ada → diganti bootstrap mandiri `isSignedIn() && request.resource.data.authUid == request.auth.uid` + allow-list key + validasi `settings`; (b) **`create` deteksi gagal evaluasi saat `ocrText` null eksplisit** (`.size()` pada null) padahal skema mengizinkannya → kini `null` diterima, non-string (map dengan `.size()`, dsb.) ditolak lewat `is string`.
- **Infra uji rules di emulator (K2).** Folder baru `firebase/tests/`: `@firebase/rules-unit-testing` 6 + `firebase` 13, berkas `rules.test.mjs` **25 test / 6 suite** — cakupan: baca member vs outsider vs anon; self-bootstrap create (+tolak `authUid` asing / key liar); update device vs pengecualian owner `members`; detections (create sah, status/field validasi, OCR >500 + non-string, update hanya 3 field, delete); media (opt-in, mime, 60.000 byte, 81.920 string); events; commands (payload kredensial, requestedBy, transisi satu arah pending→sent→acked→done|failed, `failed` wajib `resultNote`); catch-all deny. `firebase.json` + blok `emulators` (port 8080, UI mati, singleProjectMode) dan `.gitignore` (`.firebase/`, `firebase/tests/node_modules/`). Perintah: `firebase emulators:exec --only firestore --project demo-sigap-netra "node --test firebase/tests/rules.test.mjs"` — butuh **Java 21+** (firebase-tools 15 menolak Java 17; mesin dipasangi Microsoft OpenJDK 21.0.12).
- **Verifikasi.** `dart format` bersih; `flutter analyze` No issues; `flutter test` **253 lulus** (dari 238); emulator rules **25/25 lulus**.
- Tetap terbuka: mekanisme retensi otomatis (belum ada — hanya salinan yang dijujurkan), format payload QR Wi-Fi legacy, daftar kelas/nominal uang, command ambang keyakinan/deteksi/upload jarak jauh, skala audio firmware.

## 2026-10-18 Batch B — Perangkat: Kontrol fungsional, timeline dua seksi, Log berhalaman, QR tiga hasil

Batch ini mengubah tab **Perangkat** dari tampilan dekoratif menjadi benar-benar bekerja, sekaligus menutup tiga "kebohongan halus": chip Kontrol yang hanya berpindah layar, timeline yang mencampur event + perintah tanpa label, dan langkah "Menunggu alat" yang berakhir tanpa jawaban.

- **Kontrol fungsional di tab:** slider **Volume** (satu perintah `set_volume` per penyesuaian selesai — bukan per geseran), tombol **Sinkronkan sekarang**, chip **Ucapkan teks** (sheet) dan **Mulai ulang** (konfirmasi). Chip dekoratif lama dihapus. Perintah boleh dikirim saat alat offline (diantre device), dengan catatan jujur di bawah tombol saat alat tidak tersambung.
- **Bahasa pending jujur:** status `pending` selalu tampil **"Menunggu alat · {waktu}"** — tidak pernah "kedaluwarsa"/"gagal", karena perintah offline tetap dieksekusi saat alat kembali. Berlaku di tile bersama, timeline, dan layar Kontrol.
- **Aksi & tile bersama (anti-divergensi):** `commands/presentation/command_actions.dart` (satu jalur kirim/sheet/konfirmasi + snackbar), `widgets/command_tile.dart`, `widgets/command_presentation.dart` (label/ikon/nada/ringkasan payload). Dipakai tab Perangkat, layar Kontrol, dan tab Perintah di Log koneksi.
- **Timeline dua seksi:** **Kejadian terakhir** (event + filter severity + "Lihat semua") dan **Perintah terakhir** (3 terbaru) dipisah dengan loading/error/empty masing-masing; empty saringan tidak lagi menyamar sebagai "belum ada kejadian".
- **Subtitle multi-perangkat jujur:** saat akun punya >1 perangkat, muncul catatan "Menampilkan perangkat utama dari N perangkat" (sebelumnya subtitle menghitung semua tetapi hanya satu dirender).
- **Log koneksi — dua mode jujur:** "Semua" tetap realtime 50 terbaru + catatan batas; **saringan severity** memakai query server berhalaman (`getEventsPage`, indeks `severity + createdAt`, 25/halaman) dengan **Muat lagi**, spinner, retry inline yang tidak menghapus daftar, dan catatan "sudah dimuat". Provider `getEventsPageProvider` + `kEventsPageSize` ditambahkan; guard balapan (`_fetchGeneration`) menjaga hasil fetch lama tidak menimpa saringan baru.
- **QR Wi-Fi langkah 3 — tiga hasil:** menunggu (denyut fokus + hitung mundur) / **Terhubung ✓** (ring penuh + centang; hanya saat `lastSeen` maju melewati patokan saat langkah dibuka — lewat stream `deviceProvider`, bukan polling) / **Belum tersambung** (timeout 2 menit: Kembali + Coba lagi yang mengambil patokan ulang). Layar menjadi `ConsumerStatefulWidget`; smoke test QR diperbarui ke `ProviderScope`.
- **Bug diperbaiki saat pengujian:** controller sheet "Ucapkan teks" dulu di-dispose segera setelah `pop()` sehingga terpakai selama animasi keluar (crash "used after being disposed" + overflow); sekarang dimiliki `_SpeakTextSheet` (`State.dispose`) dengan `isScrollControlled` + ruang aman keyboard.
- **[PERLU KONFIRMASI] Kontrol tertahan firmware (tidak dibuatkan UI palsu):** ambang keyakinan, saklar deteksi aktif, dan unggah thumbnail jarak jauh belum punya jenis perintah di `docs/firestore_schema.md` §4.5. Kandidat syarat tambahan QR (`wifiSsid` cocok) juga menunggu konfirmasi apakah firmware memperbarui field itu saat reprovision.
- **Test:** suite baru `commands_screen_test` (pending jujur, sheet volume, sheet teks + ringkasan payload) dan `connection_logs_screen_test` (catatan realtime, saringan server, Muat lagi 30 item, tab Perintah); perluasan `wifi_provisioning_screen_test` (terhubung via detak baru, timeout + coba lagi) dan `device_tab_golden_test` (kirim sungguhan, slider, dua seksi; surface 800×1400). Golden `device_tab_light.png` diregenerasi dan diperiksa manual. `flutter analyze` bersih, **238 test lulus** (dari 226).
- **Dokumentasi:** `docs/ui_spec.md` §5.4 (Kontrol fungsional, timeline dua seksi, sub-layar Kontrol + Log koneksi, blok [PERLU KONFIRMASI]) dan §5.5 langkah 3 (tiga keadaan).

## 2026-10-18 Batch A — Terang-saja: mode gelap dihapus seluruhnya

Keputusan produk (dipilih user): aplikasi **terang-saja**. Mode gelap tidak lagi ditawarkan maupun mengikuti setelan ponsel — satu identitas visual, tanpa pemilih tema. Batch ini hanya menyentuh tema; **golden terang diverifikasi tetap byte-identik** (invarian paling penting dari batch ini).

- **Inti tema:** `AppTheme.dark()` dihapus; `_build()` tidak lagi menerima `Brightness` dan selalu membangun skema terang. `StatusColors.dark` dihapus; `StatusColors.of()` kini fallback ke `light` untuk `ThemeData` polos (ada regression test-nya di `lens_ring_test`). Token `accentDark`/`backgroundDark` dihapus, `backgroundLight` → `BrandColors.background`.
- **Preferensi:** `AppPreferences.themeMode` + kunci `'theme_mode'` + `theme_providers.dart` dihapus. Kunci lama di instalasi lawas diabaikan (tidak dibaca lagi) — tidak ada migrasi yang perlu dijalankan.
- **Pengaturan:** seksi "Tampilan" (SegmentedButton tema) dihapus; seksi Privasi kini seksi pertama. Kunci l10n `settingsThemeSystem/Light/Dark`, `settingsAppearance`, `settingsDisplayTitle` dihapus dari `app_id.arb` + regenerate.
- **Test:** 5 golden gelap dihapus (Beranda, Validasi, Perangkat, Login, Statistik Riwayat) beserta seluruh kabel `darkTheme`/`themeMode`/`pump*(mode:)`; 1 test baru: fallback `StatusColors.of` pada tema polos. Hasil: `flutter analyze` bersih, **226 test lulus** (dari 232; −8 test gelap +1 fallback + perubahan kabel).
- **Dokumentasi:** `docs/ui_spec.md` (design token jadi satu kolom nilai; catatan QR; seksi 5.6; daftar state), `PRD.md` (ringkasan §1 + acceptance F6), `AGENTS.md` §5 (terang-saja; paket `fl_chart` & `fake_cloud_firestore` dikeluarkan dari daftar). Mode gelap tidak lagi muncul di dokumen mana pun.

## 2026-10-17 P1 — Riwayat R2: segmen Statistik nyata (`count()` agregat) + poles daftar + logo brand asli

Dua pekerjaan dalam satu batch, keduanya menyentuh tampilan kasat mata: **(A)** mark logo SIGAP-NETRA asli menggantikan logo lama, **(B)** halaman Riwayat dinaikkan satu tingkat — segmen **Statistik** yang benar-benar hidup (tanpa mengunduh dokumen) dan daftar yang lebih terbaca. Pola audit per halaman tetap: 1 halaman selesai → lanjut.

- **Logo (A).** `assets/images/logo_mark.png` (dipangkas dari `logo.jpeg`, latar putih dipertahankan, dipotong bulat) dirender **hanya** lewat satu widget `core/widgets/logo_mark.dart` (`LogoMark`, `kLogoMarkAsset`): splash 72, login 52, Hero Beranda & kepala detail Perangkat 56. Tidak ada lagi jalur render logo kedua; helper test `precacheLogoMark` menjaga golden tetap ter-decode.
- **Statistik (B).** Panel "segera hadir" diganti panel nyata: `HistoryWindow` (7 hari = 7 batang harian; 4 minggu = 4 blok **7 hari penuh** yang berakhir hari ini, 28 hari tanpa potongan), `HistoryInsights` (`accuracyPercent`, `averagePerDay`, `isEmpty`, jendela), `GetHistoryInsights` (2 hitungan per batang: uang & teks + 3 hitungan status → **17 hitungan** untuk 7 hari, **11** untuk 4 minggu, paralel), `countDetections` di kontrak/repository/data source (+ fake memakai `filter.matches`).
- **UI Statistik.** ChoiceChip rentang → hero akurasi `LensRing` 92 (`ok.solid`, persen di tengah, "dari {N} validasi") + KPI Total pembacaan · Per hari (≈) · Menunggu validasi (`warn`) → grafik batang bertumpuk uang/teks (`primary`/`tertiary`) dengan label nilai di atas batang, garis bantu, legenda, dan **satu** label semantik (batang di-exclude) → kartu "Jenis pembacaan" & "Status validasi" (bar proporsi 12 dp + legenda `{jumlah} · {persen}%`). State: skeleton, empty jujur ("Belum ada pembacaan pada rentang ini" + aksi "Lihat 4 minggu terakhir" hanya bila rentang masih bisa diperpanjang), error `ErrorView` + Coba lagi (bukan deretan nol). Akurasi = `cocok ÷ (cocok + tidak cocok)`; **pending tidak pernah dihitung benar**; rentang memakai `createdAt` `[since, before)` supaya sepakat dengan tanggal di daftar.
- **Grafik digambar sendiri — `fl_chart` dihapus.** `fl_chart 1.1.0` **tidak bisa dikompilasi** di SDK Flutter 3.32.8: memakai `Matrix4.translateByDouble` yang baru ada di `vector_math ≥ 2.2`, sementara paket `flutter` menyematkan `vector_math 2.1.4` (constraint `fl_chart` sendiri cuma `^2.1.4` — bug hulu). Grafik ditulis manual (`CustomPaint` + `ColoredBox`, `daily_readings_chart.dart`) dan **keputusan owner 2026-10-17: `fl_chart` dihapus dari `pubspec.yaml`** (tidak diimpor siapa pun) — jangan dipasang lagi sebelum ada versi yang kompatibel. AGENTS.md §5 masih menyebut `fl_chart` sebagai paket yang diharapkan (menunggu keputusan owner untuk dicabut dari daftar itu).
- **Bug nyata dari inspeksi golden.** Segmen `ColoredBox` (batang grafik & bar komposisi) runtuh jadi **0 px** karena sumbu lintang longgar → fix `CrossAxisAlignment.stretch`; dikunci regresi "semua segmen berwarna punya ukuran > 0" (1 px hairline tetap sah).
- **Poles daftar.** Header hari berisi ringkasan jujur (`{N} pembacaan · {uang} uang · {teks} teks`; grup terakhir yang terpotong halaman → `{N}+ pembacaan` **tanpa** rincian jenis), baris dua baris dengan `Wrap` rapat (`No. N · HH.mm` + `MetricChip` keyakinan/jarak dense + `StatusChip` dense) — chip status dipindah ke dalam `Wrap` supaya layar 360 dp tidak terpotong (sebelumnya chip memaku di kanan dan menghimpit baris meta), tombol "Muat lagi" `FilledButton.tonalIcon` + "Inilah seluruh riwayat." di halaman terakhir, `ref.invalidate(historyInsightsProvider)` setelah hapus/reset, kunci `ValueKey('day-<tanggal>')` untuk header hari.
- **Data demo lebih hidup.** `_pastDayPattern` 27 hari → **123 bacaan** (93 uang / 30 teks; 114 cocok / 7 tidak cocok / 2 menunggu → akurasi **94%**; jendela 7 hari 36 bacaan → **91%**), deterministik relatif hari ini supaya angka panel & golden tidak berubah antartanggal (hanya urutan nama hari berotasi; font test merender tiap huruf sama). Hari ini tetap 6 bacaan (4 uang / 2 teks, 2 menunggu) — semua test lama yang mengunci angka hari ini tetap sah.
- **Indeks & kuota.** **Tidak ada indeks baru**: jalur `count()` sengaja memakai `orderBy createdAt DESC` yang sama dengan daftar sehingga dijamin dilayani indeks #2–#5 (`firestore_history_data_source.dart`), bukan query tanpa urutan yang arahnya belum tentu dicocokkan Firestore. `docs/firestore_schema.md` §7.3 (aturan agregat Statistik: 17/11 hitungan, akurasi jendela) + §8 (composite wajib untuk setara + rentang, bukan hanya untuk `orderBy`) dijelaskan ulang; `PRD.md` §9 menambah baris anggaran baca panel Statistik + F5/F11 diperbarui.
- **Test**: baru `history_insights_test` (8: jendela 7/28 hari, pagar setengah terbuka, agregasi per batang/jenis/status, jendela kosong, `DetectionFilter` rentang) + `history_stats_test` (10: angka 7 hari 91%/36/≈5 + legenda 26·72%/10·28%, ganti rentang 94%/123/≈4, 7→4 batang, tab daftar header/partial/pil, empty + jalan keluar, error + Coba lagi, 360 dp tanpa overflow, regresi segmen 0 px). Golden baru `history_stats_light/dark.png` (800×1180, seluruh panel diinspeksi). Golden lain di-regenerate: `history_tab_light` (baris baru) & `home_tab_light/dark` (akurasi 94% + "dari 121 validasi"). Assertion lama disesuaikan ("25+ pembacaan dimuat", "dari 121 validasi"). Helper `FakeAppGraph(historyRepositoryBuilder:)` untuk memaksa jalur gagal tanpa override ganda (Riverpod 3 menolak dua override provider yang sama).
- **Docs**: `docs/ui_spec.md` §5.3 (Daftar + Statistik + catatan dependensi `fl_chart`), `docs/firestore_schema.md` §7.3/§8, `PRD.md` F5 + F11 + §9.
- Verifikasi: `dart format` bersih; `flutter analyze` No issues; `flutter test` **232 lulus**; golden di-regenerate + diperiksa sebagai PNG (bukan hanya "test hijau").

## 2026-10-16 R3 — Thumbnail media: Validasi + Riwayat berfoto, dummy 100rb Google

Pipeline `media/{id}` lazy per kartu: Firestore lookup satu dokumen (bukan query daftar), `MediaModel` defensif (mime/size/base64/60KB → null), `thumbnailProvider` autoDispose family, cache memori sesi. `ValidationPhoto` 4 state (tanpa-ID / skeleton 4:3 / gagal + Coba lagi / Hero 4:3 tap→detail), `_RowThumb` + `_DetailImage` selaras. Demo: `det-money-100k` memakai foto dummy Google `assets/images/demo_money_100k.jpg` (JPEG ±55 KB, di bawah batas privasi 60 KB; BUKAN hasil bacaan alat), item lain prosedural PNG 96x72, `det-text-sampul` sengaja tanpa thumbnail (panel tetap hidup). Aturan foto 4:3 mendorong konten keluar viewport test 800px → drag -800 sebelum tap/assert + `skipOffstage:false`; gesture swipe dari pojok kartu bukan teks nominal.

- **Test baru (13)**: `media_model_test` (6: valid, null, mime, size, base64, decode) + `fake_media_data_source_test` (4: dummy aset <60KB, prosedural header PNG + IHDR 96x72, null defensif, cache identik) + `validation_photo_test` (3: panel tanpa-ID, foto + Hero + tap, null → panel tanpa Image).
- Verifikasi: `dart format` bersih; `flutter analyze` No issues; `flutter test` **208 lulus**; goldens Validasi (terang/gelap/swipe) + Riwayat terang di-regenerate (foto dummy ikut terkunci).

## 2026-10-16 P1 — Poles tab Riwayat R1: list/detail jujur selaras Validasi

Audit UI/UX per halaman berlanjut (pola: 1 halaman selesai → lanjut). Halaman kedua: **Riwayat list + detail** (Statistik + CSV + thumbnail = R2/R3 terpisah).

- **Subjudul jujur**: "Ringkasan harian · N" menyesatkan (kunci penamaan lama, bukan ringkasan) → "N pembacaan tersimpan", atau "N+ pembacaan dimuat" bila `nextCursor` masih ada (klaim total diam-diam = bug).
- **Empty state 3 kasus** (pola Validasi): belum ada perangkat → "Buka Perangkat" (bukan "belum ada pembacaan"); riwayat benar-benar kosong; filter aktif kosong → "Tidak ada hasil untuk filter ini" + "Tampilkan semua" (reset kategori + status sekaligus).
- **Baris daftar**: ikon kategori 48 + titik status menempel (pola Aktivitas Beranda) ganti ikon "gambar rusak" ganda yang menyesatkan (thumbnail belum ada pipeline di R1, bukan rusak); label SemiBold; nomor urut global (lama: `indexOf` per grup — nomor mengulang tiap hari); chevron; navigasi via `HistoryDetailPath().push()` (bukan path literal); latar hapus → `bad.container`/`bad.content` (selaras Validasi, dijaga test warna).
- **Sheet filter status**: bug tutup-sheet me-reset filter diam-diam ("Semua" dan batal keduanya `null`) → marker `_kAllStatusFilter`; batal mempertahankan filter aktif.
- **Detail**: snackbar salin "Simpan" (salah — tidak ada yang disimpan) → "Teks disalin." + tooltip "Salin teks"; validatedBy "ID pengguna: uid" (label mentah) → "Divalidasi oleh uid · waktu"; tombol Cocok/Tidak cocok selaras Validasi (`ok.solid` filled / `bad.solid` outlined, dijaga test warna).
- **Import mati dibersihkan**: `ThumbnailTile`/`go_router` (list), `StatusPill` tetap dipakai list (tone enum) — detail masih memakai `status_pill.dart` untuk enum (R2 merapikan bila perlu).
- **Test**: `history_screen_test.dart` (5: tanpa perangkat, subjudul, filter kosong + reset, ikon kategori + chip, warna hapus bad) + `history_detail_test.dart` (5 + 1 unit: label + chip + Urungkan, pasangan ok/bad, validatedBy, snackbar salin, undo via alur daftar→detail→kembali + status pending, format rupiah). Pelajaran: router test satu-route crash saat `pop` (`!_debugLocked`) — alur test wajib mulai dari halaman dummy lalu push.
- **Golden**: `history_tab_light.png` di-regenerate + diinspeksi (baris ikon kategori + titik status + chip campur + chevron).
- **Docs**: `docs/ui_spec.md` §5.3 diselaraskan (subjudul jujur, empty 3 kasus, baris, hapus konfirmasi-dulu tanpa undo, detail, sheet marker).
- Verifikasi: `dart format` bersih; `flutter analyze` No issues; `flutter test` **195 lulus**.

## 2026-10-15 P1 — Poles tab Validasi: empty state jujur, petunjuk geser ber-warna status, tumpukan kartu nyata

Audit UI/UX per halaman dimulai (pola baru: 1 halaman selesai → lanjut halaman berikutnya). Halaman pertama: **Validasi**.

- **Bug empty-state**: filter "Uang"/"Menu/Teks" yang kosong dulu menampilkan "Semua pembacaan sudah diperiksa" padahal kategori lain masih menunggu — dan sebelum perangkat terhubung pun sama. Sekarang tiga kasus terpisah dengan aksi masing-masing: belum ada perangkat → "Buka Perangkat"; antrean habis → "Buka Riwayat"; filter kosong → "Tidak ada antrean di filter ini" + "{count} pembacaan menunggu di kategori lain" + "Tampilkan semua" (reset filter). String baru di `app_id.arb` + regenerasi l10n.
- **Petunjuk geser ber-warna status**: latar petunjuk kini tinted radius kartu — kiri `bad.container`/`bad.content` ("Tidak cocok"), kanan `ok.container`/`ok.content` ("Cocok"); sebelumnya ikon+teks `primary` polos tanpa latar. `Dismissible` dipindah agar **hanya tumpukan kartu** yang bergeser — tombol aksi dan kerangka layar tetap diam (sebelumnya seluruh kolom ikut terseret).
- **Tombol keputusan selaras ui_spec §5.2**: "Cocok" filled `ok.solid` (teks `surface`), "Tidak cocok" outlined `bad.solid`; implementasi lama memakai primary/`colorScheme.error` (menyimpang dari spec) — kini dijaga unit test warna.
- **Tumpukan kartu benar-benar terlihat**: kartu bayangan lama sepenuhnya tertutup kartu opak (efek "dua kartu samar" tak pernah tampak). Sekarang terdorong 12 px + inset 12 px per lapis, ruang peek disediakan via padding kartu depan, opacity 0,85/0,55 (iterasi 0,35→0,55→0,7→0,85 lewat inspeksi golden), tone `surfaceContainerHigh` + hairline. Pergantian kartu dianimasikan `AnimatedSwitcher` fade + slide 250 ms (key per-deteksi) — sebelumnya kartu berganti patah.
- **Test**: +4 widget test — tanpa perangkat; filter kosong + "Tampilkan semua"; warna tombol `ok.solid`; text scale 1,3× di viewport ponsel 390×844. Golden baru: `validation_tab_light/dark.png` + `validation_swipe_light.png` (mid-drag; drag butuh dua `moveBy` karena gerakan pertama habis untuk touch slop) di `test/features/validation/goldens/` — diinspeksi termasuk zoom 4× tepi tumpukan.
- **Docs**: `docs/ui_spec.md` §5.2 diselaraskan dengan realitas (subjudul progres, empty state 3 kasus, petunjuk geser berwarna, tumpukan + animasi, label maks 4 baris).
- Verifikasi: `dart format` bersih; `flutter analyze` No issues; `flutter test` **183 lulus**.

## 2026-10-15 P1-hotfix — Lens Ring: busur progres kontinu ala donut ("timbul keluar")

Follow-up review user (referensi gambar donut 25/50/75/100%): busur akurasi masih terlihat "masuk ke dalam"; minta gaya busur kontinu yang timbul keluar.

- Akar masalah: mode nilai memakai 24 segmen diafragma (celah 18%) dengan ujung membulat — pada diameter 78 (dan ring baterai 56) panjang segmen ≈ 7 px < stroke 10 px sehingga cap tiap segmen saling tumpang-tindih → terbaca seperti rangkaian butiran/lekukan, bukan busur.
- Fix `lens_ring.dart`: mode nilai → track penuh + **busur progres kontinu di atasnya** (ujung membulat, mulai pukul 12 searah jarum); 100% digambar sebagai lingkaran penuh (menghindari tonjolan di titik sambung 360°). Mode menunggu alat (login/provisioning) tetap 24 segmen diafragma + denyut fokus — rendering fokus tidak berubah (golden login byte-identical). Penanda "tidak tersedia" (4 mata angin) tetap.
- Golden di-regenerate + diinspeksi termasuk crop zoom 5–6x: home light/dark, device light/dark. Ring baterai tab Perangkat ikut kontinu (satu widget bersama).
- Verifikasi: `dart format` bersih; `flutter analyze` No issues; `flutter test` **176 lulus**.

## 2026-10-15 P1-hotfix — Poles Beranda pasca-review UI (ring akurasi, tinggi bento, tonal)

Review user atas screenshot Beranda. Tiga temuan; arah perbaikan (ring "perjelas + perbesar", kartu "naik 1 tonal") dipilih user eksplisit.

- Ring akurasi ("kayak masuk ke dalam"): analisis pixel screenshot membuktikan geometri ring BENAR (track & progres selebar/radius sama) — penyebabnya persepsi: track `surfaceContainerHighest` nyaris menyatu dengan kartu sehingga sisa 25% terbaca "lekukan". Fix: track default `LensRing` → `outlineVariant` (kontras terang ≈1,15:1 → ≈1,45:1; di gelap juga lebih terlihat), diameter tile 64 → **78**, angka tengah `titleMedium` → `titleLarge`. Ring baterai (tab Perangkat) & ring fokus (login) ikut lebih jelas — satu widget bersama, disengaja.
- Kotak "Sinkron terakhir" vs "Hari ini" beda tinggi: baris kedua bento TIDAK memakai `IntrinsicHeight` + `stretch` (baris pertama sudah), padahal "Hari ini" punya footer → selisih ±20 px. Fix: pola yang sama dengan baris pertama.
- Latar "polos putih": tile bento `surfaceContainerLow` (#F6F2FA) nyaris sama dengan halaman (#F6F6FB). Fix: tone tile → `surfaceContainer` (#F0ECF4; gelap #1F1F25) + bubble ikon `surfaceContainerHighest` agar tetap 2 tingkat. Halaman & Hero tidak diubah (identitas M3 kartu tonal tanpa shadow).
- Test baru: regresi "kedua tile sama tinggi" (bandingkan `tester.getSize` via `BentoTile`) + "tetap muat pada text scale 1,3x" (overflow = exception). Golden Beranda **gelap** ditambahkan (sebelumnya hanya terang).
- Golden di-regenerate + PNG diinspeksi: home light/dark, device light/dark, login light/dark. Artefak `test/**/failures/` dihapus.
- Docs: `docs/ui_spec.md` §5.1 diselaraskan dengan realitas (Hero = strip 3 stat bukan ring baterai besar, tile "Sinkron terakhir" = `lastSeen` bukan `lastSyncAt`, catatan tone + satu ring besar 78 + aturan tinggi seragam; janji sparkline dihapus — belum ada implementasinya).
- Verifikasi: `dart format` bersih; `flutter analyze` No issues; `flutter test` **176 lulus**.

## 2026-10-15 P1-hotfix — Perangkat dummy terlihat setelah login (regresi presentasi)

Laporan user: setelah login (email/Google/daftar baru/tamu) Beranda bilang "Belum ada perangkat" — dummy hilang, presentasi besok terancam. Ternyata regresi dari wiring P1.

- Akar masalah: `currentUserProvider` (`auth_providers.dart`) TIDAK reaktif — dibaca pertama kali oleh root `app.dart` (listener cache nama perangkat) saat belum login → `null` ter-cache selamanya → `rawDevicesProvider` selalu stream kosong, apa pun akunnya. Ditemukan lewat audit rantai provider + probe Riverpod 3.
- Fix inti: `currentUserProvider` kini `ref.watch(authStateProvider)` lalu baca getter repository — nilai ikut berubah saat login/logout, dan tetap benar untuk sesi terpulihkan Firebase (Fase 3).
- Fix simulasi: `FakeDeviceDataSource.watchMyDevices` tidak lagi memfilter UID — perangkat demo terlihat untuk SEMUA akun termasuk tamu; filter keanggotaan asli tetap hanya di jalur Firestore.
- Sampel demo hidup: `FakeDetectionDataSource` → 6 item (2 menunggu, 3 cocok, 1 tidak cocok; akurasi 75% "dari 4 validasi"); item baru `det-money-20k`. Validasi antrean 2 kartu, Riwayat chip campur (kuning/hijau/merah), bento Beranda terisi.
- Test baru: `current_user_provider_test` (login email via rantai root + tamu), `fake_device_repository_test` (uid apa pun + `watchDevice`), `login_device_flow_test` (widget: kosong → login email → perangkat muncul → logout → tamu). Update `validation_screen_test` ("1 dari 2"/"1 dari 1") + `home_screen_test` ("dari 4 validasi").
- Pelajaran Riverpod 3: provider tanpa listener aktif berstatus "pause" — update dependency tidak diproses dan `container.read` bisa mengembalikan nilai cache lama; test reaktivitas WAJIB mengamati lewat listener (seperti konsumen nyata), bukan read lepas.
- Golden: `home_tab_light.png` (ring akurasi 75% + footer) & `history_tab_light.png` (chip campur) di-regenerate + PNG diinspeksi.
- Verifikasi: `dart format` bersih; `flutter analyze` No issues; `flutter test` **174 lulus**. Build tidak diulang (disepakati: user rebuild saat presentasi).

## 2026-10-15 P1 — Satu dunia data (UI → repository) + QR payload legacy

Tujuan: hilangkan dua dunia berdampingan (notifier demo vs Firebase) dan sisa fitur mati. Semua layar sekarang membaca repository yang sama, dipilih SEKALI di `main.dart` (developer mode → simulasi; toggle off + init sukses → Firebase). Simulasi tetap utuh tanpa alat/Firebase.

- Komposisi `main.dart`: `AppRepositories` + `buildRepositories(dataSource, cache)`; simulasi = SATU `FakeDetectionDataSource` dibagi Validasi/Riwayat/Beranda; Firebase = `Firestore*` + `DeviceNameCache`. Override 6 provider repository + cache.
- Provider baru: `latestDetectionsProvider` (family record deviceId+limit), `detectionProvider`, `pendingDetectionsProvider`, `validationSummaryProvider`, `historyPageProvider` (+`HistoryPageKey` tanpa limit, `historyLimitProvider` +25/halaman), `eventsProvider(deviceId?)`, `commandsProvider(deviceId?)`, `sendCommandProvider`, `sharing_providers`, `deviceNameCacheProvider`, `primaryDeviceIdProvider`. Notifier `detectionsProvider` lama DIHAPUS.
- Layar direfaktor penuh (semua `AsyncValue.when` dengan loading/empty/error/data): Validasi (submit/undo nyata + invalidate), Riwayat (paginasi server + Muat lagi, hapus permanen via `ConfirmSheet`, bagikan = ringkasan angka tanpa OCR), Detail Riwayat (realtime + validasi + hapus → pop + snackbar), Beranda (bento `validationSummaryProvider` + aktivitas `latestDetectionsProvider(100)`), Perangkat (timeline event+perintah async + `_TimelineError`), Log koneksi (resolve deviceId), Kontrol (kirim perintah + snackbar gagal), badge Validasi di router.
- QR provisioning: `buildWifiQrPayload` murni (format legacy `WIFI:T:WPA;S:<ssid>;P:<sandi>;;` + escape ZXing `\ ; , : "`; tanpa sandi → tanpa `P:`) dirender `QrImageView` 220 di panel putih; catatan jujur firmware belum memindai QR; komentar layar usang dihapus.
- Riverpod 3.3.2: `.valueOrNull` → `.value` (nullable), `ref.listen` tanpa `fireImmediately`; tipe `Override` tidak diekspor → helper test memakai inferensi tipe.
- Android build (blocker baru, dibereskan): NDK `flutter.ndkVersion` 26 → 27.0.12077973, `minSdk` 21 → 23 (batas `firebase_auth`), Kotlin plugin 2.1.0 → 2.3.0 (metadata firebase-auth 2.3.0) + migrasi `kotlinOptions` → `compilerOptions` DSL (KGP 2.3), `.kotlin/` masuk `android/.gitignore`.
- Test: helper `test/helpers/fake_app_graph.dart` (graf fake bersama + `DemoDeviceRepository` tanpa timer heartbeat) dipakai 6 file widget test; semua ID pindah ke `kDemoDeviceId`; test baru payload QR (5) + smoke render QR (1). **169 test hijau**.
- Verifikasi: `dart format` bersih; `flutter analyze` No issues; `flutter test` 169 lulus; `flutter build apk --debug` sukses (NDK 27 + minSdk 23 + Kotlin 2.3); `flutter build windows --debug` sukses + smoke exe ALIVE 8 detik.

## 2026-10-09 Refactor UI/UX massal — identitas visual v3 "Lensa"

Keputusan owner: teal/hijau `#00897B` diganti total (warna lama = warna app sebelumnya), desain lama tidak diikuti, PRD warna ikut diganti, rename brand **SIGAP-NETRA**, sistem tidak disentuh (murni presentation + theme + l10n + docs + assets). Referensi: `docs/ui_spec.md` v3 (dari Claude). Sistem dikerjakan setelah presentasi.

- Fondasi: seed **Netra Indigo `#4A47D6`** + aksen **Lensa Amber** (`#F5A524`/`#FFC15A` tertiary); `StatusColors` → `ThemeExtension` (ok `#1E9E63`, bad `#D64550`, warn `#E5A00D`, neutral `#6B6F80` + dark shades); radii hero 28/card 20/thumbnail 14/input 14/sheet 28, tombol & chip pil; background `#F6F6FB`/`#0E0F1A`; font **Plus Jakarta Sans** di-bundle (`assets/fonts/`, OFL); dynamic color tetap mati.
- `GradientHeader` dihapus total; diganti `LargeTitleScaffold` (app bar large-title menyusut).
- Widget baru: `LensRing` (CustomPainter diafragma + mode focusing), `StatusDot`/`StatusChip`/`MetricChip`, `BentoTile`/`BentoNumber`/`SectionHeader`, `ThumbnailTile` (3 state eksplisit), `ConfirmSheet`/`ConsentSheet`/`showUndoSnackbar`.
- Layar: Splash lensa + SIGAP-NETRA; Login identitas baru + divider "atau"; Beranda (Hero + bento 2 kolom + 5 aktivitas); Validasi (SegmentedButton + progres + tumpukan kartu + swipe + Urungkan 5 dtk + panel tanpa-gambar); Riwayat (segmen Daftar|Statistik + chip + grup per hari + swipe-hapus + menu ⋯); Perangkat = hub (kepala + Hubungkan + Kontrol + timeline + filter severity); QR stepper 3 langkah (payload tetap shell); Pengaturan via avatar (segmen tema + ConsentSheet + versi konstanta).
- Router: tepat 4 tab M3 standar + badge warn "99+" hanya Validasi; `/pengaturan` top-level.
- Status tone lama (`success/error/warning`) → `ok/bad/warn`; `info` → tertiary. Palet info biru dihapus.
- Docs: `AGENTS.md` §5, `PRD.md`, `docs/ui_spec.md` = v3 (lama diarsip `ui_spec_legacy_teal.md`), judul brand di schema/protocol/rules/indexes/progress → SIGAP-NETRA. Nama package Dart tetap `sigap_netra_app`.
- Test: home test ikut identitas baru + `pumpFrames` melewati tick 15 dtk (hindari `!timersPending`); 93 hijau.
- Verifikasi: `dart format` bersih, `flutter analyze` No issues, `flutter test` 93 lulus, `flutter build windows --debug` sukses (LNK1168 sempat terjadi karena exe lama masih jalan — dimatikan lalu build ulang), smoke-run exe ALIVE 8 detik.

## 2026-10-09 Perbaikan bug presentasi (warna, nama, sampel, Validasi)

Laporan user: (1) teks putih menyatu background, (2) "Kacamata Kamar" + Beranda terlalu turun, (3) sampel campur objek, (4) tab Validasi kosong.

- Bug 1 (warna): Hero Beranda + panel offline ke `onPrimaryContainer` konsisten; Lens Ring baterai pakai `onHero` untuk track/progres/angka; hairline `outlineVariant` di `CardTheme` global + Hero + BentoTile + DeviceHead + ConnectCard + detail + tile event/perintah + OCR card + placeholder statistik. Audit pasangan silang seluruh lib: tidak ada yang tersisa.
- Bug 2 (nama + layout): `kDemoDeviceName` → "Kacamata Cerdas"; semua hardcode demo ke `demo_ids.dart` (monitoring/events/commands providers); test ikut rename. Beranda dirapatkan: padding Hero 8→0, bento 24→12, `SectionHeader.compact`, avatar 56→48, ring 64→56 (konten naik ±60-80px, large-title v3 dipertahankan).
- Bug 3 (sampel): 5 sampel realistis uang + teks OCR (100rb/50rb/struk minimarket/10rb/PINTU KELUAR); komentar larangan menambah jenis selain uang/teks di dua `_sample()`; test baru assert dua jenis saja.
- Bug 4 (Validasi crash layout, bukan data): `Expanded` dalam sliver tak terbatas → `LargeTitleScaffold.fillRemaining` (`SliverFillRemaining`); layar lain aman (audit: hanya Validasi). Regression test: render kartu + filter + Cocok/snackbar + Urungkan (+ auth stub).
- Verifikasi: `dart format` bersih, `flutter analyze` No issues, `flutter test` 98 lulus, build Windows sukses + exe ALIVE.
- Catatan test: `FilledButton.icon`/`SegmentedButton` merender tipe internal (`_FilledButtonWithIcon`/`_SegmentedButton`) — finder test wajib lewat teks, bukan tipe tombol.

## 2026-10-11 Label display tunggal + sampel menu utuh

Koreksi user: (1) label uang ganda "100000 nominal 100.000" (dua fungsi padahal satu), (2) "nasi goreng" ambigu, (3) minta saran tambahan — approved semua.

- `displayLabel` uang: `Rp 100000 - Nominal 100.000` → `Rp 100.000` saja (via `NumberFormatId.rupiah`; label sampel redundan dibuang dari 3 sampel uang di kedua sumber). Field `label` tetap ada (kontrak Firestore) tapi tak lagi diisi redundan.
- `displayLabel` teks: newline → `·` (baris ringkas satu baris; teks penuh multiline tetap via `ocrText` di detail — detail tidak diubah karena sudah benar).
- Sampel menu: `NASI GORENG\nRp15.000` → `AYAM GORENG — Rp15.000` (satu item utuh).
- Test baru `detection_label_test.dart` (9 test: format titik, tanpa ganda, strip, normalisasi, potong 80, null). Test sharing tak terpengaruh (data sendiri).
- Verifikasi: format bersih, analyze No issues, test **158 lulus**, golden home + riwayat di-regenerate (teks berubah, PNG diinspeksi), build Windows sukses + smoke ALIVE.

## 2026-10-11 Refactor kasat mata Beranda (hero berlapis, bento berikon, aktivitas kartu)

Koreksi user: H1–H5 terlalu kecil secara visual ("kayak ga berubah"). Investigasi membuktikan kode berubah + ter-commit, dan jalur run user benar (launch.json → main simulation → fake data utuh) — masalahnya kalibrasi batch terlalu timid. Refactor ini menyentuh yang kasat mata.

- Hero berlapis: ring baterai besar DIHAPUS dari Hero (satu-satunya ring besar kini di tab Perangkat — tidak ada dua signature bersaing); diganti strip 3 stat (status + baterai % + jam sinkron, divider hairline); tombol dua kolom → bertingkat full-width (primer label penuh + sekunder), target 48, tanpa wrap/ellipsis.
- Bento: slot `icon` baru (lingkaran tonal + label): Menunggu (warn), Akurasi (ok), Sinkron (default), Hari ini (default). Mini-bars DITOLAK sadar: tanpa data historis = memalsukan data (AI slop).
- Aktivitas: thumb 48 rounded + StatusDot menempel + label SemiBold + chevron (terbaca sebagai kartu mini, bukan daftar pengaturan).
- Test: golden home di-regenerate + PNG diinspeksi; assertion strip/bento/aktivitas baru; test lama label pendek dihapus. Pelajaran: test online wajib lastSeen segar (konektivitas dihitung ulang vs jam nyata); baca nomor baris error dengan teliti (textContaining vs golden mismatch).
- Verifikasi: format bersih, analyze No issues, test **152 lulus**, `flutter clean` + build Windows dari nol sukses + smoke ALIVE (exe 22:30 dijamin versi HEAD).

## 2026-10-11 H3/H5/H4 Beranda: sinyal, tombol offline, empty, subjudul

- H3: `StatusDot` avatar dibungkus `ExcludeSemantics` (chip berlabel tetap sumber aksesibilitas). Duplikasi lastSeen (relatif chip vs absolut tile) DIPERTAHANKAN sadar: komplementer (hitungan presisi + jam presisi), bukan duplikat murni — tidak ada `lastSyncAt` di domain, menambahnya = perubahan skema (di luar batch).
- H5: tombol Hero bertukar hierarki saat offline (QR `filled` utama, Sinkron `tonal`); empty aktivitas CTA ke Perangkat ("Hubungkan") — bukan Validasi yang juga kosong; empty Perangkat tanpa tombol "Tambah" (tidak ada alur klaim di app; tombol lama mengarah ke Validasi — salah); subjudul Beranda = nama perangkat primer (pola Perangkat); kunci `homeEmptyActivityAction` tak terpakai dihapus.
- H4: riset membuktikan tick 15-detik SUDAH ada (`myDevicesProvider` + `tickProvider`) — waktu relatif ikut rebuild, tidak basi; thumbnail media BELUM ada pipeline sama sekali di app (Riwayat pun placeholder) → pipeline media = fitur P2, bukan poles; param `singleDevice` mati dihapus.
- Test: subjudul ganda, warna QR online (secondaryContainer) vs offline (primary) via Material button aktual, golden regen. Pelajaran: `FilledButton.icon` merender tipe internal (byType gagal → predicate `is`); style widget null (dari tema) → baca Material; `find.ancestor` bisa kembar (saring `MaterialType.button`); konektivitas dihitung ulang dari lastSeen vs jam nyata — test online wajib lastSeen segar.
- Verifikasi: format bersih, analyze No issues, test **152 lulus**, build Windows sukses + smoke ALIVE (build diulang per batch).

## 2026-10-11 H2 Sampel demo jujur kapabilitas alat

Koreksi user: "Minimarket Segar" (struk belanja) dan "Pintu Keluar" (rambu jalan) menyiratkan OCR bebas sembarang teks — padahal alat hanya membaca (1) pecahan uang, (2) teks pada posisi baca normal yang dihadapkan ke kamera.

- `det-text-struk` → `det-text-menu` ("NASI GORENG / Rp15.000", label menu dihadapkan ke kamera); `det-text-rambu` → `det-text-sampul` ("PANDUAN / BELAJAR BRAILLE", sampul dihadapkan ke kamera). Di kedua sumber sampel (`monitoring_providers.dart` + `fake_detection_data_source.dart`) agar sinkron.
- Komentar batas kapabilitas di kedua `_sample()`: bukan OCR bebas — jangan contohkan rambu/reklame/dokumen tak dihadapkan.
- Test baru: sampel teks tidak mengandung kata terlarang (PINTU KELUAR/MINIMARKET/RAMBU/REKLAME).
- Verifikasi: format bersih, analyze No issues, test **149 lulus**, golden yang memuat teks demo di-regenerate, build Windows sukses + smoke ALIVE.

## 2026-10-11 H1 Beranda: ritme seksi + hierarki cincin + kontras null

Penilaian audit: Beranda benar secara komponen tapi ritme pincang (8-24-12-12-12-24), ring akurasi 72 mendominasi baterai 56, dan state-null nyaris hilang di Hero (track 0.25×0.55 ≈ 0.14).

- Header Aktivitas `compact` → non-compact (top 24, sama dengan Perangkat): ritme 8-24-24-…-24.
- Ring akurasi 72→64: metrik sekunder tidak mendominasi ring baterai 56.
- Track hero 0.25→0.40: state-null (≈0.22) tetap terbaca di atas `primaryContainer`, light + dark.
- Test: assertion hierarki (semua ring ≤ 64, ada 64); golden home di-regenerate + PNG diinspeksi. Pelajaran: variabel `rings` ganda di scope test; `find.textContaining` gagal biasanya golden mismatch di baris berikut — baca nomor baris.
- Verifikasi: format bersih, analyze No issues, test **148 lulus** (tetap), build Windows sukses + smoke ALIVE.

## 2026-10-10 Refactor Beranda: hero seimbang, bento informatif, aktivitas bernilai

Permintaan user: Beranda polos/AI-slop — refactor seprofesional mungkin (proporsi, ritme, nilai tiap widget).

- H1 Hero seimbang: avatar 48→56 (token), StatusDot 14→12, ring 64→56 + caption "Baterai" dihapus total (ring + angka saja; label aksesibilitas dari LensRing internal, tanpa Semantics ganda yang menggabungkan label); InkWell dalam radius 28. Baris info kini 56 vs 56.
- H2 Bento: `IntrinsicHeight` + stretch (dua tile atas selalu sama tinggi); ring akurasi 56→72 + footer mikro ("dari N validasi" / "Belum ada validasi"); tile Sinkron jadi jam absolut `RelativeTime.timeAndDate` ("14.32 · 10 Okt" — duplikasi relatif dengan chip Hero hilang); tile Hari ini + footer breakdown ("3 uang · 2 teks", dihitung lokal); `BentoTile.footer` slot baru (labelSmall 1 baris).
- H3 Aktivitas: sumber 5 terbaru semua status (bukan pending saja); chip `#N` → chip status validasi (Cocok/Tidak/…); ikon kategori uang/teks ganti ikon generik; subjudul `conf · waktu` (nama perangkat disembunyikan bila 1 perangkat); tap → detail pembacaan (push); empty khusus Beranda (ikon + teks + tombol ke Validasi) ganti copy Validasi.
- H4 Ritme: Hero top 0→8, Bento top 12→24 (ritme 8-24-12-24); angka mentah ke token.
- l10n baru 6 kunci (regen via `flutter build bundle` — gen-l10n/analyze tidak regen).
- Test: update golden home+device (ring 56, tanpa caption) + PNG diinspeksi; assertion baru (jam absolut, breakdown, footer, chip status); grup BatteryRing di lens_ring_test (tanpa caption + semantik null). Pelajaran: `find.textContaining` gagal bukan karena teks hilang melainkan golden mismatch di baris berikutnya — baca nomor baris dengan teliti; Semantics bersarang menggabungkan label (jangan bungkus ganda).
- Verifikasi: format bersih, analyze No issues, test **148 lulus**, build Windows sukses + smoke ALIVE.

## 2026-10-10 Logo Google resmi sebagai aset

Laporan user: ikon tombol Google (`g_mobiledata`) bukan logo Google; logo resmi disediakan di `assets/foto/` (nama folder kurang profesional).

- Verifikasi biner: PNG 3840x3840 dengan alpha 0 di keempat sudut = transparan penuh, langsung layak pakai tanpa edit.
- Rename: `assets/foto/` → `assets/images/`, `Google_G_logo.svg.png` → `google_g_logo.png` (snake_case). Struktur kini `assets/{fonts,images}/` yang konvensional.
- Pubspec: daftarkan `assets/images/google_g_logo.png` (sebelumnya tidak ada section `assets` sama sekali — hanya fonts).
- Konstanta baru `kGoogleLogoAsset` di `app_constants.dart` (+ komentar larangan memakai `g_mobiledata` sebagai logo).
- Tombol Google memakai `Image.asset` 20dp + `cacheWidth/cacheHeight 80` (sumber 3840px tidak dimuat penuh) + `semanticLabel` l10n untuk screen reader.
- Test: logo aset tampil tepat 1x, `g_mobiledata` hilang total. Pelajaran test: `OutlinedButton.icon` merender tipe internal (temuan lama yang sama seperti `FilledButton.icon`) dan `cacheWidth` membungkus provider dalam `ResizeImage` — predicate harus mengupas `ResizeImage.imageProvider`.
- Verifikasi: format bersih, analyze No issues, test **144 lulus** (tetap), build Windows sukses + smoke ALIVE.

## 2026-10-10 Login profesional: daftar + tamu + hero

Laporan user: halaman login terlalu polos; Google langsung masuk tanpa pilih akun; minta alur profesional (tamu bebas, daftar bagi yang belum punya akun) mengikuti referensi tanpa meniru 100% dan tanpa Apple.

- Layar baru: `LoginHero` (LensRing focusing 88 + SIGAP-NETRA + kartu 3 poin nilai), judul "Selamat datang kembali", `AuthTextField` (label di atas field pil + toggle intip sandi + error inline), tombol Masuk penuh, `OrDivider`, tombol Google outlined, "Lanjutkan sebagai tamu", link "Belum punya akun? Daftar", footer privasi. `login_form.dart` lama dihapus.
- Sheet daftar (`SignUpSheet`, bottom sheet radiusSheet): Nama opsional + Email + Kata sandi + Konfirmasi; validasi berlapis (field + use case); error Firebase tampil di dalam sheet. **Sejak 6 Des 2026 diganti halaman penuh `SignUpScreen` (`/daftar`) — lihat entri Batch 5 di atas.**
- Domain: `AuthRepository` + `signUpWithEmail`/`signInAnonymously`; use case `SignUpWithEmail` (email valid + min 6 + konfirmasi cocok) dan `SignInAnonymously`; `isValidEmail` bersama; `SignInWithEmail` kini menolak format salah dengan kunci l10n.
- Data: `FirebaseAuthDataSource` + create user (isi displayName) / signInAnonymously; `AuthRepositoryImpl` + fake mengikuti (tamu = `guest-demo` tanpa email). PERLU: aktifkan provider Anonymous di Firebase console.
- Header akun Pengaturan: identitas utama = displayName → email tersamar → UID (tamu).
- l10n baru ±20 kunci (ID). Regen via `flutter build bundle` (catatan: `flutter gen-l10n` menolak karena l10n.yaml; regen otomatis test/analyze tidak selalu jalan).
- Test: use case (email/daftar/tamu, 16 lulus di file domain), widget login (hero, validasi, sheet buka/tolak/berhasil, tamu) + golden light/dark baru (PNG diinspeksi). Stub auth di test validasi ditambah 2 method.
- Verifikasi: format bersih, analyze No issues, test **144 lulus**, build Windows sukses + smoke ALIVE.

## 2026-10-10 UI/UX menyeluruh: pintu Pengaturan tunggal + poles 4 tab

Laporan user: (1) kartu Akun & Pengaturan muncul di 3 tab (ramai), (2) lanjutkan peningkatan UI/UX per halaman secara profesional.

- Batch A (Pengaturan tunggal): widget bersama baru `core/widgets/settings_gear_button.dart` (ikon gear → `SettingsPath().push()`); gear dipasang di app bar 4 tab (Beranda, Validasi, Riwayat, Perangkat); `AccountSettingsCard` dihapus dari 3 tab + file dihapus (tidak ada test yang memakainya); seksi Akun di Pengaturan dilebur menjadi `_AccountHeader` (avatar inisial 24 + email tersamar + Keluar, tanpa judul seksi ganda); `_SectionTitle(isFirst)` menghapus dobel 32px; subtitle mode pengembang tidak lagi paksa 3 baris (`'\n'` → `' · '`).
- Batch B (Beranda + Perangkat): Hero bisa di-tap → detail (InkWell + chevron, konsisten dengan kepala Perangkat); `StatusChip` teks dibungkus `Flexible` + ellipsis (label panjang tidak dorong layout 360dp); `_SmallValue` bento maxLines 1 (dua tile sejajar); `Divider` aktivitas pakai token + endIndent; widget bersama baru `core/widgets/filter_chip_row.dart` (`FilterChipRow<T>` generik) dipakai di Perangkat + Log koneksi (opsi Info yang hilang kini ada di Log); literal off-grid → token (`SizedBox 2` → spaceXs, `EdgeInsets.all(6)` → spaceSm, konektor 20 → spacePage).
- Batch C (Validasi + Riwayat): token tipografi baru (`displayLabelSize 24`, `displayLabelMaxLines 4`, `letterSpacingLabel/Brand`); ukuran label bacaan disamakan 24 di Validasi (26) + Detail riwayat + maxLines 4; letterSpacing splash/login/detail via token; baris meta Riwayat full l10n (`historyConfidenceValue`, `historyDistanceValue` baru — regen otomatis via analyze).
- Ditunda sadar: `OfflineBanner` tidak dipasang (butuh sinyal `isFromCache` nyata; simulasi tidak punya); `StatusPill` tidak dihapus (hanya `StatusPillData`/enum yang dipakai — hapus file = rename lintas 10 file, risiko > manfaat); `DeviceCard` mati + layar yatim lain dicatat untuk batch hapus kode mati.
- Test: gear di 4 tab + kartu hilang + header akun (`navigation_back_test.dart`, 13 lulus di file itu); golden 3 tab di-regenerate + PNG diinspeksi.
- Verifikasi: format bersih, analyze No issues, test **127 lulus**, golden Riwayat berubah sesuai ekspektasi (1.52% — teks meta baru), build Windows sukses + smoke ALIVE.

## 2026-10-10 P0 navigasi kembali + chip dempet + detail yatim

Laporan user: (1) chip severity Perangkat (Semua/Info/Peringatan/Gangguan) terlalu dempet, (2) QR Wi-Fi & Pengaturan tanpa tombol back (terjebak), (3) Pengaturan di 3 tab terlalu ramai, plus audit menyeluruh.

- Navigasi (kritis): semua helper memakai `.go()` (replace, stack hilang) → AppBar polos tanpa `leading` → back = keluar aplikasi; Log koneksi dari Perangkat paling parah (bottom-nav hilang + terjebak). Perbaikan: widget bersama baru `core/widgets/back_app_bar.dart` (`BackAppBar`: `BackButton` eksplisit + guard `canPop()` → fallback route induk bila deep-link); method `push()` ditambahkan ke `DeviceWifiPath/DeviceCommandsPath/ConnectionLogsPath/DeviceDetailPath/SettingsPath` (+ helper baru `HistoryDetailPath`); 8 pemanggil layar anak `.go()` → `.push()` (Beranda→QR, Beranda→Perintah, Perangkat→QR/Kontrol/Log, Commands→QR, kartu akun→Pengaturan); `BackAppBar` dipasang di 6 layar (wifi, perintah, log, pengaturan, detail, detail riwayat) dengan fallback `/perangkat` (Pengaturan → `/beranda`, detail riwayat → `/riwayat`).
- Chip dempet (konkret): 3 Wrap filter tanpa `runSpacing` (baris 2 jarak 0) → tambah `runSpacing: spaceSm` di Perangkat, Log koneksi, Riwayat.
- Detail yatim: `DeviceDetailScreen` + `DeviceDetailPath` terdaftar tapi tidak terjangkau UI → `_DeviceHead` kini `Material+InkWell` (tap → detail via push) + chevron; chip aksi detail juga diganti ke path helper + ikon `hub_outlined` (sebelumnya label Event/Koneksi pakai ikon `sync_alt` — salah makna).
- Test: `test/core/navigation_back_test.dart` (7 test: BackButton di 4 layar anak, runSpacing 2 Wrap filter, chevron/tap detail). `shared_preferences` sudah di dependencies (dipakai langsung untuk mock, tanpa tambah package).
- Verifikasi: format bersih, analyze No issues, test **121 lulus**, golden Perangkat di-regenerate (struktur InkWell + chevron), build Windows sukses + smoke ALIVE (LNK1168 sempat terjadi karena exe lama masih jalan — dimatikan lalu build ulang).

## 2026-10-09 Fix warna chip + unifikasi ring baterai (Beranda ↔ Perangkat)

Laporan user: (1) warna font putih menyatu background di tab **Perangkat & Riwayat**, (2) ring baterai Beranda berbeda dengan ring di tab Perangkat.

- Akar masalah warna chip ketemu lewat audit runtime: label chip tidak pernah punya `Text.style.color` (selalu `null`) karena warnanya diwariskan lewat `DefaultTextStyle` internal chip. Tanpa `chipTheme.labelStyle` eksplisit, warna itu jatuh ke warisan sekitar → tampak putih di kartu terang. Perbaikan permanen di `app_theme.dart`: `chipTheme` eksplisit (background `surfaceContainerLow`, selected `secondaryContainer`, `labelStyle` dengan `WidgetStateColor.resolveWith` → disabled `onSurface` .38 / selected `onSecondaryContainer` / default `onSurfaceVariant`; `iconTheme` eksplisit). Terbukti: warna efektif sekarang `rgb(71,70,79)` (default) dan `rgb(26,26,44)` (selected) — gelap.
- Ring baterai: widget bersama baru `core/widgets/battery_ring.dart` (`BatteryRing({batteryPct, diameter=64, numberColor, trackColor})`) memakai `LensRing.battery` + label "Baterai". Hero Beranda (`_BatteryRing`) dan DeviceHead Perangkat keduanya memakai widget yang sama, diameter sama 64; satu-satunya beda yang sah = warna angka menyesuaikan konteks Hero `primaryContainer` (`onPrimaryContainer`).
- Bukti visual (bukan tebakan): golden test baru untuk 3 tab — `test/features/{devices,history,home}/.../*_tab_golden_test.dart` + PNG di `*/goldens/`. File PNG diinspeksi manual.
- Regression test: teks chip wajib luminance < 0.5 (baca warna efektif = `Text.style?.color ?? DefaultTextStyle.of(element).style.color`, resolve `WidgetStateColor`); `BatteryRing` wajib diameter 64 + `batteryPct` sama; angka Hero = `onPrimaryContainer`.
- Audit menyeluruh 3 tab (Beranda/Perangkat/Riwayat) terhadap semua `Text` tampak: satu-satunya teks terang = label tombol bermaterial indigo (`FilledButton` putih di atas indigo) — benar, bukan bug.
- Verifikasi: format bersih, `flutter analyze` No issues, `flutter test` **114 lulus** (dari 105), `flutter build windows --debug` sukses + exe ALIVE.
- Catatan teknis: `matchesGoldenFile()` resolusi path relatif **file test** (`../goldens/...`), sedangkan `Directory()/File()` relatif **cwd** — beda; `expect()` tidak mempromosi `Color?` jadi non-null (perlu `!`).

## 2026-10-09 Polish presentasi (header rapat, kartu akun, baterai, warna)

Laporan user + screenshot: (1) header terdorong ke bawah di semua tab, (2) avatar "D" menggantung, (3) ring baterai terlihat rusak, (4) teks putih tab Perangkat, plus tombol "Sinkronkan sekarang" wrap dua baris.

- App bar rapat: `LargeTitleScaffold` default `SliverAppBar` biasa ±64 (judul 20/SemiBold); varian `.large` dipertahankan. Konten naik ±90px di 4 tab.
- Avatar app bar dihapus total (param `avatar` dihapus dari scaffold; class `_SettingsAvatar` mati dihapus di 3 layar). Pengganti: `AccountSettingsCard` bersama (inisial + email tersamar + tombol Pengaturan) di Beranda, Riwayat, Perangkat. `maskEmail` dipindah ke `core/utils/mask_email.dart` (hapus duplikat settings).
- Baterai: `LensRing.battery` factory (warna adaptif ok≥30/warn≥15/bad dari `StatusColors` tema via `BatteryAdaptiveLevel`; null → 4 segmen mata angin + ikon, bukan cincin abu penuh); Hero + DeviceHead pakai factory; demo `batteryPct: 82` (jelas demo).
- Tombol Hero: label `homeSyncShort` "Sinkronkan" satu baris (test mengunci).
- `_NoDeviceState` teks ke `onPrimaryContainer` + hairline.
- Bug laten ditemukan test: `LensRing._controller` lazy → crash "deactivated ancestor" saat dispose; diperbaiki ke initState.
- Audit warna: login, history swipe, validasi, settings, QR, detail, koneksi, semua widget bersama — semua pasangan container/on-container konsisten; tidak ada yang diubah selain yang di atas.
- Verifikasi: format bersih, analyze No issues, test 105 lulus, build Windows sukses + exe ALIVE.
- Catatan: factory tidak bisa `const` di test; `BatteryAdaptiveLevel` enum publik sebagai penanda internal factory.
- Catatan: `package_info_plus` belum dipakai (perlu persetujuan package); versi Tentang via `kAppVersionDisplay` sinkron manual dengan pubspec.

Tanggal: 2026-10-08

## Ringkasan saat ini

Fondasi aplikasi Flutter sudah dibuat dari nol dengan Clean Architecture berbasis fitur, Riverpod, go_router, localization Indonesia, dan mode pengembang/simulasi. `PRD.md` berisi draft ulang karena file asli rusak; `PRD_old.txt` disimpan. Dokumen sumber di `docs/` sudah dibuat: `docs/firestore_schema.md`, `docs/ui_spec.md`, dan `docs/device_protocol.md`.

Fitur yang sudah memiliki implementasi dasar:

- `auth`: entity `AppUser`, `AuthState`, repository interface, use cases, Firebase/fake data source, repository implementation, providers, dan layar login.
- `devices`: entity `Device`, `DeviceSettings`, `DeviceConnectivity`, pure `deriveConnectivity`, kontrak `DeviceRepository`, `DeviceDataSource`, Firestore/fake data source, repository implementation, providers, card widget, dan konektivitas display widget.
- `settings`: entity `DataSource` dan provider `DeveloperModeController`.
- `home`: layar Beranda dengan gradient header, ringkasan validasi/perangkat, kartu perangkat, empty/error/loading states.
- Core: theme Material 3, status colors, error models/mappers, constants, router/redirect skeleton, widgets bersama, retry policy.

Verifikasi terakhir:

- `dart format .`: selesai.
- `flutter analyze`: `No issues found!`.
- `flutter test`: `All tests passed!`.

Catatan kompatibilitas package:

- `fake_cloud_firestore` **dihapus dari `pubspec.yaml`** untuk sementara karena versi yang sesuai tidak dapat dikompilasi dengan kombinasi `cloud_firestore 6.10.0`, `firebase_core 4.15.0`, dan `flutter_riverpod/flutter SDK`. `fake_cloud_firestore >= 4.2.0` mengharuskan `meta ^1.17.0`, sedangkan Flutter SDK saat ini membatasi `meta 1.16.0`.
- Pengujian repository devices sekarang memakai `DeviceDataSource` abstraction dan `_ControlledDeviceDataSource`; mapping dokumen Firestore tetap dites langsung lewat `DeviceModel.fromData` tanpa `fake_cloud_firestore`.

## Yang masih pending

- `PRD.md` versi final dari owner produk.
- `firebase_options.dart`, project Firebase, dan credentials — belum disediakan.
- `firebase/firestore.rules` dan `firebase/firestore.indexes.json` belum dibuat karena beberapa kontrak keamanan device masih berstatus `[PERLU KONFIRMASI]` di `docs/firestore_schema.md`.
- Fitur lengkap `validation`, `history`, `events`, `commands`, `provisioning`, `sharing`, `monitoring` belum diimplementasikan penuh.
- Format payload QR Wi-Fi final harus diekstrak dari firmware/aplikasi Kotlin lama sebelum implementasi `BuildWifiQrPayload`.
- Kebijakan keamanan rules: siapa yang menulis `members`, `authUid` device, dan allow-list field payload command masih perlu keputusan owner.

## Kriteria lanjut

- `flutter analyze` lulus.
- `flutter test` lulus.
- Semua provider yang perlu menampilkan error memakai retry policy eksplisit.
- Semua data source produksi/simulasi mengikuti kontrak `DeviceDataSource`/feature skeleton yang sama.
- Setiap fitur baru mengikuti Clean Architecture: domain murni, data layer sebagai satu-satunya akses Firestore, presentation memakai providers dan 4 state UI.

## 2026-10-08 Windows run note

- `flutter build windows --debug` lulus.
- `flutter run -d windows --no-hot --no-version-check` berjalan sampai Dart VM Service naik.
- `.vscode/launch.json` ditambahkan agar VS Code memakai program/device/mode yang benar saat Run/Run Without Debugging.

### Perbaikan root cause splash macet

- Gejala: aplikasi berhenti di splash / Run Without Debugging tidak pernah sampai UI.
- Penyebab: nilai lama `developer_mode = false` di SharedPreferences membuat `resolveDataSource()` memilih `DataSource.firebase`, sehingga data source Firebase dibuat sebelum `Firebase.initializeApp()` → crash/hang diam-diam.
- Perbaikan: `lib/main.dart` — `resolveDataSource()` selalu mengembalikan `DataSource.simulation` sampai Firebase dikonfigurasi; komentar `firebase_core` dihapus dari `main.dart`.
- Verifikasi: `flutter analyze` bersih, `flutter test` 42 lulus, exe hasil `flutter build windows --debug` dijalankan langsung dan tetap hidup setelah 8 detik (lalu dihentikan manual).
- Log debug `windows-run-no-debug.log` sudah dihapus, tidak perlu di-commit.

### Audit l10n/privasi/arsitektur (batch ini)

- `AppFailure` dilepas dari Flutter/l10n; pesan error lewat `lib/core/widgets/failure_message.dart`.
- `placeholder_screen.dart` dihapus; semua route memakai layar nyata.
- Validasi memakai UID (`currentUserProvider?.uid`), command dibuat `CommandStatus.pending` dengan `requestedBy` UID, data demo memakai id simulasi.
- Skeleton domain baru untuk `validation`, `history`, `events`, `commands`, `provisioning` (kontrak, implementasi menyusul setelah keputusan owner).
- `maskEmail()` di Pengaturan; kunci l10n baru (`settingsSignedOutAsGuest`, `settingsAppliesAfterRestart`, `settingsDeviceUploadsReadOnly`, `deviceLocalActive/Inactive`, `validationConfidenceValue`, `historyRecognitionResult`, `historyEmptyTitle/Body`).

## 2026-10-09 Fase A — data layer (domain + data + rules)

Data layer lengkap untuk 8 fitur mengikuti pola `devices` (domain murni →
data source firebase+fake → repository impl → test tanpa `fake_cloud_firestore`):

- Fondasi: `lib/core/constants/demo_ids.dart` (`kDemoDeviceId`, `kDemoDeviceName`, `kDemoUserId`) dipakai semua fake — tidak ada lagi drift ID simulasi.
- `devices`: entity +`batteryPct` (null aman, UI wajib "-")/`members`/`createdAt`/`updatedAt`; model `_readBatteryPct` (clamp 0-100) + `_readMembers` defensif; `watchMyDevices({uid})` + filter `members.<uid>` di Firestore dan fake; provider signed-out → list kosong (bukan error).
- `monitoring`: `Detection` +`thumbnailId`/`processingMs`/`seq`; `DetectionFields` + `DetectionModel` (clamp confidence, potong OCR 500, `validationUpdate()` hanya 3 field + server timestamp); kontrak + firebase + fake + impl + `WatchLatestDetections`.
- `validation`: `ValidationSummary` (akurasi null bila kosong); kontrak per-`deviceId`; Firestore (pending query + 3x `count()`, `update()` 3 field); fake berbagi `FakeDetectionDataSource`; undo/reset menyimpan jejak (tidak di-null-kan, skema 4.2); `GetValidationSummary` ganti `GetAccuracy`.
- `history`: `DetectionPageCursor`/`DetectionPage` bebas Firestore (kursor `createdAt`+`id` → `startAfter([Timestamp])`); query filter per indeks skema §8; `limit+1` probe; delete batch deteksi+media; reset batch 100/halaman.
- `events`: `DeviceEventFields` + model (`type` mentah, daftar final `[PERLU KONFIRMASI]`); stream tanpa composite; halaman filter pakai composite `severity`+`createdAt` (indeks §8 #7).
- `commands`: entity +`payload` (unmodifiable)/`updatedAt`; `DeviceCommand.buildPayload()` murni (validasi `speak_text`/`set_volume`, tolak kosong/invalid); model `createDocument()` selalu `pending` + server timestamp; Firestore hanya `add()`; fake meniru `pending`→`acked`→`done`; `WatchCommand` singular; `sendCommand` kembalikan ID.
- `settings`: `AppPreferences` (`themeMode`, `uploadThumbnailsConsented`); kontrak + SharedPreferences impl (tanpa tulis Firestore — `settings.*` ditulis device, skema §5).
- `sharing`: `ShareReport` (tanpa ID/lokasi/email/gambar); `buildShareText()` murni; `buildShareReport()` potong OCR 500 + consent.
- `provisioning`: tetap shell — payload tidak ditebak (menunggu aplikasi Kotlin lama).
- Firebase: `firebase/firestore.rules` (deny-by-default; tulis device DITOLAK SEMUA via `isDevice()=false` sampai skema auth device diputuskan — jangan dilonggarkan tanpa owner; pengecualian update `members`/`mediaLimit` oleh owner menunggu persetujuan) + `firebase/firestore.indexes.json` (8 composite per skema §8) + `firebase.json`. Belum diuji emulator (project belum ada).
- Test baru: `detection_model`, `device_command` (+payload), `build_share_report` (golden), `validation_summary`, fake validation/history/events/commands, battery/members mapping, home signed-out. Total 93 test hijau.
- Verifikasi: `dart format` bersih, `flutter analyze` No issues, `flutter test` 93 lulus, `flutter build windows --debug` sukses + exe ALIVE (smoke-run 8 detik).
- Yang tetap `[PERLU KONFIRMASI]`: skema auth device, penulis `members`, role final, `batteryPct` hardware, enum event/command firmware, kebijakan undo/reset batch, `deviceId`/pairing, retensi, collection group lintas-perangkat.
