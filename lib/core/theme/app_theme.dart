import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_tokens.dart';

class BcThemeController extends ChangeNotifier {
  static final BcThemeController instance = BcThemeController._();
  BcThemeController._();

  ThemeMode _themeMode = ThemeMode.system;
  Color _accentColor = BcTokens.primaryViolet;
  bool _reducedMotion = false;
  int _wallpaperIndex = 0;

  ThemeMode get themeMode => _themeMode;
  Color get accentColor => _accentColor;
  bool get reducedMotion => _reducedMotion;
  int get wallpaperIndex => _wallpaperIndex;

  static const List<Color> accentOptions = [
    BcTokens.primaryViolet,
    BcTokens.electricIndigo,
    BcTokens.oceanBlue,
    Color(0xFF10B981),
    Color(0xFFEC4899),
    BcTokens.saffronAccent,
  ];

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final modeIdx = prefs.getInt('bc_theme_mode') ?? 0;
      _themeMode = ThemeMode.values[modeIdx.clamp(0, ThemeMode.values.length - 1)];
      final accentVal = prefs.getInt('bc_accent_color');
      if (accentVal != null) _accentColor = Color(accentVal);
      _reducedMotion = prefs.getBool('bc_reduced_motion') ?? false;
      _wallpaperIndex = prefs.getInt('bc_wallpaper_idx') ?? 0;
      notifyListeners();
    } catch (_) {}
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('bc_theme_mode', mode.index);
    } catch (_) {}
  }

  Future<void> setAccentColor(Color color) async {
    _accentColor = color;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('bc_accent_color', color.toARGB32());
    } catch (_) {}
  }

  Future<void> setReducedMotion(bool value) async {
    _reducedMotion = value;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('bc_reduced_motion', value);
    } catch (_) {}
  }

  Future<void> setWallpaperIndex(int index) async {
    _wallpaperIndex = index;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('bc_wallpaper_idx', index);
    } catch (_) {}
  }
}

class BcAppTheme {
  BcAppTheme._();

  static TextTheme _buildTextTheme(Color primary, Color secondary) {
    return TextTheme(
      displaySmall: TextStyle(fontFamily: 'Poppins', fontSize: 30, fontWeight: FontWeight.w700, letterSpacing: -0.8, color: primary),
      headlineMedium: TextStyle(fontFamily: 'Poppins', fontSize: 24, fontWeight: FontWeight.w700, letterSpacing: -0.5, color: primary),
      headlineSmall: TextStyle(fontFamily: 'Poppins', fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: -0.3, color: primary),
      titleLarge: TextStyle(fontFamily: 'Poppins', fontSize: 18, fontWeight: FontWeight.w700, color: primary),
      titleMedium: TextStyle(fontFamily: 'Poppins', fontSize: 16, fontWeight: FontWeight.w600, color: primary),
      titleSmall: TextStyle(fontFamily: 'Poppins', fontSize: 14, fontWeight: FontWeight.w600, color: primary),
      bodyLarge: TextStyle(fontFamily: 'Poppins', fontSize: 15, fontWeight: FontWeight.w400, height: 1.5, color: primary),
      bodyMedium: TextStyle(fontFamily: 'Poppins', fontSize: 13.5, fontWeight: FontWeight.w400, height: 1.45, color: secondary),
      bodySmall: TextStyle(fontFamily: 'Poppins', fontSize: 12, fontWeight: FontWeight.w400, color: secondary),
      labelLarge: TextStyle(fontFamily: 'Poppins', fontSize: 14, fontWeight: FontWeight.w700, color: primary),
      labelSmall: TextStyle(fontFamily: 'Poppins', fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.6, color: secondary),
    );
  }

  static ThemeData dark(Color accent) {
    final ext = BcColorScheme.dark(accent);
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: 'Poppins',
      scaffoldBackgroundColor: ext.bg,
      colorScheme: ColorScheme.dark(
        primary: accent,
        secondary: BcTokens.electricIndigo,
        surface: ext.surface,
        error: BcTokens.error,
      ),
      textTheme: _buildTextTheme(ext.textPrimary, ext.textSecondary),
      appBarTheme: AppBarTheme(
        backgroundColor: ext.bg,
        foregroundColor: ext.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      cardTheme: CardThemeData(
        color: ext.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(BcTokens.r16),
          side: BorderSide(color: ext.border),
        ),
      ),
      dividerTheme: DividerThemeData(color: ext.border, thickness: 1),
      extensions: [ext],
    );
  }

  static ThemeData light(Color accent) {
    final ext = BcColorScheme.light(accent);
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      fontFamily: 'Poppins',
      scaffoldBackgroundColor: ext.bg,
      colorScheme: ColorScheme.light(
        primary: accent,
        secondary: BcTokens.electricIndigo,
        surface: ext.surface,
        error: BcTokens.error,
      ),
      textTheme: _buildTextTheme(ext.textPrimary, ext.textSecondary),
      appBarTheme: AppBarTheme(
        backgroundColor: ext.bg,
        foregroundColor: ext.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      cardTheme: CardThemeData(
        color: ext.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(BcTokens.r16),
          side: BorderSide(color: ext.border),
        ),
      ),
      dividerTheme: DividerThemeData(color: ext.border, thickness: 1),
      extensions: [ext],
    );
  }
}
