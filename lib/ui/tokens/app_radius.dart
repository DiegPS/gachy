import 'package:flutter/material.dart';

class AppRadius {
  AppRadius._();

  static const double r4 = 4.0;
  static const double r6 = 6.0;
  static const double r8 = 8.0;
  static const double r12 = 12.0;
  static const double r16 = 16.0;
  static const double r24 = 24.0;
  static const double rFull = 999.0;

  static const Radius radius4 = Radius.circular(r4);
  static const Radius radius6 = Radius.circular(r6);
  static const Radius radius8 = Radius.circular(r8);
  static const Radius radius12 = Radius.circular(r12);
  static const Radius radius16 = Radius.circular(r16);
  static const Radius radiusFull = Radius.circular(rFull);

  static const BorderRadius border4 = BorderRadius.all(radius4);
  static const BorderRadius border6 = BorderRadius.all(radius6);
  static const BorderRadius border8 = BorderRadius.all(radius8);
  static const BorderRadius border12 = BorderRadius.all(radius12);
  static const BorderRadius border16 = BorderRadius.all(radius16);
  static const BorderRadius borderFull = BorderRadius.all(radiusFull);
}
