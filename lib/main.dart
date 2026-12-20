import 'package:bhansa/screens/splash/splash_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'core/app_theme.dart';
import 'firebase_options.dart';
import 'screens/auth/auth_gate.dart';
import 'screens/splash/splash_screen.dart';

Future<void> main() async {
  // Required before using any Firebase service
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const BhansaApp());
}

class BhansaApp extends StatelessWidget {
  const BhansaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bhansa',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      // AuthGate decides: Login if signed out, MainShell (Home) if signed in
      home: const SplashScreen(),
    );
  }
}