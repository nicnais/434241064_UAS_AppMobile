import '../models/app_notification.dart';
import '../models/app_user.dart';
import '../models/ticket.dart';
import 'ticket_repository.dart';

class MockTicketRepository implements TicketRepository {
  final List<AppUser> _users = [
    const AppUser(
      id: 'u-admin',
      name: 'Admin Sistem',
      username: 'admin',
      email: 'admin@unair.ac.id',
      role: UserRole.admin,
    ),
    const AppUser(
      id: 'u-helpdesk',
      name: 'Nadia Helpdesk',
      username: 'helpdesk',
      email: 'helpdesk@unair.ac.id',
      role: UserRole.helpdesk,
    ),
    const AppUser(
      id: 'u-helpdesk-2',
      name: 'Raka Support',
      username: 'support',
      email: 'support@unair.ac.id',
      role: UserRole.helpdesk,
    ),
    const AppUser(
      id: 'u-user',
      name: 'Bima Mahasiswa',
      username: 'user',
      email: 'bima@student.unair.ac.id',
      role: UserRole.user,
    ),
  ];

  final Map<String, String> _passwords = {
    'admin': 'password',
    'helpdesk': 'password',
    'support': 'password',
    'user': 'password',
  };

  late final List<Ticket> _tickets = _seedTickets();

  @override
  Future<List<AppUser>> fetchUsers() async {
    await _latency();
    return List.unmodifiable(_users);
  }

  @override
  Future<AppUser> login(String identity, String password) async {
    await _latency();
    final normalized = identity.trim().toLowerCase();
    final user = _users.where((item) {
      return item.username == normalized ||
          item.email.toLowerCase() == normalized;
    }).firstOrNull;

    if (user == null || _passwords[user.username] != password) {
      throw Exception('Username/email atau password salah.');
    }
    if (!user.isActive) {
      throw Exception('Akun dinonaktifkan oleh admin.');
    }
    return user;
  }

  @override
  Future<AppUser> register({
    required String name,
    required String username,
    required String email,
    required String password,
  }) async {
    await _latency();
    final normalized = username.trim().toLowerCase();
    if (_users.any((item) => item.username == normalized)) {
      throw Exception('Username sudah digunakan.');
    }
    if (_users.any((item) => item.email.toLowerCase() == email.toLowerCase())) {
      throw Exception('Email sudah digunakan.');
    }
    final user = AppUser(
      id: 'u-${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(),
      username: normalized,
      email: email.trim(),
      role: UserRole.user,
    );
    _users.add(user);
    _passwords[normalized] = password;
    return user;
  }

  @override
  Future<void> resetPassword(String email) async {
    await _latency();
    final exists = _users.any((item) {
      return item.email.toLowerCase() == email.trim().toLowerCase();
    });
    if (!exists) throw Exception('Email tidak ditemukan.');
  }

  @override
  Future<List<Ticket>> fetchTickets() async {
    await _latency();
    return List.unmodifiable(_tickets);
  }

  @override
  Future<Ticket> createTicket(Ticket ticket) async {
    await _latency();
    _tickets.insert(0, ticket);
    return ticket;
  }

  @override
  Future<Ticket> updateTicket(Ticket ticket) async {
    await _latency();
    final index = _tickets.indexWhere((item) => item.id == ticket.id);
    if (index == -1) throw Exception('Tiket tidak ditemukan.');
    _tickets[index] = ticket;
    return ticket;
  }

  @override
  Future<AppUser> updateUser(AppUser user) async {
    await _latency();
    final index = _users.indexWhere((item) => item.id == user.id);
    if (index == -1) throw Exception('Pengguna tidak ditemukan.');
    _users[index] = user;
    return user;
  }

  @override
  Future<List<AppNotification>> fetchNotifications(
    AppUser user,
    List<Ticket> tickets,
  ) async {
    await _latency();
    final scoped = tickets.where((ticket) {
      if (ticket.isDeleted) return false;
      if (user.role == UserRole.admin) return true;
      if (user.role == UserRole.helpdesk) return ticket.assignedToId == user.id;
      return ticket.requesterId == user.id;
    }).take(8);

    return scoped.map((ticket) {
      return AppNotification(
        id: 'n-${ticket.id}-${ticket.updatedAt.microsecondsSinceEpoch}',
        title: 'Update ${ticket.id}',
        message: '${ticket.title} berstatus ${ticket.status.label}.',
        ticketId: ticket.id,
        createdAt: ticket.updatedAt,
        isRead: ticket.status == TicketStatus.closed,
      );
    }).toList();
  }

  Future<void> _latency() =>
      Future<void>.delayed(const Duration(milliseconds: 180));

  List<Ticket> _seedTickets() {
    final now = DateTime.now();
    return [
      Ticket(
        id: 'TCK-2001',
        title: 'Tidak bisa login SSO',
        description: 'Login SSO menolak password yang masih aktif.',
        category: TicketCategory.account,
        priority: TicketPriority.high,
        status: TicketStatus.inProgress,
        requesterId: 'u-user',
        requesterName: 'Bima Mahasiswa',
        assignedToId: 'u-helpdesk',
        assignedToName: 'Nadia Helpdesk',
        attachments: const ['screenshot-sso.png'],
        createdAt: now.subtract(const Duration(days: 2, hours: 4)),
        updatedAt: now.subtract(const Duration(hours: 5)),
        comments: [
          TicketComment(
            id: 'c-1',
            authorId: 'u-helpdesk',
            authorName: 'Nadia Helpdesk',
            message: 'Sedang dicek pada authentication service.',
            createdAt: now.subtract(const Duration(hours: 5)),
          ),
        ],
        history: [
          TicketHistory(
            id: 'h-1',
            title: 'Tiket dibuat',
            description: 'Pengguna membuat tiket.',
            actorId: 'u-user',
            actorName: 'Bima Mahasiswa',
            createdAt: now.subtract(const Duration(days: 2, hours: 4)),
          ),
          TicketHistory(
            id: 'h-2',
            title: 'Status diperbarui',
            description: 'Status menjadi In Progress.',
            actorId: 'u-helpdesk',
            actorName: 'Nadia Helpdesk',
            createdAt: now.subtract(const Duration(hours: 5)),
          ),
        ],
      ),
      Ticket(
        id: 'TCK-2002',
        title: 'Printer laboratorium tidak terdeteksi',
        description: 'Printer Lab D tidak muncul pada jaringan praktikum.',
        category: TicketCategory.hardware,
        priority: TicketPriority.medium,
        status: TicketStatus.assigned,
        requesterId: 'u-user',
        requesterName: 'Bima Mahasiswa',
        assignedToId: 'u-helpdesk-2',
        assignedToName: 'Raka Support',
        createdAt: now.subtract(const Duration(hours: 14)),
        updatedAt: now.subtract(const Duration(hours: 3)),
        history: [
          TicketHistory(
            id: 'h-3',
            title: 'Tiket dibuat',
            description: 'Tiket masuk ke antrian.',
            actorId: 'u-user',
            actorName: 'Bima Mahasiswa',
            createdAt: now.subtract(const Duration(hours: 14)),
          ),
          TicketHistory(
            id: 'h-4',
            title: 'Assign tiket',
            description: 'Admin menugaskan tiket ke Raka Support.',
            actorId: 'u-admin',
            actorName: 'Admin Sistem',
            createdAt: now.subtract(const Duration(hours: 3)),
          ),
        ],
      ),
      Ticket(
        id: 'TCK-2003',
        title: 'VPN fakultas timeout',
        description: 'Koneksi VPN timeout saat mengakses repository internal.',
        category: TicketCategory.network,
        priority: TicketPriority.critical,
        status: TicketStatus.open,
        requesterId: 'u-admin',
        requesterName: 'Admin Sistem',
        createdAt: now.subtract(const Duration(hours: 6)),
        updatedAt: now.subtract(const Duration(hours: 6)),
        history: [
          TicketHistory(
            id: 'h-5',
            title: 'Tiket dibuat',
            description: 'Admin membuat tiket gangguan VPN.',
            actorId: 'u-admin',
            actorName: 'Admin Sistem',
            createdAt: now.subtract(const Duration(hours: 6)),
          ),
        ],
      ),
      Ticket(
        id: 'TCK-2004',
        title: 'Update software praktikum selesai',
        description: 'Pembaruan aplikasi lab telah selesai diverifikasi.',
        category: TicketCategory.software,
        priority: TicketPriority.low,
        status: TicketStatus.closed,
        requesterId: 'u-user',
        requesterName: 'Bima Mahasiswa',
        assignedToId: 'u-helpdesk',
        assignedToName: 'Nadia Helpdesk',
        createdAt: now.subtract(const Duration(days: 6)),
        updatedAt: now.subtract(const Duration(days: 1)),
        history: [
          TicketHistory(
            id: 'h-6',
            title: 'Tiket dibuat',
            description: 'Permintaan update software dibuat.',
            actorId: 'u-user',
            actorName: 'Bima Mahasiswa',
            createdAt: now.subtract(const Duration(days: 6)),
          ),
          TicketHistory(
            id: 'h-7',
            title: 'Tiket ditutup',
            description: 'Masalah selesai dan tiket ditutup.',
            actorId: 'u-helpdesk',
            actorName: 'Nadia Helpdesk',
            createdAt: now.subtract(const Duration(days: 1)),
          ),
        ],
      ),
    ];
  }
}
