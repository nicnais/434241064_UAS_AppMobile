import '../models/app_notification.dart';
import '../models/app_user.dart';
import '../models/ticket.dart';

abstract class TicketRepository {
  Future<List<AppUser>> fetchUsers();

  Future<AppUser> login(String identity, String password);

  Future<AppUser> register({
    required String name,
    required String username,
    required String email,
    required String password,
  });

  Future<void> resetPassword(String email);

  Future<List<Ticket>> fetchTickets();

  Future<Ticket> createTicket(Ticket ticket);

  Future<Ticket> updateTicket(Ticket ticket);

  Future<AppUser> updateUser(AppUser user);

  Future<List<AppNotification>> fetchNotifications(
      AppUser user, List<Ticket> tickets);
}
