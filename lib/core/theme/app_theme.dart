import 'package:flutter/material.dart';

/// App Theme Configuration
/// Professional warm color scheme for VoltVigil AI
class AppTheme {
  AppTheme._(); // Private constructor
  
  // Brand Colors - Warm Professional Palette
  static const Color warmAmber = Color(0xFFFF9800); // Warm amber/orange
  static const Color deepOrange = Color(0xFFFF6F00); // Deep orange accent
  static const Color softTeal = Color(0xFF00BCD4); // Soft teal for highlights
  static const Color warmGold = Color(0xFFFFC107); // Warm gold
  
  // Background Colors - Lighter, Warmer
  static const Color darkBackground = Color(0xFF1A1A2E); // Dark navy blue (warmer)
  static const Color darkSurface = Color(0xFF16213E); // Slightly lighter surface
  static const Color darkCard = Color(0xFF0F3460); // Card background with warmth
  
  // Text Colors
  static const Color textPrimary = Color(0xFFF5F5F5); // Off-white
  static const Color textSecondary = Color(0xFFB0BEC5); // Light gray
  
  // Gradients - Warm Glow
  static const LinearGradient warmGradient = LinearGradient(
    colors: [warmAmber, deepOrange],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient accentGradient = LinearGradient(
    colors: [softTeal, warmGold],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  // Glow Effects
  static BoxShadow warmGlow = BoxShadow(
    color: warmAmber.withOpacity(0.4),
    blurRadius: 20,
    spreadRadius: 2,
  );
  
  static BoxShadow accentGlow = BoxShadow(
    color: softTeal.withOpacity(0.3),
    blurRadius: 15,
    spreadRadius: 1,
  );
  
  /// Dark Theme with Warm Professional Colors
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      
      // Color Scheme
      colorScheme: ColorScheme.dark(
        primary: warmAmber,
        secondary: softTeal,
        surface: darkSurface,
        onSurface: textPrimary,
        primaryContainer: deepOrange,
        secondaryContainer: warmGold,
        error: Colors.red.shade400,
      ),
      
      // Scaffold
      scaffoldBackgroundColor: darkBackground,
      
      // Card
      cardTheme: CardThemeData(
        color: darkCard,
        elevation: 4,
        shadowColor: warmAmber.withOpacity(0.1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      
      // AppBar
      appBarTheme: AppBarTheme(
        backgroundColor: darkSurface,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: const TextStyle(
          color: textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
        iconTheme: IconThemeData(color: warmAmber),
      ),
      
      // Elevated Button
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: warmAmber,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 4,
          shadowColor: warmAmber.withOpacity(0.4),
        ),
      ),
      
      // Text Button
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: warmAmber,
        ),
      ),
      
      // Floating Action Button
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: warmAmber,
        foregroundColor: Colors.white,
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      
      // Input Decoration
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: darkCard,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: warmAmber.withOpacity(0.5)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: warmAmber.withOpacity(0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: warmAmber, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.red.shade400),
        ),
        labelStyle: TextStyle(color: textSecondary),
        hintStyle: TextStyle(color: textSecondary.withOpacity(0.6)),
      ),
      
      // Divider
      dividerTheme: DividerThemeData(
        color: textSecondary.withOpacity(0.2),
        thickness: 1,
        space: 16,
      ),
      
      // Icon Theme
      iconTheme: IconThemeData(color: warmAmber),
      
      // Text Theme
      textTheme: const TextTheme(
        displayLarge: TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
        displayMedium: TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
        displaySmall: TextStyle(color: textPrimary, fontWeight: FontWeight.bold),
        headlineLarge: TextStyle(color: textPrimary, fontWeight: FontWeight.w600),
        headlineMedium: TextStyle(color: textPrimary, fontWeight: FontWeight.w600),
        headlineSmall: TextStyle(color: textPrimary, fontWeight: FontWeight.w600),
        titleLarge: TextStyle(color: textPrimary, fontWeight: FontWeight.w500),
        titleMedium: TextStyle(color: textPrimary, fontWeight: FontWeight.w500),
        titleSmall: TextStyle(color: textPrimary, fontWeight: FontWeight.w500),
        bodyLarge: TextStyle(color: textPrimary),
        bodyMedium: TextStyle(color: textPrimary),
        bodySmall: TextStyle(color: textSecondary),
        labelLarge: TextStyle(color: textPrimary),
        labelMedium: TextStyle(color: textSecondary),
        labelSmall: TextStyle(color: textSecondary),
      ),
    );
  }
}
