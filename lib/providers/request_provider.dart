// lib/providers/request_provider.dart
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/maintenance_request.dart';

class RequestProvider with ChangeNotifier {
  final ApiService _apiService;

  List<MaintenanceRequest> _requests = [];
  bool _isLoading = false;
  String? _error;
  dynamic _analytics; // whatever ApiService.getAnalytics() returns

  // Pagination
  int _currentPage = 0;
  bool _hasMoreData = true;
  bool _isLoadingMore = false;

  RequestProvider(this._apiService);

  // Getters
  List<MaintenanceRequest> get requests => _requests;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  String? get error => _error;
  dynamic get analytics => _analytics;
  bool get hasMoreData => _hasMoreData;
  int get currentPage => _currentPage;

  Future<void> loadRequests({
    bool refresh = false,
    int? userId,
    String? sortBy,
    String? sortDir,
    // you can still accept these, but your ApiService doesn't support them yet
    RequestStatus? status,
    RequestPriority? priority,   // UNUSED (kept for future)
    RequestCategory? category,   // UNUSED (kept for future)
  }) async {
    if (refresh) {
      _currentPage = 0;
      _hasMoreData = true;
      _requests = [];
    }
    if (!_hasMoreData && !refresh) return;

    if (_currentPage == 0) { _setLoading(true); } else { _setLoadingMore(true); }
    _clearError();

    try {
      final pageResp = await _apiService.getRequests(
        page: _currentPage,
        size: 10,
        sortBy: sortBy ?? 'createdAt',
        sortDir: sortDir ?? 'desc',
        userId: userId,
        // pass only what your ApiService supports; status is usually supported
        status: status == null ? null : MaintenanceRequest.statusToApi(status),
        // priority/category removed because ApiService doesn't accept them
      );

      if (refresh || _currentPage == 0) {
        _requests = pageResp.content;
      } else {
        _requests.addAll(pageResp.content);
      }

      _hasMoreData = !pageResp.last;
      _currentPage = pageResp.number + 1;

      _setLoading(false);
      _setLoadingMore(false);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      _setLoadingMore(false);
    }
  }

  Future<void> loadMoreRequests() async {
    if (!_hasMoreData || _isLoadingMore) return;
    await loadRequests();
  }

  Future<bool> createRequest(Map<String, dynamic> requestData) async {
    _setLoading(true); _clearError();
    try {
      final newRequest = await _apiService.createRequest(requestData);
      _requests.insert(0, newRequest);
      _setLoading(false);
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  Future<bool> updateRequest(int id, Map<String, dynamic> requestData) async {
    _clearError();
    try {
      final updated = await _apiService.updateRequest(id, requestData);
      final idx = _requests.indexWhere((r) => r.id == id);
      if (idx != -1) {
        _requests[idx] = updated;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  Future<bool> deleteRequest(int id) async {
    _clearError();
    final backup = List<MaintenanceRequest>.from(_requests);
    _requests.removeWhere((r) => r.id == id);
    notifyListeners();
    try {
      await _apiService.deleteRequest(id);
      return true;
    } catch (e) {
      _requests = backup;
      _setError(e.toString());
      notifyListeners();
      return false;
    }
  }

  Future<MaintenanceRequest?> getRequest(int id) async {
    _clearError();
    try {
      final req = await _apiService.getRequest(id);
      final idx = _requests.indexWhere((r) => r.id == id);
      if (idx != -1) {
        _requests[idx] = req;
        notifyListeners();
      }
      return req;
    } catch (e) {
      _setError(e.toString());
      return null;
    }
  }

  Future<void> loadAnalytics() async {
    _clearError();
    try {
      final a = await _apiService.getAnalytics(); // returns your service's model
      _analytics = a; // dynamic avoids the type-name collision
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    }
  }

  // ===== UI helpers (enum aware) =====
  List<MaintenanceRequest> getByStatus(RequestStatus status) =>
      _requests.where((r) => r.status == status || (status == RequestStatus.open && r.isOpen)).toList();

  List<MaintenanceRequest> getByPriority(RequestPriority p) =>
      _requests.where((r) => r.priority == p).toList();

  List<MaintenanceRequest> getByCategory(RequestCategory c) =>
      _requests.where((r) => r.category == c).toList();

  List<MaintenanceRequest> getOverdue() =>
      _requests.where((r) => r.isOverdue).toList();

  List<MaintenanceRequest> getHighPriority() =>
      _requests.where((r) => r.isHighPriority).toList();

  List<MaintenanceRequest> search(String query) {
    if (query.isEmpty) return _requests;
    final q = query.toLowerCase();
    return _requests.where((r) {
      final inText = r.title.toLowerCase().contains(q) ||
          (r.description?.toLowerCase().contains(q) ?? false) ||
          (r.location?.toLowerCase().contains(q) ?? false) ||
          (r.floor?.toLowerCase().contains(q) ?? false) ||
          (r.room?.toLowerCase().contains(q) ?? false) ||
          (r.reportedBy?.toLowerCase().contains(q) ?? false) ||
          (r.assignedTo?.toLowerCase().contains(q) ?? false) ||
          r.requester.fullName.toLowerCase().contains(q) ||
          (r.assignee?.fullName.toLowerCase().contains(q) ?? false);
      return inText;
    }).toList();
  }

  Map<RequestStatus, int> countByStatus() {
    final map = <RequestStatus, int>{};
    for (final r in _requests) {
      map[r.status] = (map[r.status] ?? 0) + 1;
    }
    return map;
  }

  Future<void> refresh() async {
    await Future.wait([
      loadRequests(refresh: true),
      loadAnalytics(),
    ]);
  }

  // State helpers
  void _setLoading(bool v)     { _isLoading = v;     notifyListeners(); }
  void _setLoadingMore(bool v) { _isLoadingMore = v; notifyListeners(); }
  void _setError(String e)     { _error = e;         notifyListeners(); }
  void _clearError()           { _error = null; }

  void reset() {
    _requests = [];
    _analytics = null;
    _currentPage = 0;
    _hasMoreData = true;
    _isLoading = false;
    _isLoadingMore = false;
    _error = null;
    notifyListeners();
  }
}
