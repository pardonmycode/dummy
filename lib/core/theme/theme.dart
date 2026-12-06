import 'package:material_ui/material_ui.dart';

/// Design tokens for the Widgetly app.
class AppTheme {
  AppTheme._();

  // Primary color
  static const Color primary = Color(0xFF4361EE);
  static const Color secondary = Color(0xFF7209B7);
  static const Color accent = Color(0xFFF72585);

  // Success/Warning/Error/Info (used across light and dark)
  static const Color success = Color(0xFF2ECC71);
  static const Color info = Color(0xFF3498DB);
  static const Color warning = Color(0xFFF39C12);
  static const Color error = Color(0xFFE74C3C);

  // Typography
  static const TextStyle titleLarge = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    letterSpacing: -0.5,
  );

  static const TextStyle titleMedium = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.3,
  );

  static const TextStyle titleSmall = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.normal,
    height: 1.5,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    height: 1.5,
  );

  static const TextStyle bodySmall = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.normal,
    height: 1.4,
  );

  static const TextStyle caption = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.normal,
    height: 1.3,
  );

  static const TextStyle label = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.5,
    height: 1.2,
  );

  static const TextStyle labelMedium = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    height: 1.3,
  );

  static const TextStyle labelSmall = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    height: 1.2,
  );

  // Spacing
  static const double spacingXs = 4;
  static const double spacingSm = 8;
  static const double spacingMd = 16;
  static const double spacingLg = 24;
  static const double spacingXl = 32;
  static const double spacingXxl = 48;

  // Border radius
  static const double radiusSm = 4;
  static const double radiusMd = 8;
  static const double radiusLg = 12;
  static const double radiusXl = 16;
  static const double radiusFull = 9999;

  // Shadows
  static const List<BoxShadow> shadowSm = [
    BoxShadow(color: Color(0x0A000000), offset: Offset(0, 1), blurRadius: 2),
  ];

  static const List<BoxShadow> shadowMd = [
    BoxShadow(color: Color(0x10000000), offset: Offset(0, 2), blurRadius: 8),
  ];

  static const List<BoxShadow> shadowLg = [
    BoxShadow(color: Color(0x14000000), offset: Offset(0, 4), blurRadius: 16),
  ];

  /// Light ColorScheme
  static const ColorScheme lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF4361EE),
    onPrimary: Colors.white,
    primaryContainer: Color(0xFFE8EDFF),
    onPrimaryContainer: Color(0xFF1A34A8),
    secondary: Color(0xFF7209B7),
    onSecondary: Colors.white,
    secondaryContainer: Color(0xFFF3E0FF),
    onSecondaryContainer: Color(0xFF4C0080),
    surface: Color(0xFFFFFFFF),
    onSurface: Color(0xFF1A1A1A),
    surfaceContainerHighest: Color(0xFFF8F9FA),
    onSurfaceVariant: Color(0xFF6C757D),
    error: Color(0xFFE74C3C),
    onError: Colors.white,
    outline: Color(0xFFE9ECEF),
    outlineVariant: Color(0xFFE9ECEF),
  );

  /// Dark ColorScheme
  static const ColorScheme darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFF7B93F4),
    onPrimary: Colors.black,
    primaryContainer: Color(0xFF2A3A8A),
    onPrimaryContainer: Color(0xFFB8C4FF),
    secondary: Color(0xFF9D4EDD),
    onSecondary: Colors.white,
    secondaryContainer: Color(0xFF4C0080),
    onSecondaryContainer: Color(0xFFD8A8FF),
    surface: Color(0xFF1E1E1E),
    onSurface: Color(0xFFF0F0F0),
    surfaceContainerHighest: Color(0xFF121212),
    onSurfaceVariant: Color(0xFFA0A0A0),
    error: Color(0xFFFF3B30),
    onError: Colors.white,
    outline: Color(0xFF3A3A3A),
    outlineVariant: Color(0xFF3A3A3A),
  );

  /// Build light theme using ColorScheme
  static ThemeData light() => _build(lightScheme, AppColors.light);

  /// Build dark theme using ColorScheme
  static ThemeData dark() => _build(darkScheme, AppColors.dark);

  static ThemeData _build(ColorScheme scheme, AppColors colors) {
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radiusMd),
    );
    const buttonPadding = EdgeInsets.symmetric(
      horizontal: spacingMd,
      vertical: spacingSm,
    );
    return ThemeData(
      colorScheme: scheme,
      brightness: scheme.brightness,
      scaffoldBackgroundColor: scheme.surfaceContainerHighest,
      extensions: [colors],
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusLg),
          side: BorderSide(color: scheme.outline, width: 1),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        elevation: 0,
        titleTextStyle: titleMedium.copyWith(color: scheme.onSurface),
        iconTheme: IconThemeData(color: scheme.onSurface),
        centerTitle: true,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          padding: buttonPadding,
          shape: buttonShape,
          textStyle: label,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.primary,
          side: BorderSide(color: scheme.primary),
          padding: buttonPadding,
          shape: buttonShape,
          textStyle: label,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.outline,
        labelStyle: bodySmall,
        padding: const EdgeInsets.symmetric(horizontal: spacingSm, vertical: 2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusFull),
        ),
      ),
      iconTheme: IconThemeData(color: scheme.onSurface, size: 20),
      dividerTheme: DividerThemeData(color: scheme.outline, thickness: 1),
      useMaterial3: true,
    );
  }
}

/// Status colors that ColorScheme has no slot for. Errors use
/// `colorScheme.error`; muted icons and text use `colorScheme.onSurfaceVariant`.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({required this.success, required this.warning});

  /// A goal is reached, a task or dose is done.
  final Color success;

  /// Needs attention, but is not an error (for example stale data).
  final Color warning;

  static const light = AppColors(
    success: Color(0xFF1E8449),
    warning: Color(0xFFB9770E),
  );

  static const dark = AppColors(
    success: Color(0xFF2ECC71),
    warning: Color(0xFFF39C12),
  );

  @override
  AppColors copyWith({Color? success, Color? warning}) => AppColors(
        success: success ?? this.success,
        warning: warning ?? this.warning,
      );

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    return AppColors(
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
    );
  }
}

extension AppThemeContext on BuildContext {
  ColorScheme get colors => Theme.of(this).colorScheme;

  /// Falls back to the default for the current brightness, so widgets also
  /// work under a plain `MaterialApp` (for example in tests).
  AppColors get appColors {
    final theme = Theme.of(this);
    return theme.extension<AppColors>() ??
        (theme.brightness == Brightness.dark ? AppColors.dark : AppColors.light);
  }
}
