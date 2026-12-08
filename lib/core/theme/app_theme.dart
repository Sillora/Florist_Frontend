import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'palettes.dart';

class AppTheme {
  static ThemeData build(Violet p, Brightness b) => ThemeData(
        useMaterial3: true,
        brightness: b,
        scaffoldBackgroundColor: p.paper,
        colorScheme: ColorScheme.fromSeed(seedColor: p.v600, brightness: b, surface: p.card),
        textTheme: GoogleFonts.plusJakartaSansTextTheme().apply(bodyColor: p.ink, displayColor: p.ink),
        extensions: [p],
        splashFactory: NoSplash.splashFactory,
        highlightColor: Colors.transparent,
      );

  /// Playfair Display (serif display) — --disp HTML.
  static TextStyle disp({double size = 18, FontWeight w = FontWeight.w700,
      FontStyle style = FontStyle.normal, Color? color, double ls = 0, double? height}) =>
      GoogleFonts.playfairDisplay(fontSize: size, fontWeight: w, fontStyle: style,
          color: color, letterSpacing: ls, height: height);

  /// Montserrat (body Owner) — font BloomManage HTML.
  static TextStyle bloom({double size = 12, FontWeight w = FontWeight.w500, Color? color, double ls = 0}) =>
      GoogleFonts.montserrat(fontSize: size, fontWeight: w, color: color, letterSpacing: ls);
}