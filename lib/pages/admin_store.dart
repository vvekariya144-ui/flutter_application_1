import 'package:flutter/material.dart';
import '../database/database_service.dart';
import '../database/models/category_model.dart';
import '../database/models/request_model.dart';
import '../database/models/user_model.dart';

class AdminUser {
  String name;
  String email;
  String phone;
  bool active;
  String id;

  AdminUser(this.name, this.email, this.phone,
      {this.active = true, this.id = ''});

  factory AdminUser.fromModel(UserModel m) {
    return AdminUser(m.name, m.email, m.phone, active: m.isActive, id: m.id);
  }
}

class AdminRequest {
  final String id;
  final String user;
  final String userPhone;
  final String category;
  final String item;
  final String address;
  final String dateTime;
  final String quantityWeight;
  final String note;
  String status;

  AdminRequest({
    required this.id,
    required this.user,
    this.userPhone = '+91 9876543210',
    required this.category,
    required this.item,
    required this.address,
    this.dateTime = '25 May, 10:00 AM',
    this.quantityWeight = 'Quantity: 1 unit | Est. Weight: 2.5 kg',
    this.note = '"Old Dell Laptop, screen broken but battery intact."',
    this.status = 'Pending',
  });

  factory AdminRequest.fromModel(RequestModel m) {
    return AdminRequest(
      id: m.id,
      user: m.user,
      userPhone: m.userPhone,
      category: m.category,
      item: m.item,
      address: m.address,
      dateTime: m.dateTime,
      quantityWeight: m.quantityWeight,
      note: m.note,
      status: m.status,
    );
  }
}

class WasteCategory {
  String id;
  String name;
  double rate;
  String unit;
  String description;
  int itemCount;

  WasteCategory(this.name, this.rate, this.unit, this.description,
      {this.id = '', this.itemCount = 50});

  factory WasteCategory.fromModel(CategoryModel m) {
    return WasteCategory(
      m.name,
      m.rate,
      m.unit,
      m.description,
      id: m.id,
      itemCount: m.itemCount,
    );
  }
}

class AdminStore extends ChangeNotifier {
  AdminStore._() {
    DatabaseService.instance.addListener(() {
      notifyListeners();
    });
  }
  static final instance = AdminStore._();

  DatabaseService get _service => DatabaseService.instance;

  List<AdminUser> get users => _service.users
      .where((u) => u.role != 'admin')
      .map((u) => AdminUser.fromModel(u))
      .toList();

  List<AdminRequest> get requests =>
      _service.requests.map((r) => AdminRequest.fromModel(r)).toList();

  List<WasteCategory> get categories =>
      _service.categories.map((c) => WasteCategory.fromModel(c)).toList();

  String get adminName => _service.adminName;
  set adminName(String v) => _service.adminName = v;

  String get adminEmail => _service.adminEmail;
  set adminEmail(String v) => _service.adminEmail = v;

  String get adminPhone => _service.adminPhone;
  set adminPhone(String v) => _service.adminPhone = v;

  String get employeeId => _service.employeeId;
  set employeeId(String v) => _service.employeeId = v;

  String get businessEmail => _service.businessEmail;
  set businessEmail(String v) => _service.businessEmail = v;

  Future<void> addUser(AdminUser user, {required String password}) {
    return _service.addUser(UserModel(
      id: user.id.isNotEmpty
          ? user.id
          : 'usr_${DateTime.now().millisecondsSinceEpoch}',
      name: user.name,
      email: user.email,
      phone: user.phone,
      password: password,
      isActive: user.active,
      createdAt: DateTime.now().toIso8601String(),
    ));
  }

  Future<void> updateRequest(AdminRequest request, String status) {
    return _service.updateRequestStatus(request.id, status);
  }

  Future<void> addCategory(WasteCategory category) {
    final id = category.id.isNotEmpty
        ? category.id
        : 'cat_${DateTime.now().millisecondsSinceEpoch}';
    final model = CategoryModel(
      id: id,
      name: category.name,
      rate: category.rate,
      unit: category.unit,
      description: category.description,
      itemCount: category.itemCount,
    );
    return category.id.isNotEmpty
        ? _service.updateCategory(model)
        : _service.addCategory(model);
  }

  Future<void> updateAdmin(String name, {required String employeeId}) {
    return _service.updateAdminProfile(
      name: name,
      empId: employeeId,
    );
  }

  Future<void> toggleUser(AdminUser user) async {
    final original = _service.users.firstWhere(
      (u) => u.email == user.email || u.id == user.id,
      orElse: () => _service.users.first,
    );
    await _service.toggleUserStatus(original.id);
  }
}
