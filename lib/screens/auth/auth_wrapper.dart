import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/app_user.dart';
import 'login_screen.dart';
import '../student/student_home_screen.dart';
import '../startup/startup_home_screen.dart';
import '../admin/admin_home_screen.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        if (authProvider.isLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final user = authProvider.currentUser;
        if (user == null) {
          return const LoginScreen();
        }

        switch (user.role) {
          case UserRole.student:
            return const StudentHomeScreen();
          case UserRole.startup:
            return const StartupHomeScreen();
          case UserRole.admin:
            return const AdminHomeScreen();
        }
      },
    );
  }
}
