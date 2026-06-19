import 'dart:ui';

import 'package:flutter/material.dart';

class AppColor{
  static Color  backgroundYellow=Color(0xFFD4891A);
  static Color backgroundBlue= Color(0xFF00897B);
  //Color(0xFF14604F);
  static const Color textBlack = Colors.black;
  static Color scaffoldBackgroundgColor=Color(0xffcbcbcb);

  // Specific Teal Gradient based on backgroundBlue
  static const List<Color> primaryGradientColors = [
    Color(0xFF004D40), // Dark Teal (Teal.shade900)
    Color(0xFF00897B), // backgroundBlue / Light Teal (Teal.shade600)
  ];

  static const LinearGradient mainGradient = LinearGradient(
    colors: primaryGradientColors,
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Specific Yellow/Amber Gradient based on backgroundYellow
  static const List<Color> yellowGradientColors = [
    Color(0xFFB26A06), // Darker Amber/Orange
    Color(0xFFD4891A), // backgroundYellow (Light Amber/Orange)
  ];

  static const LinearGradient yellowGradient = LinearGradient(
    colors: yellowGradientColors,
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}