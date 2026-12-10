# TODO: Finalisasi SIGAP-NETRA App

Terakhir diperbarui: 10 Desember 2026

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
- [x] SHA debug ditambahkan di Firebase Console (terverifikasi 10 Des 2026:
      fingerprint cocok dengan debug keystore lokal).
- [x] Firestore rules dan indexes di-deploy.
- [x] Package ID Android final: `id.sigapnetra.companion`
      (`applicationId`, `MainActivity`, `firebase_options.dart`).
- [x] `device/config.py` terisi di MaixCAM (tidak pernah di-commit).
- [x] Dokumen `devices/sigap-maixcam-01` terbentuk dan heartbeat aktif.
- [x] `members` (owner + device), `authUid`, dan `settings` terpasang.
- [x] `device_id` final: `sigap-maixcam-01`.
- [x] Login owner di aplikasi berhasil; perangkat muncul dan bacaan masuk.
- [x] Cuplikan tiga halaman tersedia dan dipasang di `README.md`.
- [x] Cuplikan memakai versi teroptimasi
      `assets/images/sigap_netra_presentation.jpg` (207 KB); file asli 3,6 MB
      dikeluarkan dari tracking repo.

## Berikutnya: bukti perintah dan log (app)

- [ ] Kirim **Sinkronkan sekarang** dari layar Kontrol. Pastikan status
      berjalan `pending → sent → acked → done` dan alat benar-benar sinkron.
- [ ] Kirim **Atur volume** dan pastikan level di alat berubah.
- [ ] Kirim **Ucapkan teks** dan pastikan alat mengucapkannya.
- [ ] Kirim **Mulai ulang** (dengan konfirmasi) dan pastikan alat kembali online.
- [ ] Buka **Log koneksi**: event perintah dan hasilnya muncul; tab Kontrol
      memuat riwayat perintah.
- [ ] Bila ada yang gagal: catat langkah reproduksi, lalu perbaiki di app
      (dengan test regresi).

## Sebelum rilis

- [ ] Buat release keystore; simpan `key.properties` + keystore di luar repo.
- [ ] Ganti `android/app/build.gradle.kts` dari debug signing ke release signing.
- [ ] Daftarkan SHA-1/SHA-256 release (dan Play App Signing bila ada) di
      Firebase Console, lalu unduh ulang `google-services.json`.
- [ ] `flutter build appbundle --release` dan uji build rilis di perangkat.
- [ ] Isi tabel **Download APK** di `README.md` (versi, ukuran, minimum Android,
      SHA-256) setelah APK tersedia.
- [ ] Verifikasi payload QR Wi-Fi terhadap firmware lama.
- [ ] Uji TalkBack dan alur fisik end-to-end.
- [ ] Putuskan mekanisme retensi otomatis 30 hari.

## Sisi perangkat (device/)

- [x] Cloud bridge, config, heartbeat, dan dokumen perangkat.
- [ ] Tingkatkan hasil pembacaan MaixCAM (sesi device berjalan): adaptive
      threshold dan fokus sudah; sisa validasi dengan foto asli, gerbang
      kualitas, dan kalibrasi fokus.

## Opsional / menyusul

- [ ] Selaraskan bundle ID iOS/macOS (`com.example.sigapNetraApp`) dan
      konfigurasi Firebase iOS.
- [ ] Perbarui `linux/CMakeLists.txt` bila target Linux dipakai serius.
- [ ] Hapus aplikasi Android lama yang masih menunggu penghapusan di Firebase.
- [ ] Bersihkan komentar lama di `firebase.json` yang menyebut project belum
      terhubung.
