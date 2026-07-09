# E-Ticketing Helpdesk Mobile Apps

Implementasi Flutter sesuai **Software Requirement Specification Mobile Apps 2.0.0**.

## Akun Demo

- Admin: `admin` / `password`
- Helpdesk: `helpdesk` / `password`
- User: `user` / `password`

## Fitur SRS 2.0.0

- Splash, login, register, forgot password, dashboard, list tiket, detail tiket, tracking tiket, create tiket, notification, profile, setting, dark/light mode.
- Role authorization: pengguna, helpdesk, admin.
- Pengguna: membuat tiket, melihat tiket sendiri, komentar, tracking, statistik, notifikasi.
- Helpdesk: membuat tiket, melihat/menangani tiket yang ditugaskan, update status, komentar, menutup tiket, statistik assigned ticket.
- Admin: membuat tiket, melihat semua tiket, assign helpdesk, update status, komentar, delete tiket, mengelola pengguna/nonaktif pengguna, statistik sistem.
- Mock Authentication Service, Ticket Service, Notification Service, Dashboard Service, dan History Service di sisi client.

## Menjalankan

```bash
flutter pub get
flutter run
```

Untuk Android:

```bash
flutter create --platforms=android .
flutter run -d <device-id>
```
