import 'package:flutter/material.dart';
import 'pages/login_page.dart';

void main() {
  runApp(const AppsAbsensiMultiUser());
}

class AppsAbsensiMultiUser extends StatelessWidget {
  const AppsAbsensiMultiUser({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Academic Attendance',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1E3A8A),
          primary: const Color(0xFF1E3A8A),
          secondary: const Color(0xFF10B981),
          background: const Color(0xFFF8FAFC),
        ),
      ),
      home: const LoginPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}