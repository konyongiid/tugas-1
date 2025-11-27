import 'package:equatable/equatable.dart';
import '../../models/attendance/attendance.dart';

abstract class AttendanceState extends Equatable {
  const AttendanceState();

  @override
  List<Object?> get props => [];
}

class AttendanceInitial extends AttendanceState {}

class AttendanceLoading extends AttendanceState {}

class AttendanceCameraReady extends AttendanceState {
  final bool isInitialized;

  const AttendanceCameraReady(this.isInitialized);

  @override
  List<Object?> get props => [isInitialized];
}

class AttendanceFaceScanning extends AttendanceState {
  final bool faceDetected;
  final double? confidence;

  const AttendanceFaceScanning(this.faceDetected, this.confidence);

  @override
  List<Object?> get props => [faceDetected, confidence];
}

class AttendanceLocationChecking extends AttendanceState {
  final bool isWithinGeofence;
  final double distance;

  const AttendanceLocationChecking(this.isWithinGeofence, this.distance);

  @override
  List<Object?> get props => [isWithinGeofence, distance];
}

class AttendanceReady extends AttendanceState {
  final bool faceDetected;
  final bool isWithinGeofence;
  final double distance;
  final String? photoPath;

  const AttendanceReady({
    required this.faceDetected,
    required this.isWithinGeofence,
    required this.distance,
    this.photoPath,
  });

  @override
  List<Object?> get props => [faceDetected, isWithinGeofence, distance, photoPath];
}

class AttendanceSubmitting extends AttendanceState {}

class AttendanceSuccess extends AttendanceState {
  final Attendance attendance;
  final String message;

  const AttendanceSuccess(this.attendance, this.message);

  @override
  List<Object?> get props => [attendance, message];
}

class AttendanceHistoryLoaded extends AttendanceState {
  final List<Attendance> attendanceHistory;

  const AttendanceHistoryLoaded(this.attendanceHistory);

  @override
  List<Object?> get props => [attendanceHistory];
}

class AttendanceError extends AttendanceState {
  final String message;
  final AttendanceErrorType type;

  const AttendanceError(this.message, this.type);

  @override
  List<Object?> get props => [message, type];
}

enum AttendanceErrorType {
  cameraPermission,
  locationPermission,
  faceNotDetected,
  outsideGeofence,
  networkError,
  validationError,
  unknown,
}