import 'package:flutter/material.dart';
import 'auth_service.dart';
import 'login_screen.dart';
import 'profile_screen.dart';

class ProfileGate extends StatefulWidget {
  const ProfileGate({super.key});

  @override
  State<ProfileGate> createState() => _ProfileGateState();
}

class _ProfileGateState extends State<ProfileGate> {
  bool loading = true;
  bool loggedIn = false;

  @override
  void initState() {
    super.initState();
    _checkLogin();
  }

  Future<void> _checkLogin() async {
    final user = await AuthService.currentUser();
    if (!mounted) return;

    setState(() {
      loggedIn = user != null;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    /// ===== ĐÃ ĐĂNG NHẬP =====
    if (loggedIn) {
      return ProfileScreen(
        onLogout: () {
          setState(() {
            loggedIn = false;
          });
        },
      );
    }

    /// ===== CHƯA ĐĂNG NHẬP =====
    return LoginScreen(
      onLoginSuccess: () {
        setState(() {
          loggedIn = true;
        });
      },
    );
  }
}
