import 'dart:async';
import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_gebere/Disease_page/disease_detection.dart';
import 'package:smart_gebere/core/services/disease_analysis_service.dart';
import 'package:smart_gebere/features/ai_doctor/disease_history_repository.dart';
import 'package:smart_gebere/l10n/app_localizations.dart';

import '../../core/services/private_cache_test_support.dart';

class ImageFilePicker extends FilePicker {
  ImageFilePicker({this.waitForSelection});

  final Completer<void>? waitForSelection;

  @override
  Future<FilePickerResult?> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    void Function(FilePickerStatus)? onFileLoading,
    bool allowCompression = true,
    int compressionQuality = 30,
    bool allowMultiple = false,
    bool withData = false,
    bool withReadStream = false,
    bool lockParentWindow = false,
    bool readSequential = false,
  }) async {
    expect(withData, isTrue);
    await waitForSelection?.future;
    final bytes = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+jRZkAAAAASUVORK5CYII=',
    );
    return FilePickerResult(
      [PlatformFile(name: 'leaf.png', size: bytes.length, bytes: bytes)],
    );
  }
}

void main() {
  for (final succeeds in [true, false]) {
    testWidgets(
        'browser upload and detect ${succeeds ? "shows result and saves history" : "shows error without saving history"}',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      final auth = TestCacheAuth('disease-test-user');
      final session = auth.session();
      addTearDown(session.dispose);
      addTearDown(auth.changes.close);
      FilePicker.platform = ImageFilePicker();
      tester.view.resetPhysicalSize();
      tester.view.physicalSize = const Size(1200, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      var calls = 0;
      final service = DiseaseAnalysisService(
        apiKey: 'test',
        preferredModel: 'mobile-model',
        isWeb: true,
        httpClient: MockClient((request) async {
          calls++;
          if (!succeeds) {
            return http.Response(
              jsonEncode({
                'error': {
                  'code': 403,
                  'message': 'Permission denied',
                  'status': 'PERMISSION_DENIED',
                },
              }),
              403,
            );
          }
          return http.Response(
            jsonEncode({
              'candidates': [
                {
                  'content': {
                    'parts': [
                      {
                        'text':
                            '**Disease Name:** Possible leaf spot\n**Symptoms:** Brown spots.',
                      }
                    ],
                    'role': 'model',
                  },
                  'finishReason': 'STOP',
                }
              ],
            }),
            200,
          );
        }),
      );
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [AppLocalizations.delegate],
          home: ImageAnalyzer(analysisService: service, cacheSession: session),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppLocalizations(const Locale('en')).gallery));
      await tester.pumpAndSettle();
      final button = find.widgetWithText(
        ElevatedButton,
        AppLocalizations(const Locale('en')).detect,
      );
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(calls, 1);
      final prefs = await SharedPreferences.getInstance();
      if (succeeds) {
        expect(find.textContaining('Possible leaf spot'), findsWidgets);
        expect(
          prefs.getString(DiseaseHistoryRepository.keyFor('disease-test-user')),
          contains('Possible leaf spot'),
        );
      } else {
        expect(
          find.text('Failed to generate response. Please try again.'),
          findsOneWidget,
        );
        expect(
          prefs.getString(
            DiseaseHistoryRepository.keyFor('disease-test-user'),
          ),
          isNull,
        );
      }
      expect(prefs.getString('detection_history'), isNull);
      expect(tester.takeException(), isNull);
    });
  }
}
