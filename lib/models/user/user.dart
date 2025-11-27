class User {
  final int id;
  final String name;
  final String email;
  final String role; // 'employee' or 'admin'
  final String? faceData; // Base64 encoded face data
  final String? department;
  final String? position;
  final DateTime? createdAt;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.faceData,
    this.department,
    this.position,
    this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      role: json['role'],
      faceData: json['face_data'],
      department: json['department'],
      position: json['position'],
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'face_data': faceData,
      'department': department,
      'position': position,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  User copyWith({
    int? id,
    String? name,
    String? email,
    String? role,
    String? faceData,
    String? department,
    String? position,
    DateTime? createdAt,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      faceData: faceData ?? this.faceData,
      department: department ?? this.department,
      position: position ?? this.position,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}