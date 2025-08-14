// lib/providers/user_provider.dart
import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../models/user.dart';
import '../models/department.dart';

class UserProvider with ChangeNotifier {
  final ApiService _apiService;

  List<User> _users = [];
  List<User> _technicians = [];
  List<Department> _departments = [];
  bool _isLoading = false;
  String? _error;

  UserProvider(this._apiService);

  List<User> get users => _users;
  List<User> get technicians => _technicians;
  List<Department> get departments => _departments;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadUsers({int page = 0, int size = 50}) async {
    _setLoading(true);
    _clearError();
    try {
      _users = await _apiService.getUsers(page: page, size: size);
      _setLoading(false);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
    }
  }

  Future<void> loadTechnicians() async {
    _clearError();
    try {
      _technicians = await _apiService.getTechnicians();
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    }
  }

  Future<void> loadDepartments() async {
    _clearError();
    try {
      _departments = await _apiService.getDepartments();
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    }
  }

  User? getUserById(int id) {
    try { return _users.firstWhere((u) => u.id == id); } catch (_) { return null; }
  }

  List<User> getUsersByRole(UserRole role) =>
      _users.where((u) => u.role == role).toList();

  // Remove this if your User model doesn't have departmentId;
  // otherwise, add departmentId to User and reintroduce this filter.
  List<User> getUsersByDepartment(int departmentId) {
    // Without departmentId on User, return all or filter via API in ApiService.
    return _users; // placeholder to avoid build errors
  }

  List<User> searchUsers(String query) {
    if (query.isEmpty) return _users;
    final q = query.toLowerCase();
    return _users.where((u) =>
    u.fullName.toLowerCase().contains(q) || u.email.toLowerCase().contains(q)
    ).toList();
  }

  void _setLoading(bool v) { _isLoading = v; notifyListeners(); }
  void _setError(String e) { _error = e; notifyListeners(); }
  void _clearError()       { _error = null; }

  void clearError() => _clearError();
}
