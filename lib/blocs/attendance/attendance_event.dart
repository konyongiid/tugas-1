import 'package:equatable/equatable.dart';
import '../../models/attendance/attendance.dart';

abstract class AttendanceEvent extends Equatable {
  const AttendanceEvent();

  @override
  List<Object?> get props => [];
}

class AttendanceStarted extends AttendanceEvent {}

class AttendanceCameraInitialized extends AttendanceEvent {
  final bool isInitialized;

  const AttendanceCameraInitialized(this.isInitialized);

  @override
  List<Object?> get props => [isInitialized];
}

class AttendanceFaceDetected extends AttendanceEvent {
  final bool faceDetected;
  final double? confidence;

  const AttendanceFaceDetected(this.faceDetected, this.confidence);

  @override
  List<Object?> get props => [faceDetected, confidence];
}

class AttendanceLocationValidated extends AttendanceEvent {
  final bool isWithinGeofence;
  final double distance;

  const AttendanceLocationValidated(this.isWithinGeofence, this.distance);

  @override
  List<Object?> get props => [isWithinGeofence, distance];
}

class AttendancePhotoCaptured extends AttendanceEvent {
  final String photoPath;

  const AttendancePhotoCaptured(this.photoPath);

  @override
  List<Object?> get props => [photoPath];
}

class AttendanceSubmitted extends AttendanceEvent {
  final AttendanceType type;
  final String? notes;

  const AttendanceSubmitted(this.type, this.notes);

  @override
  List<Object?> get props => [type, notes];
}

class AttendanceHistoryRequested extends AttendanceEvent {
  final DateTime? startDate;
  final DateTime? endDate;

  const AttendanceHistoryRequested({this.startDate, this.endDate});

  @override
  List<Object?> get props => [startDate, endDate];
}

class AttendanceReset extends AttendanceEvent {}