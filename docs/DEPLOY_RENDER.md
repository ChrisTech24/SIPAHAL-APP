# Panduan Deploy `sipahal-api` ke Render (Gratis, Online 24 Jam)

Agar aplikasi SIPAHAL dapat diakses dari HP mana saja (paket data / Wi-Fi berbeda) tanpa hotspot lokal dan tanpa PC menyala, deploy folder `sipahal-api` ke **Render** dengan database cloud gratis permanen.

## 1. Siapkan Database Cloud Gratis Permanen
Pilih salah satu penyedia gratis tanpa kartu kredit:
- **MySQL gratis:** [Aiven Free MySQL](https://aiven.io/) atau [TiDB Cloud Serverless](https://tidbcloud.com/) (`DB_CONNECTION=mysql`)
- **PostgreSQL gratis:** [Neon](https://neon.tech/) (`DB_CONNECTION=pgsql`)

Catat detail koneksi yang diberikan:
- `DB_HOST`
- `DB_PORT` (MySQL biasanya `3306`/`4000`/custom Aiven, PostgreSQL `5432`)
- `DB_DATABASE`
- `DB_USERNAME`
- `DB_PASSWORD`
- Jika penyedia mewajibkan SSL (mis. TiDB Cloud / Aiven / Neon), pastikan variabel SSL diset (`MYSQL_ATTR_SSL_CA=/etc/ssl/certs/ca-certificates.crt` untuk MySQL atau `DB_SSLMODE=require` untuk PostgreSQL).

## 2. Deploy Laravel ke Render
1. Push perubahan terbaru repo ke GitHub.
2. Masuk ke [render.com](https://render.com) (login pakai GitHub) → klik **New +** → **Web Service**.
3. Pilih repository **`SIPAHAL-APP`** lalu isi:
   - **Name:** `sipahal-api` (bebas, nanti jadi URL `https://sipahal-api.onrender.com`)
   - **Root Directory:** `sipahal-api`
   - **Language / Runtime:** `Docker`
   - **Instance Type:** `Free`
4. Tambahkan **Environment Variables** berikut di Render:
   ```env
   APP_NAME=SIPAHAL
   APP_ENV=production
   APP_DEBUG=false
   APP_KEY=base64:ISI_DARI_PHP_ARTISAN_KEY_GENERATE_SHOW
   APP_URL=https://sipahal-api.onrender.com
   APP_TIMEZONE=Asia/Jakarta
   PHOTO_STORAGE_MODE=database
   RUN_MIGRATIONS=true
   LOG_CHANNEL=stderr
   CACHE_STORE=file
   SESSION_DRIVER=file
   QUEUE_CONNECTION=sync

   DB_CONNECTION=mysql
   DB_HOST=...
   DB_PORT=...
   DB_DATABASE=...
   DB_USERNAME=...
   DB_PASSWORD=...
   ```
   *(Untuk `APP_KEY`, jalankan `php artisan key:generate --show` di PC Anda lalu salin hasilnya. Jangan pakai `APP_KEY` lokal jika ingin terpisah.)*
5. Klik **Create Web Service** dan tunggu build selesai (±3–5 menit).
6. Saat container menyala, `docker/start.sh` otomatis menjalankan `php artisan migrate --force` dan `php artisan db:seed --force` sehingga seluruh 6 area & 14 akun langsung siap.
7. Uji di browser: buka `https://sipahal-api.onrender.com/api/areas` — jika muncul JSON 6 wilayah, backend sudah online 24 jam!

## 3. Arahkan Flutter ke URL Render & Build APK Final
1. Ubah `_defaultApiBaseUrl` di `apk_sipahal/lib/data/app_store.dart` menjadi:
   ```dart
   static const _defaultApiBaseUrl = 'https://sipahal-api.onrender.com/api';
   ```
2. Build APK final 1 kali:
   ```powershell
   cd apk_sipahal
   flutter build apk --release
   ```
3. Bagikan `build/app/outputs/flutter-apk/app-release.apk` ke seluruh tim — semua HP langsung terhubung ke server online yang sama dari jaringan apa pun.
