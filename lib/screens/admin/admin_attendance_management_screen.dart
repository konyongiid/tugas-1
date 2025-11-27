import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../models/attendance/attendance.dart';
import '../../models/user/user.dart';
import '../../services/api/api_service.dart';

class AdminAttendanceManagementScreen extends StatefulWidget {
  const AdminAttendanceManagementScreen({super.key});

  @override
  State<AdminAttendanceManagementScreen> createState() => _AdminAttendanceManagementScreenState();
}

class _AdminAttendanceManagementScreenState extends State<AdminAttendanceManagementScreen> {
  DateTime _selectedDate = DateTime.now();
  List<Attendance> _attendanceRecords = [];
  List<User> _users = [];
  bool _isLoading = false;
  AttendanceStatus? _filterStatus;

  @override
  void initState() {
    super.initState();
    _fetchUsers();
    _fetchAttendanceData();
  }

  Future<void> _fetchUsers() async {
    try {
      final apiService = context.read<ApiService>();
      final users = await apiService.getAllUsers();
      setState(() {
        _users = users;
      });
    } catch (e) {
      // Handle error
      print('Error fetching users: $e');
    }
  }

  Future<void> _fetchAttendanceData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final apiService = context.read<ApiService>();
      final startDate = DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day);
      final endDate = startDate.add(const Duration(days: 1));
      final records = await apiService.getAllAttendance(startDate: startDate, endDate: endDate);
      setState(() {
        _attendanceRecords = records;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      // Handle error
      print('Error fetching attendance: $e');
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
      _fetchAttendanceData();
    }
  }

  String _getEmployeeName(int userId) {
    final user = _users.firstWhere(
      (user) => user.id == userId,
      orElse: () => User(id: userId, name: 'Unknown', email: '', role: ''),
    );
    return user.name;
  }

  String _formatTime(DateTime? timestamp) {
    if (timestamp == null) return '-';
    return DateFormat('HH:mm').format(timestamp);
  }

  String _getLocation(Attendance attendance) {
    if (attendance.latitude != null && attendance.longitude != null) {
      return '${attendance.latitude!.toStringAsFixed(4)}, ${attendance.longitude!.toStringAsFixed(4)}';
    }
    return '-';
  }

  List<Attendance> get _filteredRecords {
    if (_filterStatus == null) return _attendanceRecords;
    return _attendanceRecords.where((record) => record.status == _filterStatus).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with date picker and filters
          Row(
            children: [
              Expanded(
                child: Text(
                  'Attendance Management',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => _selectDate(context),
                icon: const Icon(Icons.calendar_today),
                label: Text(DateFormat('MMM dd, yyyy').format(_selectedDate)),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Filter chips
          Row(
            children: [
              const Text('Filter by status: '),
              const SizedBox(width: 8),
              FilterChip(
                label: const Text('All'),
                selected: _filterStatus == null,
                onSelected: (selected) {
                  setState(() {
                    _filterStatus = null;
                  });
                },
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: const Text('Present'),
                selected: _filterStatus == AttendanceStatus.present,
                onSelected: (selected) {
                  setState(() {
                    _filterStatus = selected ? AttendanceStatus.present : null;
                  });
                },
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: const Text('Late'),
                selected: _filterStatus == AttendanceStatus.late,
                onSelected: (selected) {
                  setState(() {
                    _filterStatus = selected ? AttendanceStatus.late : null;
                  });
                },
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: const Text('Absent'),
                selected: _filterStatus == AttendanceStatus.absent,
                onSelected: (selected) {
                  setState(() {
                    _filterStatus = selected ? AttendanceStatus.absent : null;
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Attendance records table
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredRecords.isEmpty
                    ? const Center(child: Text('No attendance records found for selected date'))
                    : SingleChildScrollView(
                        child: DataTable(
                          columns: const [
                            DataColumn(label: Text('Employee')),
                            DataColumn(label: Text('Check-in')),
                            DataColumn(label: Text('Check-out')),
                            DataColumn(label: Text('Status')),
                            DataColumn(label: Text('Location')),
                          ],
                          rows: _filteredRecords.map((record) {
                            final checkInTime = record.type == AttendanceType.checkIn ? record.timestamp : null;
                            final checkOutTime = record.type == AttendanceType.checkOut ? record.timestamp : null;

                            return DataRow(cells: [
                              DataCell(Text(_getEmployeeName(record.userId))),
                              DataCell(Text(_formatTime(checkInTime))),
                              DataCell(Text(_formatTime(checkOutTime))),
                              DataCell(
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: _getStatusColor(record.status),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    record.statusString,
                                    style: const TextStyle(color: Colors.white, fontSize: 12),
                                  ),
                                ),
                              ),
                              DataCell(Text(_getLocation(record))),
                            ]);
                          }).toList(),
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(AttendanceStatus status) {
    switch (status) {
      case AttendanceStatus.present:
        return Colors.green;
      case AttendanceStatus.late:
        return Colors.orange;
      case AttendanceStatus.absent:
        return Colors.red;
      case AttendanceStatus.remote:
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }
}