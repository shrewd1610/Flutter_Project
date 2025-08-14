// lib/providers/auth_provider.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user.dart';
import '../services/api_service.dart';

class AuthProvider with ChangeNotifier {
  static const _kAuthToken = 'auth_token';
  static const _kUserData  = 'user_data';

  final ApiService _apiService;
  User? _user;
  bool _isLoading = false;
  String? _error;

  AuthProvider(this._apiService) {
    _loadUserFromStorage();
  }

  // Getters
  User? get user => _user;
  bool get isAuthenticated => _user != null;
  bool get isLoading => _isLoading;
  String? get error => _error;

  bool get isAdmin      => _user?.isAdmin      == true;
  bool get isTechnician => _user?.isTechnician == true;
  bool get isEmployee   => _user?.isEmployee   == true;
  bool get isManager    => _user?.isManager    == true;

  // Load user from local storage on app start
  Future<void> _loadUserFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(_kAuthToken);
      final userJson = prefs.getString(_kUserData);

      if (token != null && userJson != null) {
        _apiService.setToken(token);
        final map = jsonDecode(userJson) as Map<String, dynamic>;
        _user = User.fromJson(map);
        notifyListeners();
      }
    } catch (_) {
      await _clearStoredData();
    }
  }

  // Login
  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _clearError();
    try {
      final auth = await _apiService.login(email, password); // expects { token, user }
      _user = auth.user;
      _apiService.setToken(auth.token);
      await _saveUserToStorage(auth.token, auth.user);
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(_prettyErr(e));
      _setLoading(false);
      return false;
    }
  }

  // Register
  Future<bool> register(Map<String, dynamic> userData) async {
    _setLoading(true);
    _clearError();
    try {
      final auth = await _apiService.register(userData); // expects { token, user }
      _user = auth.user;
      _apiService.setToken(auth.token);
      await _saveUserToStorage(auth.token, auth.user); // <- fix: auth.user (not auth.User)
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(_prettyErr(e));
      _setLoading(false);
      return false;
    }
  }

  // Update profile in memory + storage
  Future<void> setUser(User user) async {
    _user = user;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kUserData, jsonEncode(user.toJson()));
    notifyListeners();
  }

  // Logout
  Future<void> logout() async {
    _user = null;
    _apiService.setToken(null);
    await _clearStoredData();
    notifyListeners();
  }

  // Storage helpers
  Future<void> _saveUserToStorage(String token, User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kAuthToken, token);
    await prefs.setString(_kUserData, jsonEncode(user.toJson()));
  }

  Future<void> _clearStoredData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kAuthToken);
    await prefs.remove(_kUserData);
  }

  // UI state helpers
  void _setLoading(bool loading) { _isLoading = loading; notifyListeners(); }
  void _setError(String error) { _error = error; notifyListeners(); }
  void _clearError() { _error = null; }

  String _prettyErr(Object e) => e.toString().replaceFirst('Exception: ', '');
}
