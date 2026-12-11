# SIPAHAL Phase 4 — Security Checklist (MASVS-lite)

## Authentication

- [x] Login menggunakan email dan password.
- [x] Password diproses menggunakan hashing Laravel.
- [x] API menggunakan token Laravel Sanctum.
- [x] User nonaktif ditolak saat login.
- [ ] Kebijakan password production ditinjau dan didokumentasikan.

## Authorization and Area Isolation

- [x] Warga hanya melihat laporan miliknya.
- [x] Admin difilter berdasarkan area.
- [x] Petugas hanya melihat tugas yang ditugaskan kepadanya.
- [x] Assignment lintas area ditolak backend.
- [x] Petugas yang bukan penerima tugas tidak dapat memulai tugas.
- [x] Petugas yang bukan penerima tugas tidak dapat menyelesaikan tugas.
- [ ] Automated authorization tests khusus area ditambahkan.

## Data and Transport Protection

- [ ] Production API menggunakan HTTPS.
- [ ] `APP_DEBUG=false` pada production.
- [ ] Kredensial production tidak ditulis di source code.
- [ ] File `.env` tidak dipublikasikan.
- [ ] Akses database tidak dibuka langsung ke internet.
- [ ] Backup database production dijadwalkan.

## Upload Security

- [ ] Tipe file upload dibatasi secara eksplisit.
- [ ] Ukuran file upload dibatasi di production.
- [ ] Nama/path file ditentukan server.
- [ ] Folder upload tidak dapat mengeksekusi script.
- [ ] Akses foto yang bersifat privat ditinjau.

## Release and Device Security

- [x] APK release berhasil dibuat.
- [ ] APK production ditandatangani dengan keystore release yang dikelola aman.
- [ ] Keystore tidak dimasukkan ke repository.
- [ ] APK diuji pada perangkat target.
- [ ] Log debug dan data sensitif tidak tampil pada production.

## Push Notification

- [ ] FCM production difinalisasi.
- [ ] Token perangkat disimpan dengan aman.
- [ ] Notification dikirim hanya ke admin area yang sesuai.
- [ ] Logout menghapus atau menonaktifkan token perangkat.
