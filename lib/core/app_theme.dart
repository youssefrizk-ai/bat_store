import 'package:flutter/material.dart';

/// Extra colours that [ColorScheme] does not provide, so widgets never need
/// a hardcoded [Color].
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.rating,
    required this.success,
    required this.imageBackground,
  });

  final Color rating;
  final Color success;
  final Color imageBackground;

  @override
  AppColors copyWith({Color? rating, Color? success, Color? imageBackground}) {
    return AppColors(
      rating: rating ?? this.rating,
      success: success ?? this.success,
      imageBackground: imageBackground ?? this.imageBackground,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) {
      return this;
    }
    return AppColors(
      rating: Color.lerp(rating, other.rating, t) ?? rating,
      success: Color.lerp(success, other.success, t) ?? success,
      imageBackground:
          Color.lerp(imageBackground, other.imageBackground, t) ?? imageBackground,
    );
  }
}

/// Shorthand so widgets can write `context.appColors.rating`.
extension AppColorsX on BuildContext {
  AppColors get appColors =>
      Theme.of(this).extension<AppColors>() ?? AppTheme.lightColors;
}

/// All colours and text styles of the app live here.
class AppTheme {
  const AppTheme._();

  static const Color seed = Color(0xFF2F6BFF);

  static const AppColors lightColors = AppColors(
    rating: Color(0xFFF5A524),
    success: Color(0xFF1E9E63),
    imageBackground: Color(0xFFF1F3F8),
  );

  static const AppColors darkColors = AppColors(
    rating: Color(0xFFFFC45C),
    success: Color(0xFF4ED8A0),
    imageBackground: Color(0xFF1B1E26),
  );

  static ThemeData get light => _build(Brightness.light, lightColors);
  static ThemeData get dark => _build(Brightness.dark, darkColors);

  static ThemeData _build(Brightness brightness, AppColors colors) {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
    );
    final TextTheme textTheme = _textTheme(scheme);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.error, width: 1.2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: textTheme.titleMedium,
        ),
      ),
      chipTheme: ChipThemeData(
        side: BorderSide(color: scheme.outlineVariant),
        backgroundColor: scheme.surface,
        selectedColor: scheme.primaryContainer,
        labelStyle: textTheme.labelLarge,
        shape: const StadiumBorder(),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
      extensions: <ThemeExtension<dynamic>>[colors],
    );
  }

  static TextTheme _textTheme(ColorScheme scheme) {
    final TextTheme base = ThemeData(brightness: scheme.brightness).textTheme;
    return base.copyWith(
      headlineSmall: base.headlineSmall?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
      ),
      titleLarge: base.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
      ),
      titleMedium: base.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      bodyMedium: base.bodyMedium?.copyWith(height: 1.45),
      labelLarge: base.labelLarge?.copyWith(fontWeight: FontWeight.w600),
    );
  }
}
