# Backend REST API (PHP + MySQL)

Backend ini menjembatani aplikasi Flutter dengan database MySQL. Flutter
**tidak** konek langsung ke MySQL (tidak aman & tidak didukung resmi untuk
mobile) — alurnya:

```
Flutter (MySqlTicketRepository) --HTTP JSON--> PHP REST API --PDO--> MySQL
```

## 1. Import database

Buka phpMyAdmin / MySQL Workbench, lalu jalankan file:

```
database/e_ticketing_helpdesk_mysql.sql
```

Ini akan membuat database `e_ticketing_helpdesk` beserta seluruh tabel,
index, view, dan data contoh.

## 2. Perbaiki password akun demo

Hash password di file `.sql` hanya placeholder. Jalankan sekali:

```bash
php backend/scripts/seed_demo_users.php
```

atau buka di browser:

```
http://localhost/e_ticketing_helpdesk/backend/scripts/seed_demo_users.php
```

Setelah ini semua akun demo (`admin`, `helpdesk`, `support`, `user`) bisa
login dengan password: `password`.

## 3. Jalankan backend

### Opsi A — XAMPP/Laragon (paling mudah)

1. Copy/symlink seluruh folder project ini ke `htdocs` (XAMPP) atau `www`
   (Laragon), misalnya jadi `htdocs/e_ticketing_helpdesk`.
2. Sesuaikan kredensial DB di `backend/config/database.php` jika perlu
   (default: host `127.0.0.1`, user `root`, password kosong).
3. Nyalakan Apache & MySQL dari control panel XAMPP/Laragon.
4. Tes endpoint di browser:
   `http://localhost/e_ticketing_helpdesk/backend/api/tickets.php`
   Jika berhasil, akan muncul JSON array berisi data tiket.

### Opsi B — PHP built-in server

```bash
cd backend
php -S localhost:8000
```

Endpoint bisa diakses di `http://localhost:8000/api/tickets.php`.

## 4. Sambungkan Flutter ke backend

Edit `lib/core/api_config.dart` dan sesuaikan `baseUrl` dengan opsi yang
dipakai di atas (lihat komentar di file tersebut untuk Android
emulator/HP fisik/desktop).

## Daftar endpoint

| Method | Path                              | Keterangan                       |
|--------|------------------------------------|-----------------------------------|
| POST   | /api/auth/login.php               | Login (identity + password)       |
| POST   | /api/auth/register.php            | Registrasi user baru              |
| POST   | /api/auth/reset_password.php      | Validasi email untuk reset        |
| GET    | /api/users.php                    | Daftar semua user                 |
| PUT    | /api/users.php                    | Update user (mis. aktif/nonaktif) |
| GET    | /api/tickets.php                  | Daftar semua tiket + relasinya    |
| POST   | /api/tickets.php                  | Buat tiket baru                   |
| PUT    | /api/tickets.php                  | Update tiket/komentar/histori     |
| GET    | /api/notifications.php?user_id=.. | Notifikasi milik satu user        |

## Catatan keamanan

Ini implementasi untuk kebutuhan tugas/demo. Untuk produksi, tambahkan
minimal: validasi token JWT yang sesungguhnya (saat ini token hanya string
acak, belum diverifikasi ulang oleh endpoint lain), rate limiting, dan
HTTPS.
