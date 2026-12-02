import 'package:flutter/material.dart';

class QuickPick {
  final String label;
  final IconData icon;
  final Color background;
  final Color iconColor;

  const QuickPick({
    required this.label,
    required this.icon,
    required this.background,
    required this.iconColor,
  });
}