<div align="center">

# SIGAP-NETRA App

**Aplikasi pendamping untuk kacamata pintar SIGAP-NETRA.**

[![Platform](https://img.shields.io/badge/Platform-Android-3DDC84?logo=android&logoColor=white)](#platform-dan-kompatibilitas)
[![Flutter](https://img.shields.io/badge/Flutter-3.32+-02569B?logo=flutter&logoColor=white)](https://flutter.dev/)
[![Firebase](https://img.shields.io/badge/Firebase-Spark-FFCA28?logo=firebase&logoColor=black)](https://firebase.google.com/)
[![Status](https://img.shields.io/badge/Status-Dalam_Pengembangan-F5A524)](#status-dan-roadmap)

<p><strong>Purpose:</strong> membantu pendamping, keluarga, peneliti, dan pengembang memantau, memvalidasi, serta mengelola kacamata pintar SIGAP-NETRA dari jaringan mana pun, tanpa mengorbankan fungsi utama perangkat yang tetap bekerja luring.</p>

</div>

> **Cuplikan aplikasi menyusul.** Tiga halaman (Beranda, Validasi, dan Riwayat) akan didokumentasikan setelah aplikasi terhubung dengan alat asli.

## Daftar Isi

- [Platform dan Kompatibilitas](#platform-dan-kompatibilitas)
- [Download APK (Menyusul)](#download-apk-menyusul)
- [Tentang SIGAP-NETRA](#tentang-sigap-netra)
- [Fitur Utama](#fitur-utama)
- [Teknologi](#teknologi)
- [Arsitektur dan Struktur Proyek](#arsitektur-dan-struktur-proyek)
- [Prasyarat](#prasyarat)
- [Menjalankan Aplikasi](#menjalankan-aplikasi)
- [Konfigurasi Firebase](#konfigurasi-firebase)
- [Sisi Perangkat (MaixCAM)](#sisi-perangkat-maixcam)
- [Testing dan Quality Check](#testing-dan-quality-check)
- [Build dan Distribusi](#build-dan-distribusi)
- [Keamanan dan Privasi Data](#keamanan-dan-privasi-data)
- [Status dan Roadmap](#status-dan-roadmap)
- [Dokumentasi](#dokumentasi)
- [Kontributor](#kontributor)
- [Lisensi](#lisensi)

## Platform dan Kompatibilitas

| Platform | Status | Catatan |
| --- | --- | --- |
| Android | Platform utama | Target pengujian dan distribusi utama |
| Windows | Pengembangan | Dipakai untuk memeriksa layout desktop saat pengembangan |
| iOS | Kode kompatibel | `firebase_options.dart` iOS dan pengujian Google Sign-In masih memerlukan macOS/Xcode |
| Web | Belum dikonfigurasi | `firebase_options.dart` web belum dibuat |

Nama aplikasi yang tampil adalah **SIGAP-NETRA**. Package Android teknis saat ini `com.example.sigap_netra_app` dan akan ditinjau sebelum rilis publik.

## Download APK (Menyusul)

APK belum dipublikasikan. Unduhan akan tersedia setelah aplikasi dinyatakan siap rilis.

Rencana isi bagian ini saat APK tersedia:

| Detail rilis | Nilai |
| --- | --- |
| Versi | Menyusul |
| Format | APK Android |
| Ukuran | Menyusul |
| Minimum Android | Menyusul |
| Package | `com.example.sigap_netra_app` (sementara) |
| SHA-256 | Menyusul |

Setelah APK dirilis, cara instalasi dan verifikasi integritas file akan ditambahkan di sini. Sampai saat itu, jalankan dari source dengan langkah di [Menjalankan Aplikasi](#menjalankan-aplikasi).

## Tentang SIGAP-NETRA

SIGAP-NETRA adalah sistem kacamata pintar yang membantu penyandang tunanetra mengenali **uang** dan **teks/menu**, lalu menyampaikan hasilnya lewat suara. Aplikasi ini adalah **pendamping** untuk orang yang mendampingi pengguna kacamata: keluarga, pendamping, peneliti, atau pengembang.

Aplikasi ini **bukan** antarmuka utama bagi penyandang tunanetra. Antarmuka pendamping menampilkan status perangkat, bacaan terbaru, antrean validasi, riwayat, log koneksi, dan kontrol perangkat.

### Untuk siapa

- **Pendamping dan keluarga** yang ingin memantau alat dan memvalidasi hasil bacaan.
- **Peneliti** yang mengumpulkan data kebenaran lapangan (cocok/tidak cocok).
- **Pengembang dan teknisi** yang memerlukan log koneksi dan kontrol perangkat dari jarak jauh.

### Cara kerja singkat

```text
MaixCAM membaca uang / teks
        │
        ▼
Firestore: devices/{deviceId}/detections · events · commands
        │
        ▼
Aplikasi pendamping (streaming realtime)
        │  validasi · kontrol · QR Wi-Fi
        ▼
Perangkat menjalankan perintah dan mengirim status
```

Prinsip utama: **safety first, cloud second**. Fungsi inti perangkat (mendeteksi lalu berbicara) harus tetap bekerja tanpa internet. Cloud hanya untuk telemetri dan pemantauan, bukan syarat keselamatan pengguna.

## Fitur Utama

| Fitur | Ringkasan |
| --- | --- |
| Autentikasi | Email/kata sandi, Google Sign-In, tamu, reset sandi, sesi tersimpan |
| Onboarding | Tiga halaman pengenalan, tampil sekali per instalasi |
| Pemantauan realtime | Status perangkat, bacaan terbaru, aktivitas, dan ringkasan antrean |
| Notifikasi lokal | Pembacaan baru saat aplikasi aktif; isi OCR tidak pernah ditampilkan |
| Validasi | Cocok / Tidak cocok, dapat diurungkan; hanya tiga field validasi yang ditulis |
| Riwayat & statistik | Daftar per hari, filter, pencarian halaman, hapus, reset validasi, grafik akurasi |
| Ekspor CSV | Maksimal 500 baris terbaru sesuai filter, dengan persetujuan sebelum berbagi |
| Log koneksi | Event realtime dan berhalaman per severity, plus riwayat perintah |
| Kontrol jarak jauh | Sinkronkan, ucapkan teks, atur volume, mulai ulang, pasang ulang Wi-Fi |
| QR Wi-Fi | Kredensial jaringan dikirim ke perangkat lewat QR; sandi tidak disimpan |
| Berbagi hasil | Ringkasan teks/kartu dengan peringatan privasi dan persetujuan eksplisit |
| Pengaturan | Akun, privasi, notifikasi, mode pengembang, sumber data, dan versi |
| Mode pengembang | Seluruh aplikasi dapat dicoba tanpa Firebase dan tanpa perangkat keras |
| Banner cache/offline | Menandai data Firestore dari cache agar angka lama tidak disangka terbaru |

## Teknologi

| Komponen | Teknologi | Peran |
| --- | --- | --- |
| Framework | Flutter 3.32+ | Android, iOS, dan desktop dari satu codebase |
| Bahasa | Dart 3.8+ | UI, domain, dan data layer |
| State management | Riverpod 3 | `Notifier`, `AsyncNotifier`, `StreamProvider`, dependency injection |
| Navigasi | go_router 17 | Shell empat tab, redirect auth, dan route anak |
| Autentikasi | Firebase Authentication | Email/kata sandi, Google Sign-In, tamu |
| Database | Cloud Firestore | Telemetri perangkat, pembacaan, event, dan perintah realtime |
| Notifikasi | flutter_local_notifications | Notifikasi lokal saat aplikasi aktif (tanpa FCM) |
| Berbagi | share_plus | Ringkasan hasil dan ekspor CSV |
| QR | qr_flutter | Menampilkan payload Wi-Fi untuk dipindai perangkat |
| Format | intl | Format angka dan tanggal Bahasa Indonesia |
| Penyimpanan lokal | shared_preferences | Preferensi, onboarding, mode pengembang |
| File | path_provider | Berkas sementara untuk ekspor sebelum dibagikan |
| Nilai & model | equatable | Kesetaraan entity dan state |

Backend sengaja ditargetkan ke **Firebase Spark (gratis)**. Fitur yang membutuhkan Blaze (Cloud Functions, pengiriman FCM dari server) tidak dipakai.

## Arsitektur dan Struktur Proyek

```text
sigap_netra_app/
├── android/  ios/  windows/            # Konfigurasi platform
├── assets/                            # Font, gambar, branding ikon/splash
├── device/                            # Klien cloud MaixCAM (MaixPy/Python)
│   ├── sigap_cloud.py                 # Auth, heartbeat, deteksi, polling perintah
│   └── config.example.py              # Template konfigurasi; config.py tidak pernah di-commit
├── docs/                              # Spesifikasi UI, skema, protokol perangkat
├── firebase/                          # Rules, indexes, dan test emulator
├── lib/
│   ├── main.dart                      # Bootstrap Firebase, preferensi, graf repository
│   ├── app.dart                       # MaterialApp.router, tema, koordinator notifikasi
│   ├── firebase_options.dart           # Konfigurasi FlutterFire (Android)
│   ├── core/                          # Konstanta, error, router, tema, widget bersama
│   ├── l10n/                          # app_id.arb: seluruh teks UI Bahasa Indonesia
│   └── features/                      # Per fitur: domain · data · presentation
├── test/                              # Unit, widget, dan golden test
├── AGENTS.md  PRD.md  progress.md      # Aturan kerja, kebutuhan produk, jurnal
└── pubspec.yaml
```

### Pola layer setiap fitur

```text
feature/
├── domain/                        # Murni Dart: entity, kontrak repository, use case
│   ├── entities/
│   ├── repositories/
│   └── usecases/
├── data/                          # Satu-satunya akses Firestore
│   ├── datasources/
│   ├── models/
│   └── repositories/
└── presentation/                  # Widget tidak pernah menyentuh Firestore
    ├── providers/
    ├── screens/
    └── widgets/
```

Prinsip:

- **Domain** tidak mengimpor Flutter atau Firebase.
- **Data** menerjemahkan dokumen Firestore menjadi entity domain.
- **Presentation** membaca provider dan meneruskan aksi ke use case.
- Dependency rule: `presentation → domain ← data`.

State memakai **Riverpod** (`Notifier`, `AsyncNotifier`, `StreamProvider`, `ConsumerWidget`). Navigasi memakai **go_router**. Seluruh string UI ada di `lib/l10n/app_id.arb`, tidak ada yang hardcode di widget.

## Prasyarat

- Flutter SDK stabil (Dart 3.8+).
- Android SDK dan emulator/perangkat Android untuk target utama.
- Firebase CLI dan FlutterFire CLI bila mengubah konfigurasi Firebase.
- Java 21+ hanya bila menjalankan test Security Rules di emulator Firestore.
- Node.js dan npm untuk test rules (`firebase/tests/`).

## Menjalankan Aplikasi

### 1. Ambil source

```bash
git clone <URL_REPOSITORY>
cd sigap_netra_app
```

### 2. Pasang dependency

```bash
flutter pub get
```

### 3. Jalankan

```bash
flutter run
```

Pilih perangkat tertentu bila perlu:

```bash
flutter devices
flutter run -d <device_id>
```

### Mode simulasi (tanpa Firebase, tanpa perangkat)

Nyalakan **Mode pengembang** di layar Pengaturan, lalu jalankan ulang aplikasi. Seluruh data layer memakai `fake_*_data_source.dart`, termasuk perangkat, pembacaan, validasi, riwayat, event, dan perintah. Mode ini dipakai untuk demo dan pengembangan UI.

Catatan: pilihan mode dibaca saat aplikasi start, jadi perubahan toggle berlaku setelah aplikasi dimulai ulang.

### Mode Firebase

Dengan Mode pengembang mati dan Firebase berhasil diinisialisasi, aplikasi memakai data live. Lihat [Konfigurasi Firebase](#konfigurasi-firebase).

## Konfigurasi Firebase

Project Firebase yang dipakai: **`sigap-netra`**.

- `lib/firebase_options.dart` sudah tersedia untuk Android.
- `android/app/google-services.json` sudah tersedia.
- Aktifkan provider yang dipakai: **Email/Password**, **Google**, dan **Anonymous** (tamu) di Firebase Console.
- Daftarkan SHA-1/SHA-256 untuk Google Sign-In sesuai keystore yang dipakai.

Deploy Security Rules dan indeks:

```bash
firebase deploy --only firestore:rules,firestore:indexes
```

Cloud Firestore memakai struktur per perangkat:

```text
devices/{deviceId}
devices/{deviceId}/detections/{detectionId}
devices/{deviceId}/media/{detectionId}
devices/{deviceId}/events/{eventId}
devices/{deviceId}/commands/{commandId}
```

Detail lengkap ada di [`docs/firestore_schema.md`](docs/firestore_schema.md).

> `firebase_options.dart` dan `google-services.json` adalah **identifier, bukan rahasia** (begitu pula `GoogleService-Info.plist` bila nanti ditambahkan untuk iOS). Keamanan data bersandar pada `firebase/firestore.rules`. **Jangan pernah commit** kredensial alat (`device/config.py`), service-account JSON, atau file `.env`.

## Sisi Perangkat (MaixCAM)

Klien cloud perangkat ada di `device/`:

- `sigap_cloud.py`: login perangkat, heartbeat, unggah pembacaan, polling perintah.
- `config.example.py`: template `project_id` dan akun perangkat.

Salin template menjadi `config.py` secara lokal dan isi kredensial sendiri. **`config.py` tidak pernah di-commit.** Firmware penuh (deteksi, OCR, audio, simulator) belum ada di repo ini; aturan di `AGENTS.md` berlaku untuk `device/` sampai ada `device/AGENTS.md`.

## Testing dan Quality Check

Analisis statis:

```bash
flutter analyze
```

Test suite Flutter:

```bash
flutter test
```

Status per 9 Desember 2026:

```text
flutter analyze → No issues found
flutter test    → 457 lulus
```

Security Rules diuji lewat emulator Firestore, **29 test** (butuh `firebase` CLI, Node.js, dan **Java 21+**; `firebase-tools` 15 menolak Java di bawah 21):

```bash
cd firebase/tests && npm install && cd ../..
firebase emulators:exec --only firestore --project demo-sigap-netra "node --test firebase/tests/rules.test.mjs"
```

Cakupan test mencakup use case domain, repository data, provider, widget layar utama, golden layout, aturan akses Firestore, dan regresi UI penting.

## Build dan Distribusi

Build debug untuk pengujian:

```bash
flutter build apk --debug
```

Output:

```text
build/app/outputs/flutter-apk/app-debug.apk
```

Build release:

```bash
flutter build apk --release
```

Sebelum rilis publik, dua hal masih harus diselesaikan pemilik proyek:

1. **Package ID final** (saat ini `com.example.sigap_netra_app`) beserta pendaftaran ulang aplikasi Firebase dan SHA-1.
2. **Release keystore**; konfigurasi build saat ini masih memakai debug signing.

APK hasil build belum dipublikasikan. Tautan unduh akan ditambahkan ke [Download APK](#download-apk-menyusul) setelah rilis.

## Keamanan dan Privasi Data

- **Tanpa video, audio, GPS, atau gambar resolusi penuh.** Satu-satunya data gambar adalah thumbnail JPEG kecil (≤ 200 KB) dari pembacaan uang/teks, dan hanya bila `settings.uploadThumbnails` diaktifkan lewat dialog consent (default mati).
- **Teks OCR dibatasi 500 karakter** dan dapat memuat informasi pribadi; berbagi selalu lewat dialog persetujuan.
- Firestore Rules bersifat deny-by-default: anggota perangkat dapat membaca, perangkat hanya menulis koleksi miliknya, dan aplikasi hanya boleh membuat `commands`, mengubah tiga field validasi, serta menghapus `detections` + `media` pasangannya.
- Kata sandi diproses Firebase Authentication dan tidak pernah disimpan di Firestore.
- Kredensial alat, token, dan service account tidak pernah masuk repository.
- Data dari cache Firestore ditandai banner "Mode luring" agar tidak disangka terbaru.

## Status dan Roadmap

### Sudah tersedia di aplikasi

- Autentikasi, onboarding, shell empat tab, dan pengaturan.
- Pemantauan perangkat dan pembacaan realtime, notifikasi lokal.
- Validasi, riwayat, statistik, ekspor CSV, dan log koneksi.
- Kontrol jarak jauh, QR Wi-Fi, berbagi hasil, dan banner cache/offline.
- Security Rules + indeks Firestore, dokumentasi produk, serta test suite Flutter dan emulator.

### Berikutnya

- Release signing dan package ID final.
- Uji end-to-end dengan perangkat fisik (termasuk TalkBack).
- Verifikasi payload QR Wi-Fi terhadap firmware lama.
- Deploy rules batas thumbnail 200 KB ke project produksi.
- Mekanisme retensi otomatis 30 hari.

### Nanti (P2)

- Multi-perangkat penuh di UI.
- TTS di aplikasi.
- Ekspor PDF.
- Push notification (butuh Blaze).
- Mode Lokal dan versi web.

## Dokumentasi

| Dokumen | Isi |
| --- | --- |
| `PRD.md` | Kebutuhan produk, prioritas P0/P1/P2, acceptance criteria, roadmap |
| `AGENTS.md` | Aturan kerja kontributor dan agen AI (arsitektur, privasi, git) |
| `docs/ui_spec.md` | Spesifikasi UI per layar dan design token |
| `docs/firestore_schema.md` | Definisi tunggal koleksi, field, dan tipe Firestore |
| `docs/device_protocol.md` | Komunikasi MaixCAM dengan Firestore dan QR Wi-Fi |
| `progress.md` | Jurnal pekerjaan selesai (entri terbaru di atas) |

## Kontributor

- **Tim SIGAP-NETRA**
- Owner: **Andre** (divisi pemrograman)

## Lisensi

Lisensi belum ditentukan. Gunakan kode dan aset proyek ini hanya dengan izin pemilik proyek.
