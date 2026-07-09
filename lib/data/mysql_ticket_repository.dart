import '../core/api_config.dart';
import '../models/app_notification.dart';
import '../models/app_user.dart';
import '../models/ticket.dart';
import 'mappers/app_notification_mapper.dart';
import 'mappers/app_user_mapper.dart';
import 'mappers/ticket_mapper.dart';
import 'rest_ticket_api.dart';
import 'ticket_repository.dart';

/// Implementasi [TicketRepository] yang mengambil & menyimpan data
/// dari/ke database MySQL, lewat REST API PHP di folder `backend/`.
///
/// Aplikasi mobile tidak konek langsung ke MySQL (tidak aman & tidak
/// didukung resmi), sehingga alurnya:
///
/// ```
/// Flutter (repository ini) --HTTP JSON--> PHP REST API --PDO--> MySQL
/// ```
///
/// Sebelum memakai class ini, pastikan:
/// 1. `database/e_ticketing_helpdesk_mysql.sql` sudah di-import ke MySQL.
/// 2. Folder `backend/` sudah dijalankan (lihat `backend/README.md`).
/// 3. `ApiConfig.baseUrl` sudah sesuai environment Anda.
class MySqlTicketRepository implements TicketRepository {
  MySqlTicketRepository({String? baseUrl})
      : _api = RestTicketApi(baseUrl: baseUrl ?? ApiConfig.baseUrl);

  final RestTicketApi _api;

  @override
  Future<List<AppUser>> fetchUsers() async {
    final data = await _api.getRaw('/users.php') as List<dynamic>;
    return data
        .map((item) => appUserFromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<AppUser> login(String identity, String password) async {
    final data = await _api.postRaw('/auth/login.php', {
      'identity': identity,
      'password': password,
    }) as Map<String, dynamic>;
    _api.jwtToken = data['token'] as String?;
    return appUserFromJson(data['user'] as Map<String, dynamic>);
  }

  @override
  Future<AppUser> register({
    required String name,
    required String username,
    required String email,
    required String password,
  }) async {
    final data = await _api.postRaw('/auth/register.php', {
      'name': name,
      'username': username,
      'email': email,
      'password': password,
    }) as Map<String, dynamic>;
    _api.jwtToken = data['token'] as String?;
    return appUserFromJson(data['user'] as Map<String, dynamic>);
  }

  @override
  Future<void> resetPassword(String email) async {
    await _api.postRaw('/auth/reset_password.php', {'email': email});
  }

  @override
  Future<List<Ticket>> fetchTickets() async {
    final data = await _api.getRaw('/tickets.php') as List<dynamic>;
    return data
        .map((item) => ticketFromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<Ticket> createTicket(Ticket ticket) async {
    final data = await _api.postRaw('/tickets.php', ticket.toJson())
        as Map<String, dynamic>;
    return ticketFromJson(data);
  }

  @override
  Future<Ticket> updateTicket(Ticket ticket) async {
    final data = await _api.putRaw('/tickets.php', ticket.toJson())
        as Map<String, dynamic>;
    return ticketFromJson(data);
  }

  @override
  Future<AppUser> updateUser(AppUser user) async {
    final data =
        await _api.putRaw('/users.php', user.toJson()) as Map<String, dynamic>;
    return appUserFromJson(data);
  }

  @override
  Future<List<AppNotification>> fetchNotifications(
    AppUser user,
    List<Ticket> tickets,
  ) async {
    final data = await _api.getRaw(
      '/notifications.php?user_id=${Uri.encodeQueryComponent(user.id)}',
    ) as List<dynamic>;
    return data
        .map((item) => appNotificationFromJson(item as Map<String, dynamic>))
        .toList();
  }
}
