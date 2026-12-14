import 'package:flutter/material.dart';

class AppMotion {
  AppMotion._();

  static const Duration stateChange = Duration(milliseconds: 120);
  static const Duration surfaceEnter = Duration(milliseconds: 220);
  static const Duration surfaceExit = Duration(milliseconds: 150);
  static const Duration skeleton = Duration(milliseconds: 1200);

  static const Curve stateCurve = Curves.easeOut;
  static const Curve enterCurve = Cubic(0.2, 0, 0, 1);
  static const Curve exitCurve = Cubic(0.3, 0, 1, 1);
}
