import 'package:flutter/material.dart';
import 'core/app_theme.dart';
import 'screens/main_shell.dart';

void main() {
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
      home: const MainShell(),
    );
  }
}