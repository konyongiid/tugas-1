import 'dart:convert';
import 'dart:io';
import 'package:bloc/bloc.dart';
import '../../models/leave/leave.dart';
import '../../models/user/user.dart';
import '../../services/api/api_service.dart';
import '../../services/local/local_storage_service.dart';
import 'leave_event.dart';
import 'leave_state.dart';

class LeaveBloc extends Bloc<LeaveEvent, LeaveState> {
  final ApiService _apiService;
  final LocalStorageService _localStorage;
  final User _currentUser;

  LeaveBloc(this._apiService, this._localStorage, this._currentUser)
      : super(LeaveInitial()) {
    on<LeaveStarted>(_onLeaveStarted);
    on<LeaveRequestSubmitted>(_onLeaveRequestSubmitted);
    on<LeaveHistoryRequested>(_onLeaveHistoryRequested);
    on<LeaveStatusUpdated>(_onLeaveStatusUpdated);
    on<LeaveReset>(_onLeaveReset);
    on<AdminLeaveHistoryRequested>(_onAdminLeaveHistoryRequested);
  }

  void _onLeaveStarted(
    LeaveStarted event,
    Emitter<LeaveState> emit,
  ) {
    emit(LeaveRequestFormReady());
  }

  Future<void> _onLeaveRequestSubmitted(
    LeaveRequestSubmitted event,
    Emitter<LeaveState> emit,
  ) async {
    // Validation
    if (event.startDate.isAfter(event.endDate)) {
      emit(const LeaveError('Start date cannot be after end date', LeaveErrorType.validationError));
      return;
    }

    if (event.reason.trim().isEmpty) {
      emit(const LeaveError('Reason is required', LeaveErrorType.validationError));
      return;
    }

    emit(LeaveSubmitting());

    try {
      final response = await _apiService.submitLeaveRequest(
        type: event.type,
        startDate: event.startDate,
        endDate: event.endDate,
        reason: event.reason.trim(),
        attachmentBase64: event.attachmentBase64,
      );

      emit(LeaveSuccess('Leave request submitted successfully'));
    } catch (e) {
      emit(LeaveError(e.toString(), LeaveErrorType.networkError));
    }
  }

  Future<void> _onLeaveHistoryRequested(
    LeaveHistoryRequested event,
    Emitter<LeaveState> emit,
  ) async {
    emit(LeaveLoading());

    try {
      final leaveRequests = await _apiService.getLeaveRequests(_currentUser.id);
      emit(LeaveHistoryLoaded(leaveRequests));
    } catch (e) {
      emit(LeaveError(e.toString(), LeaveErrorType.networkError));
    }
  }

  Future<void> _onLeaveStatusUpdated(
    LeaveStatusUpdated event,
    Emitter<LeaveState> emit,
  ) async {
    emit(LeaveLoading());

    try {
      await _apiService.updateLeaveStatus(
        event.leaveId,
        event.status,
        adminNotes: event.adminNotes,
      );

      // Reload the leave history to reflect the changes
      final leaveRequests = _currentUser.role == 'admin'
          ? await _apiService.getAllLeaves()
          : await _apiService.getLeaveRequests(_currentUser.id);
      emit(LeaveHistoryLoaded(leaveRequests));
    } catch (e) {
      emit(LeaveError(e.toString(), LeaveErrorType.networkError));
    }
  }

  void _onLeaveReset(
    LeaveReset event,
    Emitter<LeaveState> emit,
  ) {
    emit(LeaveInitial());
  }

  Future<void> _onAdminLeaveHistoryRequested(
    AdminLeaveHistoryRequested event,
    Emitter<LeaveState> emit,
  ) async {
    emit(LeaveLoading());

    try {
      final leaveRequests = await _apiService.getAllLeaves();
      emit(LeaveHistoryLoaded(leaveRequests));
    } catch (e) {
      emit(LeaveError(e.toString(), LeaveErrorType.networkError));
    }
  }
}