import 'package:flutter/material.dart';

import '../data/ticket_repository.dart';
import '../models/app_notification.dart';
import '../models/app_user.dart';
import '../models/ticket.dart';

class AppController extends ChangeNotifier {
  AppController(this._repository);

  final TicketRepository _repository;

  AppUser? currentUser;
  List<AppUser> users = [];
  List<Ticket> tickets = [];
  List<AppNotification> notifications = [];
  ThemeMode themeMode = ThemeMode.system;
  TicketStatus? ticketFilter;
  int visibleTicketCount = 8;
  bool isBusy = false;
  bool hasBootstrapped = false;
  String? sessionToken;

  Future<void> bootstrap() async {
    users = await _repository.fetchUsers();
    tickets = await _repository.fetchTickets();
    hasBootstrapped = true;
    notifyListeners();
  }

  List<AppUser> get activeHelpdesks {
    return users.where((item) {
      return item.role == UserRole.helpdesk && item.isActive;
    }).toList();
  }

  List<Ticket> get scopedTickets {
    final user = currentUser;
    if (user == null) return [];
    final available = tickets.where((ticket) => !ticket.isDeleted).toList();
    return switch (user.role) {
      UserRole.admin => available,
      UserRole.helpdesk =>
        available.where((ticket) => ticket.assignedToId == user.id).toList(),
      UserRole.user =>
        available.where((ticket) => ticket.requesterId == user.id).toList(),
    };
  }

  List<Ticket> get visibleTickets {
    final filtered = ticketFilter == null
        ? scopedTickets
        : scopedTickets
            .where((ticket) => ticket.status == ticketFilter)
            .toList();
    filtered.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return filtered.take(visibleTicketCount).toList();
  }

  bool get hasMoreTickets {
    final filteredLength = ticketFilter == null
        ? scopedTickets.length
        : scopedTickets.where((ticket) => ticket.status == ticketFilter).length;
    return visibleTicketCount < filteredLength;
  }

  int get unreadNotificationCount {
    return notifications.where((item) => !item.isRead).length;
  }

  Map<TicketStatus, int> get statusStats {
    return {
      for (final status in TicketStatus.values)
        status: scopedTickets.where((ticket) => ticket.status == status).length,
    };
  }

  int get totalTickets => scopedTickets.length;

  Future<String?> login(String identity, String password) async {
    return _guard(() async {
      currentUser = await _repository.login(identity, password);
      sessionToken =
          'mock-jwt-${currentUser!.id}-${DateTime.now().millisecondsSinceEpoch}';
      await _refreshAll();
    });
  }

  Future<String?> register({
    required String name,
    required String username,
    required String email,
    required String password,
  }) async {
    return _guard(() async {
      currentUser = await _repository.register(
        name: name,
        username: username,
        email: email,
        password: password,
      );
      sessionToken =
          'mock-jwt-${currentUser!.id}-${DateTime.now().millisecondsSinceEpoch}';
      await _refreshAll();
    });
  }

  Future<String?> resetPassword(String email) {
    return _guard(() => _repository.resetPassword(email));
  }

  void logout() {
    currentUser = null;
    sessionToken = null;
    notifications = [];
    ticketFilter = null;
    visibleTicketCount = 8;
    notifyListeners();
  }

  void toggleTheme() {
    themeMode = themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    themeMode = mode;
    notifyListeners();
  }

  void setTicketFilter(TicketStatus? status) {
    ticketFilter = status;
    visibleTicketCount = 8;
    notifyListeners();
  }

  void loadMoreTickets() {
    visibleTicketCount += 8;
    notifyListeners();
  }

  Ticket? findTicket(String id) {
    return tickets
        .where((ticket) => ticket.id == id && !ticket.isDeleted)
        .firstOrNull;
  }

  bool canOpenTicket(Ticket ticket) {
    final user = currentUser;
    if (user == null) return false;
    if (user.role == UserRole.admin) return true;
    if (user.role == UserRole.helpdesk) return ticket.assignedToId == user.id;
    return ticket.requesterId == user.id;
  }

  Future<String?> createTicket({
    required String title,
    required String description,
    required TicketCategory category,
    required TicketPriority priority,
    required List<String> attachments,
  }) async {
    final user = currentUser;
    if (user == null) return 'Sesi tidak valid.';
    return _guard(() async {
      final now = DateTime.now();
      final ticket = Ticket(
        id: 'TCK-${2000 + tickets.length + 1}',
        title: title.trim(),
        description: description.trim(),
        category: category,
        priority: priority,
        status: TicketStatus.open,
        requesterId: user.id,
        requesterName: user.name,
        attachments: attachments,
        createdAt: now,
        updatedAt: now,
        history: [
          _history(
            title: 'Tiket dibuat',
            description: '${user.name} membuat tiket.',
            actor: user,
            createdAt: now,
          ),
        ],
      );
      await _repository.createTicket(ticket);
      await _refreshAll();
    });
  }

  Future<String?> addComment(Ticket ticket, String message) async {
    final user = currentUser;
    if (user == null) return 'Sesi tidak valid.';
    if (!canOpenTicket(ticket))
      return 'Anda tidak berwenang membuka tiket ini.';
    if (message.trim().isEmpty) return 'Komentar tidak boleh kosong.';

    return _guard(() async {
      final now = DateTime.now();
      await _saveTicket(
        ticket.copyWith(
          updatedAt: now,
          comments: [
            ...ticket.comments,
            TicketComment(
              id: 'c-${now.microsecondsSinceEpoch}',
              authorId: user.id,
              authorName: user.name,
              message: message.trim(),
              createdAt: now,
            ),
          ],
          history: [
            ...ticket.history,
            _history(
              title: 'Komentar ditambahkan',
              description: '${user.name} memberikan respon.',
              actor: user,
              createdAt: now,
            ),
          ],
        ),
      );
    });
  }

  Future<String?> assignTicket(Ticket ticket, AppUser? helpdesk) async {
    final user = currentUser;
    if (user?.role != UserRole.admin) {
      return 'Hanya admin yang dapat menugaskan helpdesk.';
    }
    if (helpdesk != null && helpdesk.role != UserRole.helpdesk) {
      return 'Assignee harus role helpdesk.';
    }
    return _guard(() async {
      final now = DateTime.now();
      await _saveTicket(
        ticket.copyWith(
          assignedToId: helpdesk?.id,
          assignedToName: helpdesk?.name,
          status: helpdesk == null ? TicketStatus.open : TicketStatus.assigned,
          updatedAt: now,
          history: [
            ...ticket.history,
            _history(
              title: 'Assign tiket',
              description: helpdesk == null
                  ? '${user!.name} menghapus assignee.'
                  : '${user!.name} menugaskan tiket ke ${helpdesk.name}.',
              actor: user,
              createdAt: now,
            ),
          ],
        ),
      );
    });
  }

  Future<String?> updateStatus(Ticket ticket, TicketStatus status) async {
    final user = currentUser;
    if (user == null) return 'Sesi tidak valid.';
    if (user.role == UserRole.user) {
      return 'Pengguna tidak dapat mengubah status tiket.';
    }
    if (user.role == UserRole.helpdesk && ticket.assignedToId != user.id) {
      return 'Helpdesk hanya dapat mengubah tiket yang ditugaskan.';
    }

    return _guard(() async {
      final now = DateTime.now();
      await _saveTicket(
        ticket.copyWith(
          status: status,
          updatedAt: now,
          history: [
            ...ticket.history,
            _history(
              title: 'Status diperbarui',
              description:
                  '${user.name} mengubah status menjadi ${status.label}.',
              actor: user,
              createdAt: now,
            ),
          ],
        ),
      );
    });
  }

  Future<String?> deleteTicket(Ticket ticket) async {
    final user = currentUser;
    if (user?.role != UserRole.admin) {
      return 'Hanya admin yang dapat menghapus tiket.';
    }
    return _guard(() async {
      final now = DateTime.now();
      await _saveTicket(
        ticket.copyWith(
          isDeleted: true,
          updatedAt: now,
          history: [
            ...ticket.history,
            _history(
              title: 'Tiket dihapus',
              description: '${user!.name} menghapus tiket dari daftar aktif.',
              actor: user,
              createdAt: now,
            ),
          ],
        ),
      );
    });
  }

  Future<String?> toggleUserActive(AppUser target) async {
    final user = currentUser;
    if (user?.role != UserRole.admin) {
      return 'Hanya admin yang dapat mengelola pengguna.';
    }
    if (target.id == user!.id) {
      return 'Admin tidak dapat menonaktifkan akun sendiri.';
    }
    return _guard(() async {
      await _repository.updateUser(target.copyWith(isActive: !target.isActive));
      await _refreshAll();
    });
  }

  void markNotificationRead(AppNotification notification) {
    notifications = [
      for (final item in notifications)
        item.id == notification.id ? item.copyWith(isRead: true) : item,
    ];
    notifyListeners();
  }

  Future<void> _saveTicket(Ticket ticket) async {
    await _repository.updateTicket(ticket);
    await _refreshAll();
  }

  Future<void> _refreshAll() async {
    users = await _repository.fetchUsers();
    tickets = await _repository.fetchTickets();
    final user = currentUser;
    if (user != null) {
      final refreshedUser =
          users.where((item) => item.id == user.id).firstOrNull;
      currentUser = refreshedUser ?? user;
      notifications =
          await _repository.fetchNotifications(currentUser!, tickets);
    }
  }

  TicketHistory _history({
    required String title,
    required String description,
    required AppUser actor,
    required DateTime createdAt,
  }) {
    return TicketHistory(
      id: 'h-${createdAt.microsecondsSinceEpoch}',
      title: title,
      description: description,
      actorId: actor.id,
      actorName: actor.name,
      createdAt: createdAt,
    );
  }

  Future<String?> _guard(Future<void> Function() action) async {
    isBusy = true;
    notifyListeners();
    try {
      await action();
      return null;
    } catch (error) {
      return error.toString().replaceFirst('Exception: ', '');
    } finally {
      isBusy = false;
      notifyListeners();
    }
  }
}
