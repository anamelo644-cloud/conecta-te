// lib/providers/theme_provider.dart

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  static const String _themeKey = 'theme_mode';
  ThemeMode _themeMode = ThemeMode.light;
  bool _isInitialized = false;

  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  bool get isInitialized => _isInitialized;

  ThemeProvider() {
    _loadTheme();
  }

  /// Carregar tema salvo
  Future<void> _loadTheme() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedTheme = prefs.getString(_themeKey);

      if (savedTheme == 'dark') {
        _themeMode = ThemeMode.dark;
      } else if (savedTheme == 'light') {
        _themeMode = ThemeMode.light;
      } else {
        _themeMode = ThemeMode.light;
      }

      _isInitialized = true;
      notifyListeners();
    } catch (e) {
      debugPrint('Erro ao carregar tema: $e');
      _isInitialized = true;
      notifyListeners();
    }
  }

  /// Alternar entre claro e escuro
  Future<void> toggleTheme() async {
    _themeMode =
        _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;

    await _saveTheme();
    notifyListeners();
  }

  /// Definir tema específico
  Future<void> setTheme(ThemeMode mode) async {
    if (_themeMode == mode) return;

    _themeMode = mode;
    await _saveTheme();
    notifyListeners();
  }

  /// Salvar tema nas preferências
  Future<void> _saveTheme() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      String themeValue;
      switch (_themeMode) {
        case ThemeMode.dark:
          themeValue = 'dark';
          break;
        case ThemeMode.light:
          themeValue = 'light';
          break;
        case ThemeMode.system:
          themeValue = 'system';
          break;
      }

      await prefs.setString(_themeKey, themeValue);
    } catch (e) {
      debugPrint('Erro ao salvar tema: $e');
    }
  }
}

/// Temas da aplicação
class AppThemes {
  // Cores principais
  static const Color primaryGreen = Color(0xFF6CB245);
  static const Color lightGreen = Color(0xFFA8D587);
  static const Color darkGreen = Color(0xFF4A9428);

  // Tema Claro
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    primaryColor: primaryGreen,
    scaffoldBackgroundColor: const Color(0xFFF5F8F5),
    colorScheme: const ColorScheme.light(
      primary: primaryGreen,
      secondary: lightGreen,
      tertiary: darkGreen,
      surface: Colors.white,
      error: Color(0xFFF44336),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      iconTheme: IconThemeData(color: Colors.black87),
      titleTextStyle: TextStyle(
        color: Colors.black87,
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    ),
    cardTheme: const CardThemeData(
      color: Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryGreen,
        foregroundColor: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFD4E4D4)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFD4E4D4)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: primaryGreen, width: 2),
      ),
    ),
  );

  // Tema Escuro (verde escuro)
  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    primaryColor: const Color(0xFF4CAF50),
    scaffoldBackgroundColor: const Color(0xFF0F1F0F),
    cardColor: const Color(0xFF1A2E1A),
    colorScheme: const ColorScheme.dark(
      primary: Color(0xFF4CAF50),
      secondary: Color(0xFF43A047),
      tertiary: Color(0xFF2E7D32),
      surface: Color(0xFF1A2E1A),
      error: Color(0xFFE53935),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF0F1F0F),
      foregroundColor: Color(0xFFF1F1F1),
      elevation: 0,
      centerTitle: true,
      iconTheme: IconThemeData(color: Color(0xFFF1F1F1)),
      titleTextStyle: TextStyle(
        color: Color(0xFFF1F1F1),
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    ),
    cardTheme: CardThemeData(
      color: const Color(0xFF1A2E1A),
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        side: const BorderSide(color: Color(0xFF2F2F2F)),
      ),
    ),
    dividerColor: const Color(0xFF383838),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF4CAF50),
        foregroundColor: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFF203520),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF2A3F2A)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF2A3F2A)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF4CAF50), width: 2),
      ),
      labelStyle: const TextStyle(color: Color(0xFFB0B0B0)),
      hintStyle: const TextStyle(color: Color(0xFF808080)),
    ),
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: Color(0xFFF1F1F1)),
      bodyMedium: TextStyle(color: Color(0xFFF1F1F1)),
      bodySmall: TextStyle(color: Color(0xFFB0B0B0)),
      titleLarge: TextStyle(color: Color(0xFFF1F1F1)),
      titleMedium: TextStyle(color: Color(0xFFF1F1F1)),
      titleSmall: TextStyle(color: Color(0xFFB0B0B0)),
    ),
    iconTheme: const IconThemeData(color: Color(0xFFF1F1F1)),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: Color(0xFF0F1F0F),
      selectedItemColor: Color(0xFF4CAF50),
      unselectedItemColor: Color(0xFF808080),
    ),
  );
}
