enum AttendanceType { checkIn, checkOut }
enum AttendanceStatus { present, late, absent, remote }

class Attendance {
  final int id;
  final int userId;
  final AttendanceType type;
  final AttendanceStatus status;
  final DateTime timestamp;
  final double? latitude;
  final double? longitude;
  final String? photoUrl; // For remote attendance
  final String? notes;
  final DateTime? createdAt;

  Attendance({
    required this.id,
    required this.userId,
    required this.type,
    required this.status,
    required this.timestamp,
    this.latitude,
    this.longitude,
    this.photoUrl,
    this.notes,
    this.createdAt,
  });

  factory Attendance.fromJson(Map<String, dynamic> json) {
    return Attendance(
      id: json['id'],
      userId: json['user_id'],
      type: AttendanceType.values[json['type']],
      status: AttendanceStatus.values[json['status']],
      timestamp: DateTime.parse(json['timestamp']),
      latitude: json['latitude']?.toDouble(),
      longitude: json['longitude']?.toDouble(),
      photoUrl: json['photo_url'],
      notes: json['notes'],
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'type': type.index,
      'status': status.index,
      'timestamp': timestamp.toIso8601String(),
      'latitude': latitude,
      'longitude': longitude,
      'photo_url': photoUrl,
      'notes': notes,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  Attendance copyWith({
    int? id,
    int? userId,
    AttendanceType? type,
    AttendanceStatus? status,
    DateTime? timestamp,
    double? latitude,
    double? longitude,
    String? photoUrl,
    String? notes,
    DateTime? createdAt,
  }) {
    return Attendance(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      status: status ?? this.status,
      timestamp: timestamp ?? this.timestamp,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      photoUrl: photoUrl ?? this.photoUrl,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  String get typeString => type == AttendanceType.checkIn ? 'Check In' : 'Check Out';
  String get statusString => status.toString().split('.').last.toUpperCase();
}