import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Sizes reused across the app, so everything looks consistent.
class AppDimens {
  AppDimens._();
  static const double radiusCard = 16;
  static const double radiusInput = 14;
  static const double radiusSheet = 24;
  static const double buttonHeight = 54; // big tap target for drivers
  static const double pagePadding = 20;
}

/// The Material 3 theme for the whole app. Widgets pick these styles up
/// automatically, so screens rarely need to set colours themselves.
class AppTheme {
  AppTheme._();

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(seedColor: AppColors.primary).copyWith(
      primary: AppColors.primary,
      onPrimary: Colors.white,
      primaryContainer: AppColors.primarySoft,
      onPrimaryContainer: AppColors.primaryDark,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
      onSurfaceVariant: AppColors.textSecondary,
      outline: AppColors.border,
      outlineVariant: AppColors.border,
      error: AppColors.error,
      surfaceTint: Colors.transparent, // stops M3 from tinting cards pink/teal
    );

    // fontFamily 'Inter' = the font bundled in assets/fonts (see pubspec).
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: 'Inter',
    );
    final text = _textTheme(base.textTheme);
    final rounded = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppDimens.radiusInput),
    );
    final buttonText = text.labelLarge?.copyWith(fontSize: 16);

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.background,
      textTheme: text,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        systemOverlayStyle: SystemUiOverlayStyle.dark, // dark status-bar icons
        titleTextStyle: text.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusCard),
          side: const BorderSide(color: AppColors.border),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(AppDimens.buttonHeight),
          shape: rounded,
          textStyle: buttonText,
          // While loading the button is disabled: keep it teal, not grey.
          disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.55),
          disabledForegroundColor: Colors.white,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(AppDimens.buttonHeight),
          shape: rounded,
          textStyle: buttonText,
          foregroundColor: AppColors.textPrimary,
          backgroundColor: AppColors.surface,
          side: const BorderSide(color: AppColors.border),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          textStyle: text.labelLarge,
        ),
      ),
      inputDecorationTheme: _inputTheme(text),
      // Solid teal floating buttons (easy to spot while driving).
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        extendedTextStyle: buttonText,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.textPrimary,
        contentTextStyle: text.bodyMedium?.copyWith(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppDimens.radiusSheet),
          ),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        space: 1,
        thickness: 1,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primary,
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: AppColors.primary,
        unselectedLabelColor: AppColors.textSecondary,
        indicatorColor: AppColors.primary,
        labelStyle: text.titleSmall,
        unselectedLabelStyle: text.titleSmall,
      ),
    );
  }

  /// Inter (bundled, works offline) with tighter, bolder headings.
  static TextTheme _textTheme(TextTheme base) {
    final t = base.apply(
      fontFamily: 'Inter',
      bodyColor: AppColors.textPrimary,
      displayColor: AppColors.textPrimary,
    );
    const bold = FontWeight.w700;
    const semi = FontWeight.w600;
    return t.copyWith(
      headlineLarge: t.headlineLarge?.copyWith(
        fontWeight: bold,
        letterSpacing: -0.8,
      ),
      headlineMedium: t.headlineMedium?.copyWith(
        fontWeight: bold,
        letterSpacing: -0.6,
      ),
      headlineSmall: t.headlineSmall?.copyWith(
        fontWeight: bold,
        letterSpacing: -0.4,
      ),
      titleLarge: t.titleLarge?.copyWith(
        fontWeight: bold,
        fontSize: 20,
        letterSpacing: -0.3,
      ),
      titleMedium: t.titleMedium?.copyWith(
        fontWeight: semi,
        letterSpacing: -0.1,
      ),
      titleSmall: t.titleSmall?.copyWith(fontWeight: semi),
      bodyLarge: t.bodyLarge?.copyWith(height: 1.45),
      bodyMedium: t.bodyMedium?.copyWith(height: 1.45),
      labelLarge: t.labelLarge?.copyWith(fontWeight: semi),
    );
  }

  /// Modern "filled" inputs: grey with no border; white + teal border when
  /// focused. WidgetStateColor picks a colour based on the field's state.
  static InputDecorationTheme _inputTheme(TextTheme t) {
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDimens.radiusInput),
          borderSide: BorderSide(color: color, width: width),
        );
    bool focused(Set<WidgetState> s) => s.contains(WidgetState.focused);

    return InputDecorationTheme(
      filled: true,
      fillColor: WidgetStateColor.resolveWith(
        (s) => focused(s) ? AppColors.surface : AppColors.inputFill,
      ),
      prefixIconColor: WidgetStateColor.resolveWith(
        (s) => focused(s) ? AppColors.primary : AppColors.textMuted,
      ),
      suffixIconColor: AppColors.textMuted,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
      hintStyle: t.bodyLarge?.copyWith(color: AppColors.textMuted),
      errorStyle: t.bodySmall?.copyWith(color: AppColors.error),
      errorMaxLines:
          2, // long messages wrap instead of being cut off with "..."
      border: border(Colors.transparent),
      enabledBorder: border(Colors.transparent),
      disabledBorder: border(Colors.transparent),
      focusedBorder: border(AppColors.primary, 1.5),
      errorBorder: border(AppColors.error.withValues(alpha: 0.6)),
      focusedErrorBorder: border(AppColors.error, 1.5),
    );
  }
}
