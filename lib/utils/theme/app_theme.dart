import 'package:flutter/material.dart';
import 'package:smart_gebere/utils/theme/popup_theme.dart';

class TAppTheme {
  static final ThemeData lightTheme = GreenPlanPopupTheme.apply(
    ThemeData(
      brightness: Brightness.light,
      primarySwatch: Colors.green,
      fontFamilyFallback: const [
        'NotoSansSinhala',
        'NotoSansEthiopic',
        'NotoSansTamil',
      ],
      colorScheme: ColorScheme.fromSeed(
        seedColor: GreenPlanPopupTheme.greenBright,
      ),
    ),
  );

  static final ThemeData darkTheme = GreenPlanPopupTheme.apply(
    ThemeData(
      brightness: Brightness.dark,
      primarySwatch: Colors.green,
      fontFamilyFallback: const [
        'NotoSansSinhala',
        'NotoSansEthiopic',
        'NotoSansTamil',
      ],
      colorScheme: ColorScheme.fromSeed(
        seedColor: GreenPlanPopupTheme.greenBright,
        brightness: Brightness.dark,
      ),
    ),
  );
}
