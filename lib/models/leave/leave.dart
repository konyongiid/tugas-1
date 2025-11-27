enum LeaveType { annual, sick, personal, maternity, other }
enum LeaveStatus { pending, approved, rejected }

class Leave {
  final int id;
  final int userId;
  final LeaveType type;
  final LeaveStatus status;
  final DateTime startDate;
  final DateTime endDate;
  final String reason;
  final String? attachmentUrl; // For doctor's note, etc.
  final String? adminNotes;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Leave({
    required this.id,
    required this.userId,
    required this.type,
    required this.status,
    required this.startDate,
    required this.endDate,
    required this.reason,
    this.attachmentUrl,
    this.adminNotes,
    this.createdAt,
    this.updatedAt,
  });

  factory Leave.fromJson(Map<String, dynamic> json) {
    return Leave(
      id: json['id'],
      userId: json['user_id'],
      type: LeaveType.values[json['type']],
      status: LeaveStatus.values[json['status']],
      startDate: DateTime.parse(json['start_date']),
      endDate: DateTime.parse(json['end_date']),
      reason: json['reason'],
      attachmentUrl: json['attachment_url'],
      adminNotes: json['admin_notes'],
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'type': type.index,
      'status': status.index,
      'start_date': startDate.toIso8601String().split('T').first,
      'end_date': endDate.toIso8601String().split('T').first,
      'reason': reason,
      'attachment_url': attachmentUrl,
      'admin_notes': adminNotes,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  Leave copyWith({
    int? id,
    int? userId,
    LeaveType? type,
    LeaveStatus? status,
    DateTime? startDate,
    DateTime? endDate,
    String? reason,
    String? attachmentUrl,
    String? adminNotes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Leave(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      status: status ?? this.status,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      reason: reason ?? this.reason,
      attachmentUrl: attachmentUrl ?? this.attachmentUrl,
      adminNotes: adminNotes ?? this.adminNotes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  int get duration => endDate.difference(startDate).inDays + 1;
  String get typeString => type.toString().split('.').last.toUpperCase();
  String get statusString => status.toString().split('.').last.toUpperCase();
}