import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/theme.dart';
import 'services/api/api_service.dart';
import 'services/local/local_storage_service.dart';
import 'blocs/auth/auth_bloc.dart';
import 'blocs/auth/auth_event.dart';
import 'widgets/app_router.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<ApiService>(
          create: (context) => ApiService(),
        ),
        RepositoryProvider<LocalStorageService>(
          create: (context) => LocalStorageService(),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>(
            create: (context) => AuthBloc(
              apiService: context.read<ApiService>(),
              localStorageService: context.read<LocalStorageService>(),
            )..add(AuthStarted()),
          ),
        ],
        child: MaterialApp(
          title: 'Attendance Management System',
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          home: const AppRouter(),
          debugShowCheckedModeBanner: false,
        ),
      ),
    );
  }
}
