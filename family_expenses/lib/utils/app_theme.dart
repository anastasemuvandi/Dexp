import 'package:flutter/material.dart';

const kPrimary = Color(0xFF3B5BDB);
const kPrimaryLight = Color(0xFFEDF2FF);
const kAccent = Color(0xFFF76707);
const kSuccess = Color(0xFF2F9E44);
const kWarning = Color(0xFFFAB005);
const kDanger = Color(0xFFFA5252);
const kBackground = Color(0xFFF8F9FA);
const kSurface = Color(0xFFFFFFFF);
const kTextPrimary = Color(0xFF212529);
const kTextSecondary = Color(0xFF868E96);
const kDivider = Color(0xFFE9ECEF);

const List<Color> kCategoryColors = [
  Color(0xFF4C6EF5), // Groceries
  Color(0xFF7950F2), // Utilities
  Color(0xFF1098AD), // Transport
  Color(0xFFE8590C), // Dining
  Color(0xFF2F9E44), // Health
  Color(0xFFE64980), // Kids
  Color(0xFF868E96), // Other
  Color(0xFFF59F00),
  Color(0xFF0CA678),
  Color(0xFFF03E3E),
];

Color categoryColor(int index) =>
    kCategoryColors[index % kCategoryColors.length];

ThemeData buildTheme() => ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: kPrimary,
      ).copyWith(primary: kPrimary, surface: kSurface),
      scaffoldBackgroundColor: kBackground,
      appBarTheme: const AppBarTheme(
        backgroundColor: kBackground,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: kTextPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
        iconTheme: IconThemeData(color: kTextPrimary),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: kSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
          side: BorderSide(color: Color(0xFFE9ECEF)),
        ),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Color(0xFFF8F9FA),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: Color(0xFFDEE2E6)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: Color(0xFFDEE2E6)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: kPrimary, width: 2),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        labelStyle: TextStyle(color: kTextSecondary),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: kPrimary,
          foregroundColor: Colors.white,
          elevation: 0,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: kPrimary,
        foregroundColor: Colors.white,
        elevation: 2,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: kSurface,
        indicatorColor: kPrimaryLight,
        elevation: 2,
        shadowColor: Colors.black12,
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: kPrimaryLight,
        selectedColor: kPrimary,
        labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        side: BorderSide.none,
      ),
    );
