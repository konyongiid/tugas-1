import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/auth/auth_bloc.dart';
import '../blocs/auth/auth_state.dart';
import '../blocs/leave/leave_bloc.dart';
import '../screens/auth/login_screen.dart';
import '../screens/employee/employee_dashboard.dart';
import '../screens/admin/admin_dashboard.dart';

class AppRouter extends StatelessWidget {
  const AppRouter({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is AuthLoading) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (state is AuthAuthenticated) {
          // Role-based navigation
          if (state.user.role == 'admin') {
            return MultiBlocProvider(
              providers: [
                BlocProvider<LeaveBloc>(
                  create: (context) => LeaveBloc(
                    context.read(),
                    context.read(),
                    state.user,
                  ),
                ),
              ],
              child: const AdminDashboard(),
            );
          } else {
            return const EmployeeDashboard();
          }
        }

        // Default to login screen for unauthenticated or error states
        return const LoginScreen();
      },
    );
  }
}