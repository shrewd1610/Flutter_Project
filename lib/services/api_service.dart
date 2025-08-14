// lib/services/api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/user.dart';
import '../models/maintenance_request.dart';
import '../models/department.dart';

class ApiService {
  static const String baseUrl = 'http://localhost:8080/api/requests';


  String? _token;

  void setToken(String? token) {
    _token = token;
  }

  Map<String, String> get _headers {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (_token != null && _token!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $_token';
    }
    return headers;
  }

  Map<String, dynamic> _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return {};
      final decoded = jsonDecode(response.body);
      // Always return a Map for convenience; wrap non-Map as {'data': ...}
      if (decoded is Map<String, dynamic>) return decoded;
      return {'data': decoded};
    } else {
      String msg = 'Request failed with status: ${response.statusCode}';
      try {
        final err = jsonDecode(response.body);
        if (err is Map && (err['message'] != null || err['error'] != null)) {
          msg = (err['message'] ?? err['error']).toString();
        }
      } catch (_) {}
      throw ApiException(msg, response.statusCode);
    }
  }

  Exception _handleException(dynamic e) {
    if (e is ApiException) return e;
    if (e is http.ClientException) {
      return ApiException('Network error: Please check your connection', 0);
    }
    return ApiException('Unexpected error: ${e.toString()}', 0);
  }

  // ───────────────────────────────── Authentication ─────────────────────────────────

  Future<AuthResponse> login(String email, String password) async {
    try {
      final resp = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: _headers,
        body: jsonEncode({'email': email, 'password': password}),
      );
      final data = _handleResponse(resp);
      return AuthResponse.fromJson(data);
    } catch (e) {
      throw _handleException(e);
    }
  }

  Future<AuthResponse> register(Map<String, dynamic> userData) async {
    try {
      final resp = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: _headers,
        body: jsonEncode(userData),
      );
      final data = _handleResponse(resp);
      return AuthResponse.fromJson(data);
    } catch (e) {
      throw _handleException(e);
    }
  }

  // ───────────────────────────────── Requests ─────────────────────────────────

  Future<RequestsPage> getRequests({
    int page = 0,
    int size = 10,
    String? sortBy,
    String? sortDir,
    int? userId,
    String? status,
  }) async {
    try {
      var uri = Uri.parse('$baseUrl/requests');
      final qp = <String, String>{
        'page': '$page',
        'size': '$size',
      };
      if (sortBy != null) qp['sortBy'] = sortBy;
      if (sortDir != null) qp['sortDir'] = sortDir;
      if (status != null) qp['status'] = status;
      if (userId != null) {
        uri = Uri.parse('$baseUrl/requests/user/$userId');
      }
      uri = uri.replace(queryParameters: qp);

      final resp = await http.get(uri, headers: _headers);
      final data = _handleResponse(resp);
      return RequestsPage.fromJson(data);
    } catch (e) {
      throw _handleException(e);
    }
  }

  Future<MaintenanceRequest> getRequest(int id) async {
    try {
      final resp = await http.get(
        Uri.parse('$baseUrl/requests/$id'),
        headers: _headers,
      );
      final data = _handleResponse(resp);
      // If backend returns the object directly (wrapped in 'data' by _handleResponse), unwrap
      final payload = (data['data'] ?? data) as Map<String, dynamic>;
      return MaintenanceRequest.fromJson(payload);
    } catch (e) {
      throw _handleException(e);
    }
  }

  Future<MaintenanceRequest> createRequest(Map<String, dynamic> requestData) async {
    try {
      final resp = await http.post(
        Uri.parse('$baseUrl/requests'),
        headers: _headers,
        body: jsonEncode(requestData),
      );
      final data = _handleResponse(resp);
      final payload = (data['data'] ?? data) as Map<String, dynamic>;
      return MaintenanceRequest.fromJson(payload);
    } catch (e) {
      throw _handleException(e);
    }
  }

  Future<MaintenanceRequest> updateRequest(int id, Map<String, dynamic> requestData) async {
    try {
      final resp = await http.put(
        Uri.parse('$baseUrl/requests/$id'),
        headers: _headers,
        body: jsonEncode(requestData),
      );
      final data = _handleResponse(resp);
      final payload = (data['data'] ?? data) as Map<String, dynamic>;
      return MaintenanceRequest.fromJson(payload);
    } catch (e) {
      throw _handleException(e);
    }
  }

  Future<void> deleteRequest(int id) async {
    try {
      final resp = await http.delete(
        Uri.parse('$baseUrl/requests/$id'),
        headers: _headers,
      );
      if (resp.statusCode != 204 && resp.statusCode != 200) {
        throw ApiException('Failed to delete request', resp.statusCode);
      }
    } catch (e) {
      throw _handleException(e);
    }
  }

  // ───────────────────────────────── Analytics ─────────────────────────────────

  Future<Analytics> getAnalytics() async {
    try {
      final resp = await http.get(
        Uri.parse('$baseUrl/analytics'),
        headers: _headers,
      );
      final data = _handleResponse(resp);
      final payload = (data['data'] ?? data) as Map<String, dynamic>;
      return Analytics.fromJson(payload);
    } catch (e) {
      throw _handleException(e);
    }
  }

  // ───────────────────────────────── Users ─────────────────────────────────

  Future<List<User>> getUsers({int page = 0, int size = 50, String? query}) async {
    try {
      final uri = Uri.parse('$baseUrl/users').replace(
        queryParameters: {
          'page': '$page',
          'size': '$size',
          if (query != null && query.isNotEmpty) 'q': query,
        },
      );
      final resp = await http.get(uri, headers: _headers);
      final data = _handleResponse(resp);

      // Some backends return paged results {'content': [...]}, others a bare list
      if (data['content'] is List) {
        return (data['content'] as List)
            .map<User>((e) => User.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      if (data['data'] is List) {
        return (data['data'] as List)
            .map<User>((e) => User.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      // Fallback if API returns a bare array and _handleResponse wrapped it
      if (data is Map && data.length == 1 && data['data'] is! Map) {
        final v = data['data'];
        if (v is List) {
          return v.map<User>((e) => User.fromJson(e as Map<String, dynamic>)).toList();
        }
      }
      return const <User>[];
    } catch (e) {
      throw _handleException(e);
    }
  }

  Future<List<User>> getTechnicians() async {
    try {
      final resp = await http.get(
        Uri.parse('$baseUrl/users/technicians'),
        headers: _headers,
      );
      final data = _handleResponse(resp);

      if (data['data'] is List) {
        return (data['data'] as List)
            .map<User>((e) => User.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      if (data is Map && data.isEmpty) return const <User>[];
      if (data is Map && data['data'] == null && data.values.first is List) {
        // In case backend returns a bare list and we wrapped it as {'data': list}
        final list = data.values.first as List;
        return list.map<User>((e) => User.fromJson(e as Map<String, dynamic>)).toList();
      }
      return const <User>[];
    } catch (e) {
      throw _handleException(e);
    }
  }

  // ───────────────────────────────── Departments ─────────────────────────────────

  Future<List<Department>> getDepartments() async {
    try {
      final resp = await http.get(
        Uri.parse('$baseUrl/departments'),
        headers: _headers,
      );
      final data = _handleResponse(resp);

      if (data['data'] is List) {
        return (data['data'] as List)
            .map<Department>((e) => Department.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      // Some APIs return a bare list, which would be wrapped by _handleResponse as {'data': list}
      if (data is Map && data.length == 1 && data.values.first is List) {
        final list = data.values.first as List;
        return list
            .map<Department>((e) => Department.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      return const <Department>[];
    } catch (e) {
      throw _handleException(e);
    }
  }
}

// ───────────────────────────────── Models returned by API ─────────────────────────────────

class AuthResponse {
  final String token;
  final String type;
  final User user;
  // Optional refreshToken for future use (kept nullable to avoid provider errors)
  final String? refreshToken;

  AuthResponse({
    required this.token,
    required this.type,
    required this.user,
    this.refreshToken,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    final payload = (json['data'] ?? json) as Map<String, dynamic>;
    return AuthResponse(
      token: payload['token'] ?? '',
      type: payload['type'] ?? 'Bearer',
      user: User.fromJson(payload['user'] ?? const <String, dynamic>{}),
      refreshToken: payload['refreshToken'],
    );
  }
}

class RequestsPage {
  final List<MaintenanceRequest> content;
  final int totalElements;
  final int totalPages;
  final int number;
  final int size;
  final bool first;
  final bool last;

  RequestsPage({
    required this.content,
    required this.totalElements,
    required this.totalPages,
    required this.number,
    required this.size,
    required this.first,
    required this.last,
  });

  factory RequestsPage.fromJson(Map<String, dynamic> json) {
    final payload = (json['data'] ?? json) as Map<String, dynamic>;

    final List<MaintenanceRequest> items;
    if (payload['content'] is List) {
      items = (payload['content'] as List)
          .map<MaintenanceRequest>(
            (e) => MaintenanceRequest.fromJson(e as Map<String, dynamic>),
      )
          .toList();
    } else if (payload['data'] is List) {
      items = (payload['data'] as List)
          .map<MaintenanceRequest>(
            (e) => MaintenanceRequest.fromJson(e as Map<String, dynamic>),
      )
          .toList();
    } else {
      items = const <MaintenanceRequest>[];
    }

    return RequestsPage(
      content: items,
      totalElements: payload['totalElements'] ?? items.length,
      totalPages: payload['totalPages'] ?? 1,
      number: payload['number'] ?? 0,
      size: payload['size'] ?? items.length,
      first: payload['first'] ?? (payload['number'] == 0),
      last: payload['last'] ?? true,
    );
  }
}

class Analytics {
  final int totalRequests;
  final int openRequests;
  final int inProgressRequests;
  final int completedRequests;
  final int cancelledRequests;
  final double? averageCompletionTime;
  final Map<String, int> requestsByCategory;
  final Map<String, int> requestsByPriority;
  final Map<String, int> requestsByStatus;
  final double totalMaintenanceCost;

  Analytics({
    required this.totalRequests,
    required this.openRequests,
    required this.inProgressRequests,
    required this.completedRequests,
    required this.cancelledRequests,
    this.averageCompletionTime,
    required this.requestsByCategory,
    required this.requestsByPriority,
    required this.requestsByStatus,
    required this.totalMaintenanceCost,
  });

  factory Analytics.fromJson(Map<String, dynamic> json) {
    return Analytics(
      totalRequests: json['totalRequests'] ?? 0,
      openRequests: json['openRequests'] ?? 0,
      inProgressRequests: json['inProgressRequests'] ?? 0,
      completedRequests: json['completedRequests'] ?? 0,
      cancelledRequests: json['cancelledRequests'] ?? 0,
      averageCompletionTime:
      json['averageCompletionTime'] == null ? null : (json['averageCompletionTime'] as num).toDouble(),
      requestsByCategory: json['requestsByCategory'] is Map
          ? Map<String, int>.from(json['requestsByCategory'] as Map)
          : <String, int>{},
      requestsByPriority: json['requestsByPriority'] is Map
          ? Map<String, int>.from(json['requestsByPriority'] as Map)
          : <String, int>{},
      requestsByStatus: json['requestsByStatus'] is Map
          ? Map<String, int>.from(json['requestsByStatus'] as Map)
          : <String, int>{},
      totalMaintenanceCost:
      json['totalMaintenanceCost'] == null ? 0.0 : (json['totalMaintenanceCost'] as num).toDouble(),
    );
  }
}

// ───────────────────────────────── Error ─────────────────────────────────

class ApiException implements Exception {
  final String message;
  final int statusCode;
  ApiException(this.message, this.statusCode);
  @override
  String toString() => message;
}
