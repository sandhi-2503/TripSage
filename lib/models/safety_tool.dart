import 'package:flutter/material.dart';

class SafetyTool {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconBackground;
  final Widget destinationPage;

  const SafetyTool({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconBackground,
    required this.destinationPage,
  });
}