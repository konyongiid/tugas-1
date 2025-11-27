import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:bloc/bloc.dart';
import 'package:camera/camera.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_ml_kit/google_ml_kit.dart';
import '../../core/constants.dart';
import '../../models/attendance/attendance.dart';
import '../../models/user/user.dart';
import '../../services/api/api_service.dart';
import '../../services/local/local_storage_service.dart';
import 'attendance_event.dart';
import 'attendance_state.dart';

class AttendanceBloc extends Bloc<AttendanceEvent, AttendanceState> {
  final ApiService _apiService;
  final LocalStorageService _localStorage;
  final User _currentUser;

  CameraController? _cameraController;
  FaceDetector? _faceDetector;
  Timer? _faceDetectionTimer;
  Timer? _locationCheckTimer;

  bool _faceDetected = false;
  bool _isWithinGeofence = false;
  double _distance = 0.0;
  String? _photoPath;

  // Liveness detection
  double? _lastHeadEulerAngleY;
  double? _lastHeadEulerAngleZ;
  bool _livenessDetected = false;
  int _livenessMovements = 0;
  final int _requiredMovements = 2;

  AttendanceBloc(this._apiService, this._localStorage, this._currentUser)
      : super(AttendanceInitial()) {
    on<AttendanceStarted>(_onAttendanceStarted);
    on<AttendanceCameraInitialized>(_onCameraInitialized);
    on<AttendanceFaceDetected>(_onFaceDetected);
    on<AttendanceLocationValidated>(_onLocationValidated);
    on<AttendancePhotoCaptured>(_onPhotoCaptured);
    on<AttendanceSubmitted>(_onAttendanceSubmitted);
    on<AttendanceHistoryRequested>(_onAttendanceHistoryRequested);
    on<AttendanceReset>(_onAttendanceReset);
  }

  Future<void> _onAttendanceStarted(
    AttendanceStarted event,
    Emitter<AttendanceState> emit,
  ) async {
    emit(AttendanceLoading());

    try {
      await _initializeCamera();
      await _initializeFaceDetector();
      await _startLocationMonitoring();
      await _startFaceDetection();
    } catch (e) {
      emit(AttendanceError(e.toString(), AttendanceErrorType.unknown));
    }
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      final frontCamera = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );

      _cameraController = CameraController(
        frontCamera,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await _cameraController!.initialize();
      add(AttendanceCameraInitialized(true));
    } catch (e) {
      add(AttendanceCameraInitialized(false));
      throw Exception('Failed to initialize camera: $e');
    }
  }

  Future<void> _initializeFaceDetector() async {
    _faceDetector = GoogleMlKit.vision.faceDetector(
      FaceDetectorOptions(
        enableClassification: true,
        enableLandmarks: true,
        enableTracking: true,
        minFaceSize: 0.1,
        performanceMode: FaceDetectorMode.fast,
      ),
    );
  }

  Future<void> _startFaceDetection() async {
    _faceDetectionTimer = Timer.periodic(const Duration(milliseconds: 500), (timer) async {
      if (_cameraController != null && _cameraController!.value.isInitialized) {
        try {
          final image = await _cameraController!.takePicture();
          final inputImage = InputImage.fromFile(File(image.path));
          final faces = await _faceDetector!.processImage(inputImage);

          final hasFace = faces.isNotEmpty;
          if (hasFace) {
            final face = faces.first;
            _detectLiveness(face);
          }

          final confidence = hasFace ? faces.first.headEulerAngleY : null;

          if (hasFace != _faceDetected) {
            _faceDetected = hasFace;
            add(AttendanceFaceDetected(_faceDetected, confidence));
          }

          // Clean up temporary image
          await File(image.path).delete();
        } catch (e) {
          // Ignore errors during face detection
        }
      }
    });
  }

  void _detectLiveness(Face face) {
    const double movementThreshold = 15.0; // degrees

    final currentY = face.headEulerAngleY ?? 0.0;
    final currentZ = face.headEulerAngleZ ?? 0.0;

    if (_lastHeadEulerAngleY != null && _lastHeadEulerAngleZ != null) {
      final deltaY = (currentY - _lastHeadEulerAngleY!).abs();
      final deltaZ = (currentZ - _lastHeadEulerAngleZ!).abs();

      // Check for significant head movement
      if (deltaY > movementThreshold || deltaZ > movementThreshold) {
        _livenessMovements++;
        if (_livenessMovements >= _requiredMovements && !_livenessDetected) {
          _livenessDetected = true;
        }
      }
    }

    _lastHeadEulerAngleY = currentY;
    _lastHeadEulerAngleZ = currentZ;
  }

  Future<void> _startLocationMonitoring() async {
    try {
      final permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        await Geolocator.requestPermission();
      }

      _locationCheckTimer = Timer.periodic(const Duration(seconds: 5), (timer) async {
        try {
          final position = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.high,
          );

          final distance = Geolocator.distanceBetween(
            position.latitude,
            position.longitude,
            AppConstants.officeLatitude,
            AppConstants.officeLongitude,
          );

          final withinGeofence = distance <= AppConstants.geofenceRadius;

          if (withinGeofence != _isWithinGeofence || distance != _distance) {
            _isWithinGeofence = withinGeofence;
            _distance = distance;
            add(AttendanceLocationValidated(_isWithinGeofence, _distance));
          }
        } catch (e) {
          // Location error
        }
      });
    } catch (e) {
      throw Exception('Location permission denied');
    }
  }

  void _onCameraInitialized(
    AttendanceCameraInitialized event,
    Emitter<AttendanceState> emit,
  ) {
    if (event.isInitialized) {
      emit(AttendanceCameraReady(true));
    } else {
      emit(AttendanceError('Camera initialization failed', AttendanceErrorType.cameraPermission));
    }
  }

  void _onFaceDetected(
    AttendanceFaceDetected event,
    Emitter<AttendanceState> emit,
  ) {
    emit(AttendanceFaceScanning(event.faceDetected, event.confidence));
  }

  void _onLocationValidated(
    AttendanceLocationValidated event,
    Emitter<AttendanceState> emit,
  ) {
    emit(AttendanceLocationChecking(event.isWithinGeofence, event.distance));
  }

  void _onPhotoCaptured(
    AttendancePhotoCaptured event,
    Emitter<AttendanceState> emit,
  ) {
    _photoPath = event.photoPath;
    // Update state if we're in ready state
    if (state is AttendanceReady) {
      final currentState = state as AttendanceReady;
      emit(AttendanceReady(
        faceDetected: currentState.faceDetected,
        isWithinGeofence: currentState.isWithinGeofence,
        distance: currentState.distance,
        photoPath: _photoPath,
      ));
    }
  }

  Future<void> _onAttendanceSubmitted(
    AttendanceSubmitted event,
    Emitter<AttendanceState> emit,
  ) async {
    if (!_faceDetected) {
      emit(AttendanceError('Face not detected', AttendanceErrorType.faceNotDetected));
      return;
    }

    if (!_livenessDetected) {
      emit(AttendanceError('Liveness verification failed. Please move your head.', AttendanceErrorType.validationError));
      return;
    }

    if (!_isWithinGeofence) {
      emit(AttendanceError('Outside geofence area', AttendanceErrorType.outsideGeofence));
      return;
    }

    emit(AttendanceSubmitting());

    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      String? photoBase64;
      if (_photoPath != null) {
        final photoFile = File(_photoPath!);
        final bytes = await photoFile.readAsBytes();
        photoBase64 = base64Encode(bytes);
      }

      final response = await _apiService.submitAttendance(
        type: event.type,
        latitude: position.latitude,
        longitude: position.longitude,
        photoBase64: photoBase64,
        notes: event.notes,
      );

      final attendance = Attendance(
        id: response['attendance']['id'],
        userId: _currentUser.id,
        type: event.type,
        status: AttendanceStatus.present,
        timestamp: DateTime.now(),
        latitude: position.latitude,
        longitude: position.longitude,
        photoUrl: response['attendance']['photo_url'],
        notes: event.notes,
      );

      emit(AttendanceSuccess(attendance, 'Attendance recorded successfully'));
    } catch (e) {
      emit(AttendanceError(e.toString(), AttendanceErrorType.networkError));
    }
  }

  Future<void> _onAttendanceHistoryRequested(
    AttendanceHistoryRequested event,
    Emitter<AttendanceState> emit,
  ) async {
    emit(AttendanceLoading());

    try {
      final history = await _apiService.getAttendanceHistory(
        _currentUser.id,
        startDate: event.startDate,
        endDate: event.endDate,
      );

      emit(AttendanceHistoryLoaded(history));
    } catch (e) {
      emit(AttendanceError(e.toString(), AttendanceErrorType.networkError));
    }
  }

  void _onAttendanceReset(
    AttendanceReset event,
    Emitter<AttendanceState> emit,
  ) {
    _faceDetected = false;
    _isWithinGeofence = false;
    _distance = 0.0;
    _photoPath = null;
    _lastHeadEulerAngleY = null;
    _lastHeadEulerAngleZ = null;
    _livenessDetected = false;
    _livenessMovements = 0;
    emit(AttendanceInitial());
  }

  CameraController? get cameraController => _cameraController;
  bool get livenessDetected => _livenessDetected;

  @override
  Future<void> close() {
    _faceDetectionTimer?.cancel();
    _locationCheckTimer?.cancel();
    _cameraController?.dispose();
    _faceDetector?.close();
    return super.close();
  }
}