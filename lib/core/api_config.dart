/// Konfigurasi alamat backend REST API (PHP + MySQL).
///
/// Lihat `backend/README.md` untuk cara menjalankan backend-nya.
///
/// Ganti [baseUrl] sesuai environment tempat Anda menjalankan aplikasi:
/// - Emulator Android      : http://10.0.2.2/e_ticketing_helpdesk/backend/api
/// - iOS Simulator/desktop : http://localhost/e_ticketing_helpdesk/backend/api
/// - HP fisik (1 jaringan WiFi dengan komputer server)
///   : http://<IP-LOKAL-KOMPUTER>/e_ticketing_helpdesk/backend/api
///   (cari IP lokal dengan `ipconfig` di Windows atau `ifconfig` di Mac/Linux)
class ApiConfig {
  static const String baseUrl =
      'http://10.0.2.2/e_ticketing_helpdesk/backend/api';
}
