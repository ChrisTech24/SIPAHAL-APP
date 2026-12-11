# SIPAHAL Phase 4 — Automated Test Plan

## Status Verifikasi

Pengujian backend terakhir berhasil dengan hasil **11 test passed** dan **80 assertions**, tanpa test gagal. Cakupan yang telah terverifikasi meliputi endpoint area, login, kepemilikan laporan warga, pembatasan admin berdasarkan area, penolakan assignment lintas area, serta workflow petugas.

## Tujuan

Membuktikan bahwa alur utama SIPAHAL dan pembatasan area berjalan sesuai kebutuhan Phase 4.

## Test yang Harus Ditambahkan

### Authentication

- Login valid berhasil.
- Password salah ditolak.
- User nonaktif ditolak.
- Token dapat digunakan untuk endpoint terlindungi.

### Report Ownership

- Warga dapat membuat laporan.
- Warga hanya melihat laporan miliknya.
- Warga tidak dapat melihat laporan warga lain.

### Area Authorization

- Admin hanya melihat laporan areanya.
- Admin hanya melihat petugas areanya.
- Admin tidak dapat mengelola laporan area lain.
- Admin tidak dapat menugaskan petugas lintas area.

### Officer Workflow

- Petugas melihat tugas yang ditugaskan kepadanya.
- Petugas dapat memulai tugas sendiri.
- Petugas tidak dapat memulai tugas petugas lain.
- Petugas dapat menyelesaikan tugas sendiri.
- Petugas tidak dapat menyelesaikan tugas petugas lain.

### Location and Upload

- Kota, kecamatan, jalan, patokan, latitude, longitude, dan area tersimpan.
- Endpoint upload menerima file yang valid.
- Laporan mengembalikan data lokasi dan foto pada response.

## Perintah Verifikasi

```powershell
cd D:\SIPAHAL-APP\sipahal-api
php artisan test
```

```powershell
cd D:\SIPAHAL-APP\apk_sipahal
flutter analyze
```

## Kriteria Lulus

- Test authentication lulus.
- Test ownership lulus.
- Test area isolation lulus.
- Test assignment lulus dan lintas area ditolak.
- Test officer workflow lulus.
- Test lokasi dan upload lulus.
- Tidak ada error analyzer Flutter.
