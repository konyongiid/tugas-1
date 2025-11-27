import 'package:equatable/equatable.dart';
import '../../models/leave/leave.dart';

abstract class LeaveState extends Equatable {
  const LeaveState();

  @override
  List<Object?> get props => [];
}

class LeaveInitial extends LeaveState {}

class LeaveLoading extends LeaveState {}

class LeaveRequestFormReady extends LeaveState {}

class LeaveSubmitting extends LeaveState {}

class LeaveSuccess extends LeaveState {
  final String message;

  const LeaveSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class LeaveHistoryLoaded extends LeaveState {
  final List<Leave> leaveRequests;

  const LeaveHistoryLoaded(this.leaveRequests);

  @override
  List<Object?> get props => [leaveRequests];
}

class LeaveError extends LeaveState {
  final String message;
  final LeaveErrorType type;

  const LeaveError(this.message, this.type);

  @override
  List<Object?> get props => [message, type];
}

enum LeaveErrorType {
  validationError,
  networkError,
  permissionError,
  unknown,
}