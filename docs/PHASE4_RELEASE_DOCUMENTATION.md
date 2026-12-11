# SIPAHAL Phase 4 — Release Candidate Documentation

## 1. Informasi Release

- Nama aplikasi: SIPAHAL
- Phase: Phase 4
- Release candidate: RC1
- Versi Flutter: `1.0.0+1`
- Target platform: Android
- Tipe build: Release APK
- Backend: Laravel REST API
- Database: MySQL
- Autentikasi: Laravel Sanctum
- Status: Release candidate teruji pada lingkungan development dan perangkat Android

> Catatan: deployment production belum difinalisasi. API yang digunakan saat pengujian dapat berupa server lokal yang dibuka melalui ngrok. URL tersebut bukan URL production permanen.

## 2. Arsitektur Sistem

```text
Flutter Android APK
        |
        | REST API melalui HTTP/HTTPS
        v
Laravel API
        |
        v
MySQL
```

Komponen utama:

- `apk_sipahal/`: aplikasi Flutter.
- `sipahal-api/`: backend Laravel.
- MySQL: penyimpanan user, area, laporan, histori, dan token.

## 3. Fitur Phase 4

### Laporan dan lokasi

- Warga dapat membuat laporan.
- Laporan menyimpan kota, kecamatan, jalan, patokan, latitude, longitude, dan area.
- Warga dapat mengunggah foto laporan.
- Foto laporan dapat dibuka dalam tampilan lebih besar pada halaman detail.
- Peta digunakan untuk memilih titik lokasi.

### Role dan area

- Role yang tersedia: warga, admin, dan petugas.
- Admin hanya melihat dan mengelola laporan di area sendiri.
- Admin hanya melihat petugas di area sendiri.
- Petugas hanya melihat tugas yang ditugaskan kepadanya.
- Penugasan petugas lintas area ditolak oleh backend.
- Petugas yang bukan penerima tugas tidak dapat memulai atau menyelesaikan tugas tersebut.

### Alur pekerjaan

```text
Warga membuat laporan
    -> Admin memverifikasi atau menolak
    -> Admin menugaskan petugas satu area
    -> Petugas memulai pekerjaan
    -> Petugas menyelesaikan pekerjaan
    -> Petugas dapat mengirim catatan dan foto bukti
```

### Pembaruan admin

- Admin melakukan pemeriksaan laporan baru secara berkala ketika halaman admin aktif.
- Mekanisme saat ini menggunakan polling, bukan push notification penuh.
- Delay dapat dipengaruhi interval polling, waktu respons API, jaringan, dan kondisi aplikasi.

## 4. Struktur Database Utama

Database menggunakan MySQL dengan tabel utama:

- `users`
- `areas`
- `reports`
- `report_histories`
- `personal_access_tokens`

Field area dan lokasi utama:

- `users.area_id`
- `reports.area_id`
- `reports.city`
- `reports.district`
- `reports.street`
- `reports.landmark`
- `reports.latitude`
- `reports.longitude`

## 5. Endpoint API Utama

- `POST /api/auth/login`
- `POST /api/auth/logout`
- `GET /api/auth/me`
- `POST /api/auth/register`
- `GET /api/areas`
- `GET /api/officers`
- `GET /api/reports`
- `POST /api/reports`
- `POST /api/reports/upload`
- `PATCH /api/reports/{id}/verify`
- `PATCH /api/reports/{id}/reject`
- `PATCH /api/reports/{id}/assign`
- `PATCH /api/reports/{id}/start`
- `PATCH /api/reports/{id}/complete`

## 6. Konfigurasi Development

Contoh konfigurasi development saat database MySQL berjalan lokal:

```env
DB_CONNECTION=mysql
DB_DATABASE=sipahal_db
DB_HOST=127.0.0.1
DB_PORT=3306
DB_USERNAME=root
DB_PASSWORD=
```

Jalankan backend:

```powershell
cd D:\SIPAHAL-APP\sipahal-api
php artisan serve --host=0.0.0.0 --port=8000
```

Jalankan aplikasi Flutter:

```powershell
cd D:\SIPAHAL-APP\apk_sipahal
flutter run
```

Untuk akses dari luar jaringan lokal saat testing, ngrok dapat diarahkan ke port `8000`. URL ngrok harus memiliki suffix `/api` saat digunakan oleh Flutter.

## 7. Build Release

Perintah build:

```powershell
cd D:\SIPAHAL-APP\apk_sipahal
flutter clean
flutter pub get
flutter analyze
flutter build apk --release
```

Output APK:

```text
apk_sipahal/build/app/outputs/flutter-apk/app-release.apk
```

Nama file distribusi dapat diubah menjadi:

```text
SIPAHAL-Phase4-RC1.apk
```

Mengganti nama file APK tidak mengubah isi aplikasi.

## 8. Verifikasi yang Sudah Dilakukan

- [x] `dart format lib` berhasil memeriksa 18 file Dart; 1 file mengalami penyesuaian format.
- [x] `flutter analyze` berhasil dengan hasil `No issues found!`.
- [x] `php artisan test` berhasil: 11 test passed dan 80 assertions.
- [x] APK release berhasil dibangun.
- [x] Migration database Phase 4 diverifikasi berstatus `Ran`.
- [x] Database MySQL `sipahal_db` aktif dan dapat diakses pada port `3306`.
- [x] Endpoint `GET /api/areas` berhasil diakses secara lokal dan melalui ngrok.
- [x] Endpoint `POST /api/auth/login` berhasil diuji secara lokal dan melalui ngrok.
- [x] Login berhasil menghasilkan token Laravel Sanctum.
- [x] Pembatasan area dan assignment diterapkan serta diuji pada backend.
- [x] Aplikasi Android berhasil diuji pada perangkat HP dengan backend lokal/ngrok.

## 9. Hasil Pengujian Manual Aplikasi

Pengujian aplikasi HP telah diselesaikan pada lingkungan development. Alur utama yang diuji:

### Warga

- [x] Login sebagai warga.
- [x] Membuat laporan dengan foto.
- [x] Mengisi kota, kecamatan, jalan, dan patokan.
- [x] Memilih titik peta.
- [x] Memastikan laporan tersimpan.

### Admin

- [x] Login sebagai admin area A.
- [x] Melihat laporan area A.
- [x] Memverifikasi laporan.
- [x] Melihat petugas area A.
- [x] Menugaskan petugas area A.
- [x] Memastikan laporan baru muncul otomatis melalui polling.

### Petugas

- [x] Login sebagai petugas.
- [x] Melihat tugas sendiri.
- [x] Memulai tugas.
- [x] Mengisi catatan pekerjaan.
- [x] Mengunggah foto bukti.
- [x] Menyelesaikan tugas.

### Isolasi area

- [x] Admin area A tidak dapat mengelola laporan area B.
- [x] Admin area A tidak dapat menugaskan petugas area B.
- [x] Petugas area B tidak dapat menyelesaikan tugas petugas area A.

## 10. Known Limitations

- Push notification Android penuh dengan FCM belum difinalisasi.
- Notifikasi admin saat ini masih mengandalkan polling ketika halaman admin aktif.
- URL ngrok bersifat sementara dan dapat berubah.
- Deployment Laravel dan MySQL production belum difinalisasi.
- `APP_DEBUG` dan kredensial database development tidak boleh digunakan pada production.
- Test otomatis sudah mencakup area, ownership, assignment, dan workflow utama; cakupan tambahan dapat ditambahkan jika diperlukan.

## 11. Persyaratan Sebelum Production

- [ ] Hosting/VPS Laravel tersedia.
- [ ] MySQL production tersedia.
- [ ] Domain API HTTPS tersedia.
- [ ] `APP_ENV=production`.
- [ ] `APP_DEBUG=false`.
- [ ] Kredensial database production dibuat khusus.
- [ ] File `.env` tidak dipublikasikan.
- [ ] Storage foto dikonfigurasi di server.
- [ ] Backup database dibuat dan diuji.
- [ ] URL Flutter diarahkan ke domain API tetap.
- [ ] APK production dibuild ulang setelah API final tersedia.
