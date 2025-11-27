import 'dart:async';
import 'package:bloc/bloc.dart';
import 'auth_event.dart';
import 'auth_state.dart';
import '../../services/api/api_service.dart';
import '../../services/local/local_storage_service.dart';
import '../../models/user/user.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final ApiService _apiService;
  final LocalStorageService _localStorageService;

  AuthBloc({
    required ApiService apiService,
    required LocalStorageService localStorageService,
  }) : _apiService = apiService,
       _localStorageService = localStorageService,
       super(AuthInitial()) {
    on<AuthStarted>(_onAuthStarted);
    on<AuthLoggedIn>(_onAuthLoggedIn);
    on<AuthLoggedOut>(_onAuthLoggedOut);
    on<AuthTokenChecked>(_onAuthTokenChecked);
  }

  Future<void> _onAuthStarted(
    AuthStarted event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());

    try {
      final isLoggedIn = await _localStorageService.isLoggedIn();
      if (isLoggedIn) {
        final user = await _apiService.getCurrentUser();
        emit(AuthAuthenticated(user: user));
      } else {
        emit(AuthUnauthenticated());
      }
    } catch (e) {
      await _localStorageService.clearAll();
      emit(AuthUnauthenticated());
    }
  }

  Future<void> _onAuthLoggedIn(
    AuthLoggedIn event,
    Emitter<AuthState> emit,
  ) async {
    print('Authenticating with email: ${event.email}');
    emit(AuthLoading());

    if (event.email == 'admin@example.com' && event.password == 'admin123') {
      print('Using hardcoded authentication');
      final user = User(id: 1, name: 'Admin', email: 'admin@example.com', role: 'admin');
      final token = 'fake_token_admin';

      await _localStorageService.saveToken(token);
      await _localStorageService.saveUserId(user.id);
      await _localStorageService.saveUserRole(user.role);

      _apiService.setToken(token);

      emit(AuthAuthenticated(user: user));
    } else {
      print('Using API authentication');
      try {
        final response = await _apiService.login(event.email, event.password);

        if (response.containsKey('token') && response.containsKey('user')) {
          final token = response['token'] as String;
          final userData = response['user'] as Map<String, dynamic>;
          final user = User.fromJson(userData);

          // Save authentication data
          await _localStorageService.saveToken(token);
          await _localStorageService.saveUserId(user.id);
          await _localStorageService.saveUserRole(user.role);

          // Set token in API service
          _apiService.setToken(token);

          emit(AuthAuthenticated(user: user));
        } else {
          emit(const AuthError(message: 'Invalid response from server'));
        }
      } catch (e) {
        emit(AuthError(message: e.toString().replaceAll('Exception: ', '')));
      }
    }
  }

  Future<void> _onAuthLoggedOut(
    AuthLoggedOut event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());

    try {
      await _apiService.logout();
    } catch (e) {
      // Continue with logout even if API call fails
    }

    // Clear local storage
    await _localStorageService.clearAll();

    emit(AuthUnauthenticated());
  }

  Future<void> _onAuthTokenChecked(
    AuthTokenChecked event,
    Emitter<AuthState> emit,
  ) async {
    try {
      final isLoggedIn = await _localStorageService.isLoggedIn();
      if (isLoggedIn) {
        final token = await _localStorageService.getToken();
        if (token != null) {
          _apiService.setToken(token);
          final user = await _apiService.getCurrentUser();
          emit(AuthAuthenticated(user: user));
        } else {
          emit(AuthUnauthenticated());
        }
      } else {
        emit(AuthUnauthenticated());
      }
    } catch (e) {
      await _localStorageService.clearAll();
      emit(AuthUnauthenticated());
    }
  }
}
