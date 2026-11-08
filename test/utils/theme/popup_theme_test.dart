import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/utils/theme/app_theme.dart';
import 'package:smart_gebere/utils/theme/popup_theme.dart';

void main() {
  test('applies consistent modern popup component themes', () {
    final theme = GreenPlanPopupTheme.apply(ThemeData());

    expect(theme.dialogTheme.backgroundColor, Colors.white);
    expect(theme.dialogTheme.surfaceTintColor, Colors.transparent);
    expect(
      (theme.dialogTheme.shape! as RoundedRectangleBorder)
          .borderRadius
          .resolve(TextDirection.ltr)
          .topLeft
          .x,
      22,
    );
    expect(theme.snackBarTheme.behavior, SnackBarBehavior.floating);
    expect(theme.snackBarTheme.backgroundColor, GreenPlanPopupTheme.green);
    expect(theme.bottomSheetTheme.backgroundColor, Colors.white);
    expect(theme.popupMenuTheme.color, Colors.white);
  });

  test('feedback helper preserves severity colors and floating shape', () {
    final success = GreenPlanPopupTheme.snackBar(
      content: const Text('Saved'),
      tone: GreenPlanFeedbackTone.success,
      icon: Icons.check_circle_outline,
    );
    final error = GreenPlanPopupTheme.snackBar(
      content: const Text('Could not save'),
      tone: GreenPlanFeedbackTone.error,
    );

    expect(success.backgroundColor, GreenPlanPopupTheme.successSurface);
    expect(error.backgroundColor, GreenPlanPopupTheme.errorSurface);
    expect(success.behavior, SnackBarBehavior.floating);
    expect(success.action, isNull);
  });

  test('production light theme includes the popup design system', () {
    final theme = TAppTheme.lightTheme;

    expect(theme.colorScheme.primary, GreenPlanPopupTheme.greenBright);
    expect(theme.dialogTheme.backgroundColor, GreenPlanPopupTheme.surface);
    expect(theme.snackBarTheme.behavior, SnackBarBehavior.floating);
  });
}
