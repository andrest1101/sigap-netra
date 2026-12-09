# TODO — Finalisasi SIGAP-NETRA App

Terakhir diperbarui: 9 Desember 2026

Daftar kerja yang belum selesai. Bagian yang sudah beres disimpan sebagai
konteks agar tidak dikerjakan ulang.

## Sudah selesai

- [x] Firebase project `sigap-netra` aktif.
- [x] Aplikasi Android `id.sigapnetra.companion` terdaftar di Firebase.
- [x] `google-services.json` diperbarui.
- [x] Authentication: Email/Password, Google, dan Anonymous aktif.
- [x] Akun perangkat dan akun owner dibuat.
  - Perangkat: `vDjFWdzyodYwD2EVuyRMBL8Wdzu2`
  - Owner: `mwDRE0PeDgd5wWDsqs57KYjgfge2`
- [x] SHA debug ditambahkan di Firebase Console.
- [x] Firestore rules dan indexes di-deploy.
- [x] Package ID Android diselaraskan ke `id.sigapnetra.companion`
      (`applicationId`, `MainActivity`, `firebase_options.dart`).

## Besok: perangkat dan pairing

- [ ] Isi `device/config.py` di MaixCAM dari `device/config.example.py`:
      `project_id`, `api_key`, `device_id`, `device_email`, `device_password`,
      `name`, `model`, `firmware_version`. Jangan pernah commit file ini.
- [ ] Jalankan alat sekali agar dokumen `devices/{deviceId}` terbentuk.
- [ ] Di Firebase Console, buka `devices/{deviceId}` lalu isi:
      `members: { "<UID-owner>": "owner" }`, pastikan `authUid` = UID akun
      perangkat, dan `settings` berisi `uploadThumbnails` + `uploadText`.
- [ ] Pastikan `device_id` final dan tidak diubah setelah dipakai.
- [ ] Uji login owner di aplikasi: perangkat muncul, bacaan masuk, validasi
      tersimpan, log dan perintah berjalan.
- [ ] Tingkatkan hasil pembacaan dari MaixCAM (sesi terpisah).

## Sebelum rilis

- [ ] Buat release keystore, simpan `key.properties` + keystore di luar repo.
- [ ] Ubah `android/app/build.gradle.kts` dari debug signing ke release signing.
- [ ] Daftarkan SHA-1/SHA-256 release (dan Play App Signing bila ada) di
      Firebase Console, lalu unduh ulang `google-services.json`.
- [ ] `flutter build appbundle --release` dan uji APK/AAB rilis di perangkat.
- [ ] Verifikasi payload QR Wi-Fi terhadap firmware lama.
- [ ] Uji TalkBack dan alur fisik end-to-end.
- [ ] Putuskan mekanisme retensi otomatis 30 hari.

## Dokumentasi README

- [ ] Tambahkan cuplikan tiga halaman (Beranda, Validasi, Riwayat) setelah
      terhubung alat asli.
- [ ] Isi tabel Download APK (versi, ukuran, minimum Android, SHA-256) setelah
      rilis, lalu ganti placeholder di `README.md`.
- [ ] Perbarui status roadmap setelah release signing selesai.

## Opsional / menyusul

- [ ] Selaraskan bundle ID iOS/macOS (`com.example.sigapNetraApp`) dan
      konfigurasi Firebase iOS.
- [ ] Perbarui `linux/CMakeLists.txt` bila target Linux dipakai serius.
- [ ] Hapus aplikasi Android lama yang masih menunggu penghapusan di Firebase.
- [ ] Bersihkan `firebase.json` komentar lama yang menyebut project belum
      terhubung.
