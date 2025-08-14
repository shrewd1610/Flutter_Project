import 'user.dart';

enum RequestStatus { pending, inProgress, completed, open, cancelled, onHold }

enum RequestPriority { low, medium, high, urgent, critical }

enum RequestCategory {
  furniture,
  electrical,
  plumbing,
  hvac,
  cleaning,
  itEquipment,
  structural,
  safety,
  other,
}

class MaintenanceRequest {
  final int id;
  final String title;
  final String? description;

  final RequestPriority priority;
  final RequestCategory category;
  final RequestStatus status;

  final String? location;
  final String? floor;
  final String? room;

  final String? reportedBy;  // for quick display (name string)
  final String? assignedTo;  // for quick display (name string)

  final User requester;      // richer User object
  final User? assignee;      // richer User object

  final String? notes;

  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? dueDate;
  final DateTime? completedAt;

  const MaintenanceRequest({
    required this.id,
    required this.title,
    this.description,
    required this.priority,
    required this.category,
    required this.status,
    this.location,
    this.floor,
    this.room,
    this.reportedBy,
    this.assignedTo,
    required this.requester,
    this.assignee,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.dueDate,
    this.completedAt,
  });

  // ---------- Enum helpers ----------
  static RequestStatus _statusFrom(dynamic v) {
    final s = (v ?? '').toString().toUpperCase();
    switch (s) {
      case 'PENDING':
        return RequestStatus.pending;
      case 'IN_PROGRESS':
        return RequestStatus.inProgress;
      case 'COMPLETED':
        return RequestStatus.completed;
      case 'OPEN':
        return RequestStatus.open;
      case 'CANCELLED':
        return RequestStatus.cancelled;
      case 'ON_HOLD':
        return RequestStatus.onHold;
      default:
      // default to OPEN to match your current backend expectations
        return RequestStatus.open;
    }
  }

  static String statusToApi(RequestStatus s) {
    switch (s) {
      case RequestStatus.pending:
        return 'PENDING';
      case RequestStatus.inProgress:
        return 'IN_PROGRESS';
      case RequestStatus.completed:
        return 'COMPLETED';
      case RequestStatus.open:
        return 'OPEN';
      case RequestStatus.cancelled:
        return 'CANCELLED';
      case RequestStatus.onHold:
        return 'ON_HOLD';
    }
  }

  static RequestPriority _priorityFrom(dynamic v) {
    final s = (v ?? '').toString().toUpperCase();
    switch (s) {
      case 'LOW':
        return RequestPriority.low;
      case 'MEDIUM':
        return RequestPriority.medium;
      case 'HIGH':
        return RequestPriority.high;
      case 'URGENT':
        return RequestPriority.urgent;
      case 'CRITICAL':
        return RequestPriority.critical;
      default:
        return RequestPriority.medium;
    }
  }

  static String priorityToApi(RequestPriority p) {
    switch (p) {
      case RequestPriority.low:
        return 'LOW';
      case RequestPriority.medium:
        return 'MEDIUM';
      case RequestPriority.high:
        return 'HIGH';
      case RequestPriority.urgent:
        return 'URGENT';
      case RequestPriority.critical:
        return 'CRITICAL';
    }
  }

  static RequestCategory _categoryFrom(dynamic v) {
    final s = (v ?? '').toString().toUpperCase();
    switch (s) {
      case 'FURNITURE':
        return RequestCategory.furniture;
      case 'ELECTRICAL':
        return RequestCategory.electrical;
      case 'PLUMBING':
        return RequestCategory.plumbing;
      case 'HVAC':
      case 'HVAC/CLIMATE CONTROL':
        return RequestCategory.hvac;
      case 'CLEANING':
        return RequestCategory.cleaning;
      case 'IT_EQUIPMENT':
      case 'IT':
        return RequestCategory.itEquipment;
      case 'STRUCTURAL':
        return RequestCategory.structural;
      case 'SAFETY':
        return RequestCategory.safety;
      default:
        return RequestCategory.other;
    }
  }

  static String categoryToApi(RequestCategory c) {
    switch (c) {
      case RequestCategory.furniture:
        return 'FURNITURE';
      case RequestCategory.electrical:
        return 'ELECTRICAL';
      case RequestCategory.plumbing:
        return 'PLUMBING';
      case RequestCategory.hvac:
        return 'HVAC';
      case RequestCategory.cleaning:
        return 'CLEANING';
      case RequestCategory.itEquipment:
        return 'IT_EQUIPMENT';
      case RequestCategory.structural:
        return 'STRUCTURAL';
      case RequestCategory.safety:
        return 'SAFETY';
      case RequestCategory.other:
        return 'OTHER';
    }
  }

  // ---------- Date & primitive helpers ----------
  static DateTime? _parseDateN(dynamic v) {
    if (v == null) return null;
    if (v is int) return DateTime.fromMillisecondsSinceEpoch(v);
    return DateTime.tryParse(v.toString());
  }

  static DateTime _parseDateOrNow(dynamic v) =>
      _parseDateN(v) ?? DateTime.now();

  static int _intFrom(dynamic v) {
    if (v is int) return v;
    if (v is String) return int.tryParse(v) ?? 0;
    return 0;
  }

  static String? _optS(dynamic v) => v?.toString();

  // ---------- JSON ----------
  factory MaintenanceRequest.fromJson(Map<String, dynamic> json) {
    // Be tolerant to both camelCase and snake_case from backend
    dynamic pick(List<String> keys) {
      for (final k in keys) {
        if (json.containsKey(k)) return json[k];
      }
      return null;
    }

    final requesterJson = (pick(['requester', 'requested_by']) ?? {}) as Map<String, dynamic>;
    final assigneeJson = pick(['assignee', 'assigned_to']) as Map<String, dynamic>?;

    return MaintenanceRequest(
      id: _intFrom(pick(['id'])),
      title: (pick(['title']) ?? '').toString(),
      description: _optS(pick(['description'])),

      priority: _priorityFrom(pick(['priority'])),
      category: _categoryFrom(pick(['category', 'type'])),
      status: _statusFrom(pick(['status'])),

      location: _optS(pick(['location'])),
      floor: _optS(pick(['floor'])),
      room: _optS(pick(['room'])),

      reportedBy: _optS(pick(['reportedBy', 'reported_by'])),
      assignedTo: _optS(pick(['assignedTo', 'assigned_to'])),

      requester: User.fromJson(requesterJson),
      assignee: assigneeJson == null ? null : User.fromJson(assigneeJson),

      notes: _optS(pick(['notes'])),

      createdAt: _parseDateOrNow(pick(['createdAt', 'created_at'])),
      updatedAt: _parseDateOrNow(pick(['updatedAt', 'updated_at'])),
      dueDate: _parseDateN(pick(['dueDate', 'due_date'])),
      completedAt: _parseDateN(pick(['completedAt', 'completed_at'])),
    );
  }

  Map<String, dynamic> toJson({bool snakeCase = false}) {
    String k(String camel, String snake) => snakeCase ? snake : camel;

    return {
      'id': id,
      'title': title,
      'description': description,

      'priority': priorityToApi(priority),
      'category': categoryToApi(category),
      'status': statusToApi(status),

      'location': location,
      'floor': floor,
      'room': room,

      k('reportedBy', 'reported_by'): reportedBy,
      k('assignedTo', 'assigned_to'): assignedTo,

      'requester': requester.toJson(),
      'assignee': assignee?.toJson(),

      'notes': notes,

      k('createdAt', 'created_at'): createdAt.toIso8601String(),
      k('updatedAt', 'updated_at'): updatedAt.toIso8601String(),
      k('dueDate', 'due_date'): dueDate?.toIso8601String(),
      k('completedAt', 'completed_at'): completedAt?.toIso8601String(),
    };
  }

  // ---------- UI helpers ----------
  bool get isOpen => status == RequestStatus.open || status == RequestStatus.pending;
  bool get isInProgress => status == RequestStatus.inProgress;
  bool get isCompleted => status == RequestStatus.completed;
  bool get isCancelled => status == RequestStatus.cancelled;
  bool get isOnHold => status == RequestStatus.onHold;

  bool get isOverdue {
    if (dueDate == null || isCompleted) return false;
    return DateTime.now().isAfter(dueDate!);
  }

  bool get isHighPriority =>
      priority == RequestPriority.high ||
          priority == RequestPriority.urgent ||
          priority == RequestPriority.critical;

  String get formattedCreatedDate =>
      '${createdAt.day}/${createdAt.month}/${createdAt.year}';

  String get formattedDueDate =>
      dueDate == null ? 'No due date' : '${dueDate!.day}/${dueDate!.month}/${dueDate!.year}';

  String get categoryDisplay {
    switch (category) {
      case RequestCategory.furniture: return '🪑 Furniture';
      case RequestCategory.electrical: return '⚡ Electrical';
      case RequestCategory.plumbing: return '🚿 Plumbing';
      case RequestCategory.hvac: return '❄️ HVAC';
      case RequestCategory.cleaning: return '🧽 Cleaning';
      case RequestCategory.itEquipment: return '💻 IT Equipment';
      case RequestCategory.structural: return '🏗️ Structural';
      case RequestCategory.safety: return '🛡️ Safety';
      case RequestCategory.other: return '🔧 Other';
    }
  }

  // ---------- ergonomics ----------
  MaintenanceRequest copyWith({
    int? id,
    String? title,
    String? description,
    RequestPriority? priority,
    RequestCategory? category,
    RequestStatus? status,
    String? location,
    String? floor,
    String? room,
    String? reportedBy,
    String? assignedTo,
    User? requester,
    User? assignee,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? dueDate,
    DateTime? completedAt,
  }) {
    return MaintenanceRequest(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      category: category ?? this.category,
      status: status ?? this.status,
      location: location ?? this.location,
      floor: floor ?? this.floor,
      room: room ?? this.room,
      reportedBy: reportedBy ?? this.reportedBy,
      assignedTo: assignedTo ?? this.assignedTo,
      requester: requester ?? this.requester,
      assignee: assignee ?? this.assignee,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      dueDate: dueDate ?? this.dueDate,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  @override
  String toString() =>
      'MaintenanceRequest(id: $id, title: $title, status: ${statusToApi(status)}, priority: ${priorityToApi(priority)})';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is MaintenanceRequest &&
              runtimeType == other.runtimeType &&
              id == other.id &&
              title == other.title &&
              description == other.description &&
              priority == other.priority &&
              category == other.category &&
              status == other.status &&
              location == other.location &&
              floor == other.floor &&
              room == other.room &&
              reportedBy == other.reportedBy &&
              assignedTo == other.assignedTo &&
              requester == other.requester &&
              assignee == other.assignee &&
              notes == other.notes &&
              createdAt == other.createdAt &&
              updatedAt == other.updatedAt &&
              dueDate == other.dueDate &&
              completedAt == other.completedAt;

  @override
  int get hashCode =>
      id.hashCode ^
      title.hashCode ^
      (description?.hashCode ?? 0) ^
      priority.hashCode ^
      category.hashCode ^
      status.hashCode ^
      (location?.hashCode ?? 0) ^
      (floor?.hashCode ?? 0) ^
      (room?.hashCode ?? 0) ^
      (reportedBy?.hashCode ?? 0) ^
      (assignedTo?.hashCode ?? 0) ^
      requester.hashCode ^
      (assignee?.hashCode ?? 0) ^
      (notes?.hashCode ?? 0) ^
      createdAt.hashCode ^
      updatedAt.hashCode ^
      (dueDate?.hashCode ?? 0) ^
      (completedAt?.hashCode ?? 0);
}
