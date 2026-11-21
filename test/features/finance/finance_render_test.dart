import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_gebere/features/finance/finance_forms.dart';
import 'package:smart_gebere/features/finance/finance_page.dart';
import 'package:smart_gebere/features/finance/finance_store.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

void main() {
  testWidgets('all five finance screens render with populated records',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(400, 2100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final store = FinanceStore('render');
    await store.load();
    await store.seedDemo();
    // Use the SDK's bundled font for legible, portable review artifacts.
    await tester.runAsync(() async {
      final config = jsonDecode(
        await File('.dart_tool/package_config.json').readAsString(),
      ) as Map<String, dynamic>;
      final flutter = (config['packages'] as List<dynamic>)
          .cast<Map<String, dynamic>>()
          .firstWhere((p) => p['name'] == 'flutter');
      final root = Directory.fromUri(Uri.parse(flutter['rootUri'] as String))
          .parent
          .parent;
      final font = File(
        '${root.path}/bin/cache/artifacts/material_fonts/roboto-regular.ttf',
      );
      final loader = FontLoader('Roboto')
        ..addFont(Future.value(ByteData.sublistView(await font.readAsBytes())));
      await loader.load();
      final icons = FontLoader('MaterialIcons')
        ..addFont(
          Future.value(
            ByteData.sublistView(
              await File(
                '${root.path}/bin/cache/artifacts/material_fonts/materialicons-regular.otf',
              ).readAsBytes(),
            ),
          ),
        );
      await icons.load();
      final emojiFile =
          File('${Platform.environment['WINDIR']}/Fonts/seguiemj.ttf');
      if (emojiFile.existsSync()) {
        final emoji = FontLoader('Segoe UI Emoji')
          ..addFont(
            Future.value(
              ByteData.sublistView(await emojiFile.readAsBytes()),
            ),
          );
        await emoji.load();
      }
    });
    final screens = <String, Widget>{
      'income-desktop': const FinancePage(
        owner: 'render',
        embedded: true,
        singleView: true,
        initialView: FinanceView.income,
      ),
      'costs-desktop': const FinancePage(
        owner: 'render',
        embedded: true,
        singleView: true,
        initialView: FinanceView.costs,
      ),
      'dashboard-desktop': const FinancePage(
        owner: 'render',
        embedded: true,
        dashboardOnly: true,
      ),
      'analytics': const FinancePage(owner: 'render'),
      'income':
          const FinancePage(owner: 'render', initialView: FinanceView.income),
      'costs':
          const FinancePage(owner: 'render', initialView: FinanceView.costs),
      'buyer': BuyerForm(store: store),
      'sale': SaleForm(store: store, sale: store.sales.first),
    };
    for (final entry in screens.entries) {
      tester.view.physicalSize = entry.key.endsWith('-desktop')
          ? const Size(1920, 1080)
          : const Size(400, 2100);
      debugPrint('Rendering ${entry.key}');
      final key = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: MaterialApp(
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              fontFamily: 'Roboto',
              fontFamilyFallback: const ['Segoe UI Emoji'],
            ),
            home: entry.value,
          ),
        ),
      );
      await tester.pumpAndSettle();
      if (entry.key == 'analytics') {
        await tester.tap(find.text('This month'));
        await tester.pumpAndSettle();
      }
      expect(tester.takeException(), isNull, reason: entry.key);
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final image = await boundary.toImage();
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        await Directory('build/finance-review').create(recursive: true);
        await File('build/finance-review/${entry.key}.png')
            .writeAsBytes(bytes!.buffer.asUint8List());
        image.dispose();
      });
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    }
  });
}
