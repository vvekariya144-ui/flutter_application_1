import 'package:flutter/material.dart';
import 'app_database.dart';
import 'models/address_model.dart';
import 'models/category_model.dart';
import 'models/history_model.dart';
import 'models/notification_model.dart';
import 'models/request_model.dart';
import 'models/user_model.dart';

/// DatabaseService is the reactive state and data layer of the application.
/// It bridges the AppDatabase with the UI widgets and notifies listeners on any mutation.
class DatabaseService extends ChangeNotifier {
  DatabaseService._();
  static final DatabaseService instance = DatabaseService._();

  final AppDatabase _db = AppDatabase.instance;
  bool _initialized = false;

  UserModel? _currentUser;
  final List<UserModel> _users = [];
  final List<CategoryModel> _categories = [];
  final List<RequestModel> _requests = [];
  final List<NotificationModel> _notifications = [];
  final List<HistoryModel> _history = [];
  final List<AddressModel> _addresses = [];

  String adminName = '';
  String adminEmail = '';
  String adminPhone = '';
  String employeeId = '';
  String businessEmail = '';

  // Getters
  bool get isInitialized => _initialized;
  UserModel? get currentUser => _currentUser;
  List<UserModel> get users => List.unmodifiable(_users);
  List<CategoryModel> get categories => List.unmodifiable(_categories);
  List<RequestModel> get requests => List.unmodifiable(_requests);
  List<NotificationModel> get notifications =>
      List.unmodifiable(_notifications);
  List<HistoryModel> get history => List.unmodifiable(_history);
  List<AddressModel> get addresses => List.unmodifiable(_addresses);

  // Metrics
  int get totalUsersCount => _users.where((u) => u.role != 'admin').length;
  int get totalRequestsCount => _requests.length;
  String get totalEWasteKg {
    double totalKg = 0;
    for (final r in _requests) {
      final qw = r.quantityWeight.toLowerCase();
      final match = RegExp(r'([\d.]+)\s*kg').firstMatch(qw);
      if (match != null) {
        totalKg += double.tryParse(match.group(1) ?? '0') ?? 0;
      } else {
        totalKg += 2.5; // default avg weight per item
      }
    }
    return '${totalKg.toStringAsFixed(0)} kg';
  }

  double get userTotalEarnings {
    if (_currentUser == null) return 1400.0;
    return _currentUser!.totalEarnings;
  }

  int get userRewardPoints {
    if (_currentUser == null) return 1400;
    return _currentUser!.rewardPoints;
  }

  int get unreadNotificationsCount =>
      _notifications.where((n) => !n.isRead).length;

  /// Initialize the API client without loading private data before authentication.
  Future<void> init() async {
    if (_initialized) return;
    await _db.init();
    _initialized = true;
  }

  /// Reload the authenticated account's data from the API.
  Future<void> reload() async {
    final data = await _db.bootstrap();
    _users.clear();
    _users.addAll((data['users'] ?? []).map((m) => UserModel.fromMap(m)));
    _categories.clear();
    _categories.addAll(
        (data['categories'] ?? []).map((m) => CategoryModel.fromMap(m)));
    _requests.clear();
    _requests
        .addAll((data['requests'] ?? []).map((m) => RequestModel.fromMap(m)));
    _notifications.clear();
    _notifications.addAll(
        (data['notifications'] ?? []).map((m) => NotificationModel.fromMap(m)));
    _history.clear();
    _history.addAll(
        (data['recycling_history'] ?? []).map((m) => HistoryModel.fromMap(m)));
    _addresses.clear();
    _addresses
        .addAll((data['addresses'] ?? []).map((m) => AddressModel.fromMap(m)));
    final adminMaps = data['admin_profile'] ?? [];
    if (adminMaps.isNotEmpty) {
      final m = adminMaps.first;
      adminName = m['name']?.toString() ?? adminName;
      adminEmail = m['email']?.toString() ?? adminEmail;
      adminPhone = m['phone']?.toString() ?? adminPhone;
      employeeId = m['employee_id']?.toString() ?? employeeId;
      businessEmail = m['business_email']?.toString() ?? businessEmail;
    }

    notifyListeners();
  }

  // ==================== AUTHENTICATION ====================

  /// Login user by email or phone
  Future<({bool success, String message, UserModel? user})> login(
    String identifier,
    String password,
  ) async {
    await init();
    try {
      final user =
          UserModel.fromMap(await _db.login(identifier.trim(), password));
      _currentUser = user;
      await reload();
      _currentUser =
          _users.firstWhere((entry) => entry.id == user.id, orElse: () => user);
      return (success: true, message: 'Login successful!', user: _currentUser);
    } on ApiException catch (error) {
      await _db.logout();
      _currentUser = null;
      return (success: false, message: error.message, user: null);
    }
  }

  /// Register a new user
  Future<({bool success, String message, UserModel? user})> registerUser({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    await init();
    try {
      final user = await _db.register(
        name: name.trim(),
        email: email.trim(),
        phone: phone.trim(),
        password: password,
      );
      return (
        success: true,
        message: 'Account created successfully!',
        user: UserModel.fromMap(user),
      );
    } on ApiException catch (error) {
      return (success: false, message: error.message, user: null);
    }
  }

  Future<void> requestPasswordReset(String email) async {
    await _db.requestPasswordReset(email.trim());
  }

  Future<bool> resetPassword(
      String email, String code, String newPassword) async {
    await _db.resetPassword(email.trim(), code, newPassword);
    return true;
  }

  /// Change password for current logged-in user
  Future<bool> changePassword(
      String currentPassword, String newPassword) async {
    if (_currentUser == null) return false;
    await _db.changePassword(currentPassword, newPassword);
    return true;
  }

  /// Update user profile
  Future<void> updateUserProfile({
    required String name,
    required String email,
    required String phone,
    String? address,
  }) async {
    if (_currentUser == null) {
      throw const ApiException('Please sign in to continue.');
    }
    final updated = _currentUser!.copyWith(
      name: name,
      email: email,
      phone: phone,
      address: address ?? _currentUser!.address,
    );

    await _db.update(
      'users',
      {
        'name': updated.name,
        'email': updated.email,
        'phone': updated.phone,
        'address': updated.address,
      },
      where: 'id = ?',
      whereArgs: [updated.id],
    );

    final idx = _users.indexWhere((u) => u.id == updated.id);
    if (idx != -1) {
      _users[idx] = updated;
    }
    _currentUser = updated;
    notifyListeners();
  }

  // ==================== ADMIN USER MANAGEMENT ====================

  /// Add user from Admin panel
  Future<void> addUser(UserModel user) async {
    await _db.createAdminUser(
      name: user.name,
      email: user.email,
      phone: user.phone,
      password: user.password,
      isActive: user.isActive,
    );
    await reload();
  }

  /// Toggle user active / inactive status
  Future<void> toggleUserStatus(String userId) async {
    await init();
    final index = _users.indexWhere((u) => u.id == userId);
    if (index != -1) {
      final updated = _users[index].copyWith(isActive: !_users[index].isActive);
      await _db.update(
        'users',
        {'is_active': updated.isActive ? 1 : 0},
        where: 'id = ?',
        whereArgs: [userId],
      );
      await reload();
    }
  }

  // ==================== CATEGORIES ====================

  /// Add new waste category
  Future<void> addCategory(CategoryModel category) async {
    await init();
    await _db.insert('categories', category.toMap());
    await reload();
  }

  /// Update waste category
  Future<void> updateCategory(CategoryModel category) async {
    await init();
    await _db.update(
      'categories',
      category.toMap(),
      where: 'id = ?',
      whereArgs: [category.id],
    );

    final idx = _categories.indexWhere((c) =>
        c.id == category.id ||
        c.name.toLowerCase() == category.name.toLowerCase());
    if (idx != -1) {
      _categories[idx] = category;
    } else {
      _categories.add(category);
    }
    notifyListeners();
  }

  // ==================== PICKUP REQUESTS ====================

  /// Create new pickup request from user booking
  Future<RequestModel> createPickupRequest({
    required String category,
    required String item,
    required String address,
    required String dateTime,
    String quantityWeight = 'Quantity: 1 unit | Est. Weight: 2.0 kg',
    String note = '',
    double totalPrice = 390.0,
    int rewardPoints = 50,
  }) async {
    await init();
    final user = _currentUser ?? _users.first;
    final newId = '#REQ${DateTime.now().microsecondsSinceEpoch}';

    final newRequest = RequestModel(
      id: newId,
      userId: user.id,
      user: user.name,
      userPhone:
          user.phone.startsWith('+91') ? user.phone : '+91 ${user.phone}',
      category: category,
      item: item,
      address: address,
      dateTime: dateTime,
      quantityWeight: quantityWeight,
      note: note.isNotEmpty ? note : '"$item scheduled for recycling pickup."',
      status: 'Pending',
      totalPrice: totalPrice,
      rewardPoints: rewardPoints,
      createdAt: DateTime.now().toIso8601String(),
    );

    await _db.insert('requests', newRequest.toMap());

    // Create user notification
    await addNotification(
      title: 'Your pickup request $newId has been placed.',
      time: 'Just now',
      iconName: 'check_circle',
    );

    notifyListeners();
    return newRequest;
  }

  /// Update request status (e.g. Pending -> Accepted -> Completed / Rejected)
  Future<void> updateRequestStatus(String requestId, String newStatus) async {
    await init();
    await _db.updateRequestStatus(requestId, newStatus);
    await reload();
  }

  // ==================== NOTIFICATIONS & HISTORY ====================

  /// Add a notification
  Future<void> addNotification({
    required String title,
    required String time,
    String iconName = 'check_circle',
  }) async {
    final notif = NotificationModel(
      id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
      userId: _currentUser?.id ?? '',
      title: title,
      time: time,
      iconName: iconName,
      isRead: false,
      createdAt: DateTime.now().toIso8601String(),
    );
    await _db.insert('notifications', notif.toMap());
    await reload();
  }

  /// Mark all notifications as read
  Future<void> markNotificationsRead() async {
    await init();
    for (var i = 0; i < _notifications.length; i++) {
      await _db.update(
        'notifications',
        {'is_read': 1},
        where: 'id = ?',
        whereArgs: [_notifications[i].id],
      );
      _notifications[i] = _notifications[i].copyWith(isRead: true);
    }
    notifyListeners();
  }

  // ==================== ADDRESSES ====================

  /// Add new pickup address
  Future<void> addAddress(String label, String addressLine) async {
    await init();
    final addr = AddressModel(
      id: 'addr_${DateTime.now().millisecondsSinceEpoch}',
      userId: _currentUser?.id ?? '',
      label: label,
      addressLine: addressLine,
    );
    await _db.insert('addresses', addr.toMap());
    await reload();
  }

  // ==================== ADMIN PROFILE ====================

  /// Update admin profile in database
  Future<void> updateAdminProfile({
    required String name,
    required String empId,
  }) async {
    await init();
    adminName = name;
    employeeId = empId;

    await _db.update(
      'admin_profile',
      {
        'name': adminName,
        'employee_id': employeeId,
      },
      where: 'id = ?',
      whereArgs: ['admin_meta'],
    );

    _currentUser = _currentUser?.copyWith(name: adminName);
    notifyListeners();
  }
}
