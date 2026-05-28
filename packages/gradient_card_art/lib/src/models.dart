import 'package:flutter/material.dart';

class GradientCardData {
  final String brand;
  final String number;
  final String expiry;
  final List<Color> gradient;
  const GradientCardData({required this.brand, required this.number, required this.expiry, required this.gradient});
}

class GradientPalettes {
  static const pinkToPurple = [Color(0xFFE91E63), Color(0xFF9C27B0)];
  static const deepPurple = [Color(0xFF4A148C), Color(0xFF6A1B9A)];
  static const tealToCyan = [Color(0xFF00796B), Color(0xFF00ACC1)];
}
