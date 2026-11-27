import 'package:flutter/material.dart';

/// Unified Bharat Chat Design System Tokens (8-pt spacing system)
class BcTokens {
  BcTokens._();

  // Brand & Accent Colors
  static const Color primaryViolet = Color(0xFF8B5CF6);
  static const Color electricIndigo = Color(0xFF6366F1);
  static const Color deepViolet = Color(0xFF7C3AED);
  static const Color saffronAccent = Color(0xFFFF9933);
  static const Color oceanBlue = Color(0xFF3B82F6);

  // Dark Mode Palette (Deep Navy & Charcoal)
  static const Color darkBg = Color(0xFF070911);
  static const Color darkSurface = Color(0xFF0F1322);
  static const Color darkElevated = Color(0xFF171C31);
  static const Color darkBorder = Color(0xFF232945);
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFF94A3B8);

  // Light Mode Palette (Soft Neutral & Crisp White)
  static const Color lightBg = Color(0xFFF4F6FB);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightElevated = Color(0xFFEEF2FF);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF64748B);

  // Semantic Colors
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF38BDF8);

  // 8-pt Spacing System
  static const double s4 = 4.0;
  static const double s8 = 8.0;
  static const double s12 = 12.0;
  static const double s16 = 16.0;
  static const double s24 = 24.0;
  static const double s32 = 32.0;
  static const double s40 = 40.0;
  static const double s48 = 48.0;

  // Radii
  static const double r8 = 8.0;
  static const double r12 = 12.0;
  static const double r16 = 16.0;
  static const double r20 = 20.0;
  static const double r24 = 24.0;
  static const double rFull = 999.0;

  // Motion Durations & Curves
  static const Duration fast = Duration(milliseconds: 180);
  static const Duration medium = Duration(milliseconds: 300);
  static const Duration slow = Duration(milliseconds: 500);
  static const Duration splashDuration = Duration(milliseconds: 1100);
  static const Curve smoothCurve = Cubic(0.16, 1.0, 0.3, 1.0);

  // Responsive Breakpoints
  static const double tabletBreakpoint = 640.0;
  static const double desktopBreakpoint = 1024.0;

  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryViolet, electricIndigo],
  );

  static LinearGradient accentGradient(Color accent) => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [accent, Color.lerp(accent, electricIndigo, 0.45)!],
      );
}

/// Theme Extension for Semantic Bharat Chat Tokens
@immutable
class BcColorScheme extends ThemeExtension<BcColorScheme> {
  final Color bg;
  final Color surface;
  final Color elevated;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color accent;
  final Color bubbleOutgoing;
  final Color bubbleIncoming;
  final Color disabled;

  const BcColorScheme({
    required this.bg,
    required this.surface,
    required this.elevated,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.accent,
    required this.bubbleOutgoing,
    required this.bubbleIncoming,
    required this.disabled,
  });

  factory BcColorScheme.dark(Color accent) => BcColorScheme(
        bg: BcTokens.darkBg,
        surface: BcTokens.darkSurface,
        elevated: BcTokens.darkElevated,
        border: BcTokens.darkBorder,
        textPrimary: BcTokens.darkTextPrimary,
        textSecondary: BcTokens.darkTextSecondary,
        accent: accent,
        bubbleOutgoing: accent,
        bubbleIncoming: BcTokens.darkElevated,
        disabled: Colors.white24,
      );

  factory BcColorScheme.light(Color accent) => BcColorScheme(
        bg: BcTokens.lightBg,
        surface: BcTokens.lightSurface,
        elevated: BcTokens.lightElevated,
        border: BcTokens.lightBorder,
        textPrimary: BcTokens.lightTextPrimary,
        textSecondary: BcTokens.lightTextSecondary,
        accent: accent,
        bubbleOutgoing: accent,
        bubbleIncoming: const Color(0xFFFFFFFF),
        disabled: Colors.black26,
      );

  @override
  BcColorScheme copyWith({
    Color? bg,
    Color? surface,
    Color? elevated,
    Color? border,
    Color? textPrimary,
    Color? textSecondary,
    Color? accent,
    Color? bubbleOutgoing,
    Color? bubbleIncoming,
    Color? disabled,
  }) {
    return BcColorScheme(
      bg: bg ?? this.bg,
      surface: surface ?? this.surface,
      elevated: elevated ?? this.elevated,
      border: border ?? this.border,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      accent: accent ?? this.accent,
      bubbleOutgoing: bubbleOutgoing ?? this.bubbleOutgoing,
      bubbleIncoming: bubbleIncoming ?? this.bubbleIncoming,
      disabled: disabled ?? this.disabled,
    );
  }

  @override
  BcColorScheme lerp(ThemeExtension<BcColorScheme>? other, double t) {
    if (other is! BcColorScheme) return this;
    return BcColorScheme(
      bg: Color.lerp(bg, other.bg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      elevated: Color.lerp(elevated, other.elevated, t)!,
      border: Color.lerp(border, other.border, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      bubbleOutgoing: Color.lerp(bubbleOutgoing, other.bubbleOutgoing, t)!,
      bubbleIncoming: Color.lerp(bubbleIncoming, other.bubbleIncoming, t)!,
      disabled: Color.lerp(disabled, other.disabled, t)!,
    );
  }
}

extension BcContextExt on BuildContext {
  BcColorScheme get bc =>
      Theme.of(this).extension<BcColorScheme>() ?? BcColorScheme.dark(BcTokens.primaryViolet);
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  TextTheme get tt => Theme.of(this).textTheme;
}
