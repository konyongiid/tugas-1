import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../blocs/leave/leave_bloc.dart';
import '../../blocs/leave/leave_event.dart';
import '../../blocs/leave/leave_state.dart';
import '../../models/leave/leave.dart';
import '../../models/user/user.dart';
import '../../services/api/api_service.dart';

class AdminLeaveApprovalScreen extends StatefulWidget {
  const AdminLeaveApprovalScreen({super.key});

  @override
  State<AdminLeaveApprovalScreen> createState() => _AdminLeaveApprovalScreenState();
}

class _AdminLeaveApprovalScreenState extends State<AdminLeaveApprovalScreen> {
  List<Leave> _allLeaves = [];
  Map<int, User> _users = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final apiService = context.read<ApiService>();

      // Fetch all leaves
      context.read<LeaveBloc>().add(AdminLeaveHistoryRequested());

      // Fetch all users
      final users = await apiService.getAllUsers();
      _users = {for (var user in users) user.id: user};
    } catch (e) {
      // Handle error, maybe show snackbar
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error fetching data: $e')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  List<Leave> get _pendingLeaves => _allLeaves.where((leave) => leave.status == LeaveStatus.pending).toList();

  void _approveLeave(Leave leave) {
    context.read<LeaveBloc>().add(LeaveStatusUpdated(
      leaveId: leave.id,
      status: LeaveStatus.approved,
    ));
  }

  void _rejectLeave(Leave leave) {
    final TextEditingController notesController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reject Leave Request'),
        content: TextField(
          controller: notesController,
          decoration: const InputDecoration(
            labelText: 'Admin Notes (optional)',
            hintText: 'Reason for rejection',
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<LeaveBloc>().add(LeaveStatusUpdated(
                leaveId: leave.id,
                status: LeaveStatus.rejected,
                adminNotes: notesController.text.trim().isEmpty ? null : notesController.text.trim(),
              ));
              Navigator.of(context).pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Reject'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<LeaveBloc, LeaveState>(
      listener: (context, state) {
        if (state is LeaveHistoryLoaded) {
          setState(() {
            _allLeaves = state.leaveRequests;
          });
        } else if (state is LeaveError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: ${state.message}')),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Leave Approval'),
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _pendingLeaves.isEmpty
                ? const Center(
                    child: Text(
                      'No pending leave requests',
                      style: TextStyle(fontSize: 18),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _pendingLeaves.length,
                    itemBuilder: (context, index) {
                      final leave = _pendingLeaves[index];
                      final user = _users[leave.userId];

                      return Card(
                        margin: const EdgeInsets.only(bottom: 16),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Employee: ${user?.name ?? 'Unknown'}',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Type: ${leave.typeString}',
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Dates: ${leave.startDate.toLocal().toString().split(' ')[0]} - ${leave.endDate.toLocal().toString().split(' ')[0]} (${leave.duration} days)',
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Reason: ${leave.reason}',
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Status: ${leave.statusString}',
                                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                  color: Colors.orange,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  ElevatedButton(
                                    onPressed: () => _approveLeave(leave),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.green,
                                      foregroundColor: Colors.white,
                                    ),
                                    child: const Text('Approve'),
                                  ),
                                  const SizedBox(width: 12),
                                  ElevatedButton(
                                    onPressed: () => _rejectLeave(leave),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.red,
                                      foregroundColor: Colors.white,
                                    ),
                                    child: const Text('Reject'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}