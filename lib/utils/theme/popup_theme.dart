import 'package:flutter/material.dart';

enum GreenPlanFeedbackTone { neutral, success, error, warning, info }

abstract final class GreenPlanPopupTheme {
  static const green = Color(0xFF1F5E25);
  static const greenBright = Color(0xFF2E7D32);
  static const ink = Color(0xFF203028);
  static const mutedInk = Color(0xFF526359);
  static const surface = Color(0xFFFFFFFF);
  static const softSurface = Color(0xFFF7FAF6);
  static const border = Color(0xFFE2EAE0);
  static const error = Color(0xFFB3261E);
  static const destructiveSurface = Color(0xFFFDE8E7);
  static const warning = Color(0xFF8A4B08);
  static const info = Color(0xFF175A73);
  static const successSurface = Color(0xFF1F5E25);
  static const errorSurface = Color(0xFF9F2722);
  static const warningSurface = Color(0xFF81500B);
  static const infoSurface = Color(0xFF175A73);
  static const cornerRadius = 22.0;

  static ThemeData apply(ThemeData base) {
    final scheme = base.colorScheme.copyWith(
      primary: greenBright,
      onPrimary: Colors.white,
      surface: surface,
      onSurface: ink,
      error: error,
      onError: Colors.white,
    );
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(cornerRadius),
      side: const BorderSide(color: border),
    );
    final titleStyle =
        (base.textTheme.titleLarge ?? const TextStyle()).copyWith(
      color: ink,
      fontSize: 20,
      fontWeight: FontWeight.w700,
      height: 1.25,
    );
    final bodyStyle = (base.textTheme.bodyLarge ?? const TextStyle()).copyWith(
      color: mutedInk,
      fontSize: 15,
      height: 1.5,
    );

    return base.copyWith(
      colorScheme: scheme,
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 12,
        shadowColor: const Color(0x1F18231B),
        shape: shape,
        titleTextStyle: titleStyle,
        contentTextStyle: bodyStyle,
        actionsPadding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: green,
        contentTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          height: 1.4,
          fontWeight: FontWeight.w500,
        ),
        actionTextColor: const Color(0xFFD8F2D5),
        disabledActionTextColor: const Color(0xFFB8C6B9),
        behavior: SnackBarBehavior.floating,
        elevation: 8,
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: surface,
        modalElevation: 12,
        elevation: 8,
        showDragHandle: false,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 10,
        shadowColor: const Color(0x1F18231B),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: border),
        ),
        textStyle: bodyStyle,
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 12,
        shadowColor: const Color(0x1F18231B),
        shape: shape,
        headerBackgroundColor: green,
        headerForegroundColor: Colors.white,
        todayForegroundColor: const WidgetStatePropertyAll(green),
        todayBorder: const BorderSide(color: green, width: 1.5),
        dayForegroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled) ? mutedInk : ink,
        ),
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: surface,
        shape: shape,
        elevation: 12,
        hourMinuteColor: softSurface,
        hourMinuteTextColor: ink,
        dialBackgroundColor: softSurface,
        dialHandColor: greenBright,
        dialTextColor: ink,
        entryModeIconColor: green,
        dayPeriodColor: const Color(0xFFE5F1E2),
        dayPeriodTextColor: green,
        helpTextStyle: const TextStyle(
          color: mutedInk,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  static SnackBar snackBar({
    required Widget content,
    GreenPlanFeedbackTone tone = GreenPlanFeedbackTone.neutral,
    IconData? icon,
    SnackBarAction? action,
    Duration? duration,
  }) =>
      SnackBar(
        content: icon == null
            ? content
            : Row(
                children: [
                  Icon(icon, color: Colors.white, size: 20),
                  const SizedBox(width: 12),
                  Expanded(child: content),
                ],
              ),
        backgroundColor: _snackBarColor(tone),
        behavior: SnackBarBehavior.floating,
        elevation: 8,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        action: action,
        duration: duration ?? const Duration(seconds: 4),
      );

  static void showSnackBar(
    BuildContext context, {
    required String message,
    GreenPlanFeedbackTone tone = GreenPlanFeedbackTone.neutral,
    IconData? icon,
    SnackBarAction? action,
    Duration? duration,
    bool replaceCurrent = false,
  }) {
    final messenger = ScaffoldMessenger.of(context);
    if (replaceCurrent) messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      snackBar(
        content: Text(message),
        tone: tone,
        icon: icon,
        action: action,
        duration: duration,
      ),
    );
  }

  static Color _snackBarColor(GreenPlanFeedbackTone tone) => switch (tone) {
        GreenPlanFeedbackTone.neutral => green,
        GreenPlanFeedbackTone.success => successSurface,
        GreenPlanFeedbackTone.error => errorSurface,
        GreenPlanFeedbackTone.warning => warningSurface,
        GreenPlanFeedbackTone.info => infoSurface,
      };
}
