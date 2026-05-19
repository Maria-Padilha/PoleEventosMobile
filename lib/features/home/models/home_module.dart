import 'package:flutter/material.dart';

class HomeModule {
  const HomeModule({
    required this.title,
    required this.description,
    required this.details,
    required this.icon,
    required this.gradient,
    required this.route,
  });

  final String title;
  final String description;
  final String details;
  final IconData icon;
  final LinearGradient gradient;
  final String route;
}