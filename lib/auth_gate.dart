// lib/auth_gate.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:lowongan_pekerjaan/home_page.dart';
import 'package:lowongan_pekerjaan/pages/login_page.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      // Stream ini memantau status autentikasi dari Firebase
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        // Jika user belum login (tidak ada data)
        if (!snapshot.hasData) {
          return const LoginPage(); // Arahkan ke Halaman Login
        }

        // Jika user sudah login (ada data)
        return const HomePage(); // Arahkan ke Aplikasi Utama
      },
    );
  }
}
