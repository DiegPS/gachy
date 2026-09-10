import 'package:flutter/animation.dart';

class AppDurations {
  AppDurations._();

  static const Duration micro = Duration(milliseconds: 90);
  static const Duration fast = Duration(milliseconds: 160);
  static const Duration normal = Duration(milliseconds: 240);
  static const Duration slow = Duration(milliseconds: 380);

  static const Curve defaultCurve = Curves.easeOutCubic;
  static const Curve emphasizeCurve = Curves.fastOutSlowIn;
}
