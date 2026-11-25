import 'package:flutter/material.dart' show CircleAvatar, Key, MemoryImage;
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/features/personal_profile/edit_personal_profile_page.dart';
import 'package:smart_gebere/main_ui_preview.dart';

void main() {
  testWidgets('opens the country-aware Signup preview', (tester) async {
    await tester.pumpWidget(const GreenPlanUiPreviewApp());
    await tester.tap(find.byKey(const Key('preview-signup')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('country-selector')), findsOneWidget);
    expect(find.text('Sri Lankan Phone Number (+94)'), findsNothing);
  });

  testWidgets('opens the photo-enabled Edit Profile preview', (tester) async {
    await tester.pumpWidget(const GreenPlanUiPreviewApp());
    await tester.tap(find.byKey(const Key('preview-edit-profile')));
    await tester.pumpAndSettle();
    expect(find.text('Change Photo'), findsOneWidget);
    expect(find.byType(EditPersonalProfilePage), findsOneWidget);
  });

  testWidgets('selects and renders a valid photo preview', (tester) async {
    await tester.pumpWidget(const GreenPlanUiPreviewApp());
    await tester.tap(find.byKey(const Key('preview-edit-profile')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('change-profile-photo')));
    await tester.pumpAndSettle();

    expect(find.text('New photo selected'), findsOneWidget);
    final avatar = tester.widget<CircleAvatar>(
      find.byWidgetPredicate(
        (widget) =>
            widget is CircleAvatar && widget.backgroundImage is MemoryImage,
      ),
    );
    expect(
      (avatar.backgroundImage! as MemoryImage).bytes.length,
      greaterThan(8),
    );
    expect(tester.takeException(), isNull);
  });
}
