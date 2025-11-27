import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:camera/camera.dart';
import '../../blocs/attendance/attendance_bloc.dart';
import '../../blocs/attendance/attendance_event.dart';
import '../../blocs/attendance/attendance_state.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/auth/auth_state.dart';
import '../../models/attendance/attendance.dart';
import '../../services/api/api_service.dart';
import '../../services/local/local_storage_service.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthBloc>().state;
    if (authState is! AuthAuthenticated) {
      return const SizedBox.shrink();
    }

    return BlocProvider(
      create: (context) => AttendanceBloc(
        context.read<ApiService>(),
        context.read<LocalStorageService>(),
        authState.user,
      )..add(AttendanceStarted()),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Attendance'),
          backgroundColor: Theme.of(context).primaryColor,
          foregroundColor: Colors.white,
        ),
        body: BlocConsumer<AttendanceBloc, AttendanceState>(
          listener: (context, state) {
            if (state is AttendanceSuccess) {
              _showSuccessDialog(context, state.message);
            } else if (state is AttendanceError) {
              _showErrorDialog(context, state.message);
            }
          },
          builder: (context, state) {
            return _buildBody(context, state);
          },
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, AttendanceState state) {
    return Column(
      children: [
        Expanded(
          flex: 3,
          child: _buildCameraPreview(state),
        ),
        Expanded(
          flex: 2,
          child: _buildStatusPanel(context, state),
        ),
      ],
    );
  }

  Widget _buildCameraPreview(AttendanceState state) {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _getBorderColor(state),
          width: 3,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(13),
        child: Stack(
          children: [
            if (state is AttendanceCameraReady && state.isInitialized)
              CameraPreview(
                context.read<AttendanceBloc>().cameraController!,
              )
            else
              Container(
                color: Colors.black,
                child: const Center(
                  child: CircularProgressIndicator(
                    color: Colors.white,
                  ),
                ),
              ),
            _buildFaceDetectionOverlay(state),
            _buildCameraOverlay(state),
          ],
        ),
      ),
    );
  }

  Widget _buildFaceDetectionOverlay(AttendanceState state) {
    if (state is AttendanceFaceScanning) {
      return Positioned.fill(
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(
              color: state.faceDetected ? Colors.green : Colors.red,
              width: 4,
            ),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Align(
            alignment: Alignment.topCenter,
            child: Container(
              margin: const EdgeInsets.only(top: 16),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: state.faceDetected ? Colors.green : Colors.red,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                state.faceDetected ? 'Face Detected' : 'No Face Detected',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildCameraOverlay(AttendanceState state) {
    return Positioned(
      bottom: 16,
      left: 16,
      right: 16,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildStatusIndicator(
                'Camera',
                state is AttendanceCameraReady && state.isInitialized,
                Icons.camera_alt,
              ),
              _buildStatusIndicator(
                'Face',
                state is AttendanceFaceScanning && state.faceDetected,
                Icons.face,
              ),
              _buildStatusIndicator(
                'Liveness',
                _getLivenessStatus(state),
                Icons.security,
              ),
              _buildStatusIndicator(
                'Location',
                state is AttendanceLocationChecking && state.isWithinGeofence,
                Icons.location_on,
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildPhotoCaptureButton(state),
        ],
      ),
    );
  }

  Widget _buildPhotoCaptureButton(AttendanceState state) {
    final canCapture = state is AttendanceFaceScanning && state.faceDetected;

    return FloatingActionButton(
      onPressed: canCapture ? () => _capturePhoto(context) : null,
      backgroundColor: canCapture ? Colors.blue : Colors.grey,
      child: const Icon(Icons.camera),
    );
  }

  Widget _buildStatusIndicator(String label, bool isActive, IconData icon) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isActive ? Colors.green : Colors.red,
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: Colors.white,
            size: 20,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildStatusPanel(BuildContext context, AttendanceState state) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildLocationStatus(state),
          const SizedBox(height: 16),
          _buildAttendanceButtons(context, state),
          const SizedBox(height: 16),
          _buildAttendanceHistoryButton(context),
        ],
      ),
    );
  }

  Widget _buildLocationStatus(AttendanceState state) {
    String statusText = 'Checking location...';
    Color statusColor = Colors.orange;
    IconData statusIcon = Icons.location_searching;

    if (state is AttendanceLocationChecking) {
      if (state.isWithinGeofence) {
        statusText = 'Within office area (${state.distance.toStringAsFixed(1)}m)';
        statusColor = Colors.green;
        statusIcon = Icons.location_on;
      } else {
        statusText = 'Outside office area (${state.distance.toStringAsFixed(1)}m)';
        statusColor = Colors.red;
        statusIcon = Icons.location_off;
      }
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: statusColor),
      ),
      child: Row(
        children: [
          Icon(statusIcon, color: statusColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              statusText,
              style: TextStyle(
                color: statusColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceButtons(BuildContext context, AttendanceState state) {
    final isReady = state is AttendanceReady ||
        (state is AttendanceFaceScanning && state.faceDetected) ||
        (state is AttendanceLocationChecking && state.isWithinGeofence);

    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: isReady && state is! AttendanceSubmitting
                ? () => _submitAttendance(context, AttendanceType.checkIn)
                : null,
            icon: const Icon(Icons.login),
            label: const Text('Check In'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: isReady && state is! AttendanceSubmitting
                ? () => _submitAttendance(context, AttendanceType.checkOut)
                : null,
            icon: const Icon(Icons.logout),
            label: const Text('Check Out'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAttendanceHistoryButton(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: () => _showAttendanceHistory(context),
      icon: const Icon(Icons.history),
      label: const Text('View Attendance History'),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  void _submitAttendance(BuildContext context, AttendanceType type) {
    context.read<AttendanceBloc>().add(AttendanceSubmitted(type, null));
  }

  bool _getLivenessStatus(AttendanceState state) {
    return context.read<AttendanceBloc>().livenessDetected;
  }

  Future<void> _capturePhoto(BuildContext context) async {
    try {
      final cameraController = context.read<AttendanceBloc>().cameraController;
      if (cameraController != null && cameraController.value.isInitialized) {
        final image = await cameraController.takePicture();
        context.read<AttendanceBloc>().add(AttendancePhotoCaptured(image.path));

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Photo captured successfully')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to capture photo: $e')),
      );
    }
  }

  void _showAttendanceHistory(BuildContext context) {
    context.read<AttendanceBloc>().add(const AttendanceHistoryRequested());
    // Navigate to history screen or show dialog
  }

  void _showSuccessDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Success'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              context.read<AttendanceBloc>().add(AttendanceReset());
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Color _getBorderColor(AttendanceState state) {
    if (state is AttendanceError) return Colors.red;
    if (state is AttendanceSuccess) return Colors.green;
    if (state is AttendanceReady) return Colors.blue;
    return Colors.grey;
  }
}