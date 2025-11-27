import 'package:equatable/equatable.dart';
import '../../models/leave/leave.dart';

abstract class LeaveEvent extends Equatable {
  const LeaveEvent();

  @override
  List<Object?> get props => [];
}

class LeaveStarted extends LeaveEvent {}

class LeaveRequestSubmitted extends LeaveEvent {
  final LeaveType type;
  final DateTime startDate;
  final DateTime endDate;
  final String reason;
  final String? attachmentBase64;

  const LeaveRequestSubmitted({
    required this.type,
    required this.startDate,
    required this.endDate,
    required this.reason,
    this.attachmentBase64,
  });

  @override
  List<Object?> get props => [type, startDate, endDate, reason, attachmentBase64];
}

class LeaveHistoryRequested extends LeaveEvent {}

class LeaveStatusUpdated extends LeaveEvent {
  final int leaveId;
  final LeaveStatus status;
  final String? adminNotes;

  const LeaveStatusUpdated({
    required this.leaveId,
    required this.status,
    this.adminNotes,
  });

  @override
  List<Object?> get props => [leaveId, status, adminNotes];
}

class LeaveReset extends LeaveEvent {}

class AdminLeaveHistoryRequested extends LeaveEvent {}