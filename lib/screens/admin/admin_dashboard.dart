import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/auth/auth_event.dart';
import '../../blocs/auth/auth_state.dart';
import '../../blocs/leave/leave_bloc.dart';
import '../../blocs/leave/leave_event.dart';
import '../../blocs/leave/leave_state.dart';
import '../../core/theme.dart';
import '../../services/api/api_service.dart';
import '../../models/leave/leave.dart';
import '../../models/attendance/attendance.dart';
import 'admin_leave_approval_screen.dart';
import 'admin_attendance_management_screen.dart';

enum AdminSection {
  dashboard,
  attendanceManagement,
  leaveApproval,
  settings,
}

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  AdminSection _selectedSection = AdminSection.dashboard;

  int _totalEmployees = 0;
  double _attendancePercentage = 0.0;
  int _pendingLeaves = 0;
  bool _isLoading = true;
  List<int> _weeklyAttendance = [];
  List<String> _weekDays = [];

  void _onSectionSelected(AdminSection section) {
    setState(() {
      _selectedSection = section;
    });
  }

  @override
  void initState() {
    super.initState();
    _fetchKPIs();
  }

  Future<void> _fetchKPIs() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final apiService = context.read<ApiService>();

      // Fetch total employees
      _totalEmployees = await apiService.getTotalEmployees();

      // Fetch today's attendance
      final today = DateTime.now();
      final startOfDay = DateTime(today.year, today.month, today.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));
      final attendances = await apiService.getAllAttendance(startDate: startOfDay, endDate: endOfDay);

      // Calculate attendance percentage
      if (_totalEmployees > 0) {
        final uniqueUsers = attendances.map((a) => a.userId).toSet().length;
        _attendancePercentage = (uniqueUsers / _totalEmployees) * 100;
      }

      // Fetch weekly attendance data
      _weeklyAttendance = [];
      _weekDays = [];
      for (int i = 6; i >= 0; i--) {
        final day = DateTime.now().subtract(Duration(days: i));
        final startOfDay = DateTime(day.year, day.month, day.day);
        final endOfDay = startOfDay.add(const Duration(days: 1));
        final dayAttendances = await apiService.getAllAttendance(startDate: startOfDay, endDate: endOfDay);
        final count = dayAttendances.map((a) => a.userId).toSet().length;
        _weeklyAttendance.add(count);
        _weekDays.add(_getWeekdayName(day.weekday));
      }

      // Fetch pending leaves using LeaveBloc
      context.read<LeaveBloc>().add(AdminLeaveHistoryRequested());
    } catch (e) {
      // Handle error, maybe show snackbar
      print('Error fetching KPIs: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  String _getWeekdayName(int weekday) {
    switch (weekday) {
      case 1:
        return 'Mon';
      case 2:
        return 'Tue';
      case 3:
        return 'Wed';
      case 4:
        return 'Thu';
      case 5:
        return 'Fri';
      case 6:
        return 'Sat';
      case 7:
        return 'Sun';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 600;

    return BlocListener<LeaveBloc, LeaveState>(
      listener: (context, state) {
        if (state is LeaveHistoryLoaded) {
          setState(() {
            _pendingLeaves = state.leaveRequests.where((leave) => leave.status == LeaveStatus.pending).length;
          });
        }
      },
      child: Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              context.read<AuthBloc>().add(AuthLoggedOut());
            },
          ),
        ],
      ),
      drawer: isSmallScreen ? _buildDrawer() : null,
      body: Row(
        children: [
          if (!isSmallScreen)
            // Sidebar for larger screens
            Container(
              width: 250,
              color: Theme.of(context).colorScheme.surface,
              child: Column(
                children: [
                  const SizedBox(height: 16),
                  _buildNavItem(
                    icon: Icons.dashboard,
                    label: 'Dashboard',
                    section: AdminSection.dashboard,
                  ),
                  _buildNavItem(
                    icon: Icons.people,
                    label: 'Attendance Management',
                    section: AdminSection.attendanceManagement,
                  ),
                  _buildNavItem(
                    icon: Icons.approval,
                    label: 'Leave Approval',
                    section: AdminSection.leaveApproval,
                  ),
                  _buildNavItem(
                    icon: Icons.settings,
                    label: 'Settings',
                    section: AdminSection.settings,
                  ),
                ],
              ),
            ),
          // Main Content
          Expanded(
            child: Container(
              color: Theme.of(context).colorScheme.background,
              child: _buildMainContent(),
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required AdminSection section,
  }) {
    final isSelected = _selectedSection == section;
    return InkWell(
      onTap: () => _onSectionSelected(section),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected
              ? Theme.of(context).colorScheme.primary.withOpacity(0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                color: isSelected
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboardContent() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          GridView.count(
            crossAxisCount: MediaQuery.of(context).size.width > 600 ? 3 : 1,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _buildKPICard(
                icon: Icons.people,
                title: 'Total Employees',
                value: _totalEmployees.toString(),
                onTap: null, // Not clickable
              ),
              _buildKPICard(
                icon: Icons.check_circle,
                title: 'Today\'s Attendance %',
                value: '${_attendancePercentage.toStringAsFixed(1)}%',
                onTap: null, // Not clickable
              ),
              _buildKPICard(
                icon: Icons.pending,
                title: 'Pending Leave Requests',
                value: _pendingLeaves.toString(),
                onTap: () => _onSectionSelected(AdminSection.leaveApproval),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildAttendanceChart(),
        ],
      ),
    );
  }

  Widget _buildKPICard({
    required IconData icon,
    required String title,
    required String value,
    VoidCallback? onTap,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 48,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                value,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAttendanceChart() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Weekly Attendance Trends',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            AspectRatio(
              aspectRatio: 1.5,
              child: BarChart(
                BarChartData(
                  barGroups: List.generate(
                    7,
                    (index) => BarChartGroupData(
                      x: index,
                      barRods: [
                        BarChartRodData(
                          toY: _weeklyAttendance.isNotEmpty ? _weeklyAttendance[index].toDouble() : 0,
                          color: Theme.of(context).colorScheme.primary,
                          width: 20,
                        ),
                      ],
                    ),
                  ),
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          if (value.toInt() < _weekDays.length) {
                            return Text(
                              _weekDays[value.toInt()],
                              style: const TextStyle(fontSize: 12),
                            );
                          }
                          return const Text('');
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: true),
                    ),
                    topTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  gridData: FlGridData(show: true),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainContent() {
    switch (_selectedSection) {
      case AdminSection.dashboard:
        return _buildDashboardContent();
      case AdminSection.attendanceManagement:
        return const AdminAttendanceManagementScreen();
      case AdminSection.leaveApproval:
        return const AdminLeaveApprovalScreen();
      case AdminSection.settings:
        return const Center(
          child: Text('Settings Content Placeholder'),
        );
    }
  }

  Widget _buildDrawer() {
    return Drawer(
      child: Column(
        children: [
          const SizedBox(height: 16),
          _buildNavItem(
            icon: Icons.dashboard,
            label: 'Dashboard',
            section: AdminSection.dashboard,
          ),
          _buildNavItem(
            icon: Icons.people,
            label: 'Attendance Management',
            section: AdminSection.attendanceManagement,
          ),
          _buildNavItem(
            icon: Icons.approval,
            label: 'Leave Approval',
            section: AdminSection.leaveApproval,
          ),
          _buildNavItem(
            icon: Icons.settings,
            label: 'Settings',
            section: AdminSection.settings,
          ),
        ],
      ),
    );
  }
}