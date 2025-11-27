import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/constants.dart';
import '../../models/user/user.dart';
import '../../models/attendance/attendance.dart';
import '../../models/leave/leave.dart';

class ApiService {
  final String baseUrl = AppConstants.baseUrl;
  String? _token;

  void setToken(String token) {
    _token = token;
  }

  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    if (_token != null) 'Authorization': 'Bearer $_token',
  };

  Future<Map<String, dynamic>> _get(String endpoint) async {
    final response = await http.get(
      Uri.parse('$baseUrl$endpoint'),
      headers: _headers,
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> _post(String endpoint, Map<String, dynamic> data) async {
    final response = await http.post(
      Uri.parse('$baseUrl$endpoint'),
      headers: _headers,
      body: jsonEncode(data),
    );
    return _handleResponse(response);
  }

  Future<Map<String, dynamic>> _put(String endpoint, Map<String, dynamic> data) async {
    final response = await http.put(
      Uri.parse('$baseUrl$endpoint'),
      headers: _headers,
      body: jsonEncode(data),
    );
    return _handleResponse(response);
  }

  Map<String, dynamic> _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body);
    } else {
      throw Exception('API Error: ${response.statusCode} - ${response.body}');
    }
  }

  // Authentication
  Future<Map<String, dynamic>> login(String email, String password) async {
    return await _post('/login', {
      'email': email,
      'password': password,
    });
  }

  Future<Map<String, dynamic>> logout() async {
    return await _post('/logout', {});
  }

  // User
  Future<User> getCurrentUser() async {
    final data = await _get('/user');
    return User.fromJson(data['user']);
  }

  // Attendance
  Future<List<Attendance>> getAttendanceHistory(int userId, {DateTime? startDate, DateTime? endDate}) async {
    final queryParams = <String, String>{};
    if (startDate != null) queryParams['start_date'] = startDate.toIso8601String().split('T').first;
    if (endDate != null) queryParams['end_date'] = endDate.toIso8601String().split('T').first;

    final uri = Uri.parse('$baseUrl/attendance').replace(queryParameters: queryParams);
    final response = await http.get(uri, headers: _headers);
    final data = _handleResponse(response);

    return (data['attendance'] as List).map((item) => Attendance.fromJson(item)).toList();
  }

  Future<Map<String, dynamic>> submitAttendance({
    required AttendanceType type,
    required double latitude,
    required double longitude,
    String? photoBase64,
    String? notes,
  }) async {
    return await _post('/attendance', {
      'type': type.index,
      'latitude': latitude,
      'longitude': longitude,
      'photo': photoBase64,
      'notes': notes,
    });
  }

  // Leave
  Future<List<Leave>> getLeaveRequests(int userId) async {
    final data = await _get('/leaves');
    return (data['leaves'] as List).map((item) => Leave.fromJson(item)).toList();
  }

  Future<Map<String, dynamic>> submitLeaveRequest({
    required LeaveType type,
    required DateTime startDate,
    required DateTime endDate,
    required String reason,
    String? attachmentBase64,
  }) async {
    return await _post('/leaves', {
      'type': type.index,
      'start_date': startDate.toIso8601String().split('T').first,
      'end_date': endDate.toIso8601String().split('T').first,
      'reason': reason,
      'attachment': attachmentBase64,
    });
  }

  // Admin endpoints
  Future<List<User>> getAllUsers() async {
    final data = await _get('/admin/users');
    return (data['users'] as List).map((item) => User.fromJson(item)).toList();
  }

  Future<List<Attendance>> getAllAttendance({DateTime? startDate, DateTime? endDate}) async {
    final queryParams = <String, String>{};
    if (startDate != null) queryParams['start_date'] = startDate.toIso8601String().split('T').first;
    if (endDate != null) queryParams['end_date'] = endDate.toIso8601String().split('T').first;

    final uri = Uri.parse('$baseUrl/admin/attendance').replace(queryParameters: queryParams);
    final response = await http.get(uri, headers: _headers);
    final data = _handleResponse(response);

    return (data['attendance'] as List).map((item) => Attendance.fromJson(item)).toList();
  }

  Future<Map<String, dynamic>> updateLeaveStatus(int leaveId, LeaveStatus status, {String? adminNotes}) async {
    return await _put('/admin/leaves/$leaveId', {
      'status': status.index,
      'admin_notes': adminNotes,
    });
  }

  Future<Map<String, dynamic>> sendAnnouncement(String title, String message, {List<int>? targetUserIds}) async {
    return await _post('/admin/announcements', {
      'title': title,
      'message': message,
      'target_users': targetUserIds,
    });
  }

  Future<int> getTotalEmployees() async {
    final data = await _get('/admin/users/count');
    return data['count'] as int;
  }

  Future<List<Leave>> getAllLeaves() async {
    final data = await _get('/admin/leaves');
    return (data['leaves'] as List).map((item) => Leave.fromJson(item)).toList();
  }
}