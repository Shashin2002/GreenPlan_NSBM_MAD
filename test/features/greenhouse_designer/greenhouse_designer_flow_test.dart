import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_gebere/features/greenhouse_designer/data/greenhouse_plan_repository.dart';
import 'package:smart_gebere/features/greenhouse_designer/domain/greenhouse_plan.dart';
import 'package:smart_gebere/features/greenhouse_designer/presentation/greenhouse_designer_module.dart';

void main() {
  testWidgets('completes the wizard, saves once, and opens saved plan details',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final firestore = FakeFirebaseFirestore();
    final repository = GreenhousePlanRepository(
      firestore: firestore,
      localStore: _MemoryPlanStore(),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: GreenhouseDesignerModule(
          ownerUid: 'owner-1',
          repository: repository,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('New Greenhouse Plan'));
    await tester.pumpAndSettle();
    final setupFields = find.byType(TextFormField);
    await tester.enterText(setupFields.at(0), 'North greenhouse');
    await tester.enterText(setupFields.at(1), '12');
    await tester.enterText(setupFields.at(2), '6');
    await tester.enterText(setupFields.at(3), '2');
    await tester.enterText(setupFields.at(6), '250');
    await tester.ensureVisible(find.text('Continue to farm location'));
    await tester.tap(find.text('Continue to farm location'));
    await tester.pumpAndSettle();

    final locationFields = find.byType(TextFormField);
    await tester.enterText(locationFields.at(0), '6.9271');
    await tester.enterText(locationFields.at(1), '79.8612');
    await tester.ensureVisible(find.text('Climate zone (selected by you)'));
    await tester.tap(find.text('Climate zone (selected by you)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tropical').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Water source'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Well').last);
    await tester.pumpAndSettle();
    expect(find.text('Continue to greenhouse design'), findsOneWidget);
    await tester.tap(find.text('Continue to greenhouse design'));
    await tester.pumpAndSettle();

    expect(find.text('North greenhouse'), findsOneWidget);
    expect(find.textContaining('72.0 m²'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Select crop'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Select crop'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tomato').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Use crop in this greenhouse'));
    await tester.pumpAndSettle();
    expect(find.text('Start Tomato cycle'), findsOneWidget);
    await tester.tap(find.text('Start crop'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Next: Review & Cost'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Next: Review & Cost'));
    await tester.pumpAndSettle();

    expect(find.text('Plan summary'), findsOneWidget);
    expect(find.text('Planting positions'), findsOneWidget);
    expect(find.textContaining('not BOM cost'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Next: Review & Cost'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Next: Review & Cost'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Save plan'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Save plan'));
    await tester.tap(find.text('Save plan'));
    await tester.pumpAndSettle();

    expect(find.text('Greenhouse Plan Created!'), findsOneWidget);
    await tester.tap(find.text('View Plan Details'));
    await tester.pumpAndSettle();

    expect(find.text('Greenhouse dashboard'), findsOneWidget);
    expect(find.textContaining('LKR 250000.00'), findsOneWidget);
    expect(find.text('Plant positions'), findsOneWidget);
    expect(find.text('1 rows × 1 × 1 tiers'), findsOneWidget);
    expect(find.text('Tomato'), findsOneWidget);
    final stored = await firestore.collection('Farmers').doc('owner-1').get();
    final planData = (stored.data()!['greenhousePlans'] as List).single as Map;
    expect(stored.data()!['greenhousePlans'], hasLength(1));
    expect(planData['name'], 'North greenhouse');
    expect(planData['lengthMeters'], 12);
    expect(planData['widthMeters'], 6);
    expect(planData['budgetLkr'], 250000);
  });
}

class _MemoryPlanStore implements GreenhousePlanLocalStore {
  final Map<String, List<GreenhousePlan>> _plans = {};

  @override
  Future<List<GreenhousePlan>> load(String ownerUid) async =>
      List<GreenhousePlan>.of(_plans[ownerUid] ?? const []);

  @override
  Future<void> save(String ownerUid, List<GreenhousePlan> plans) async {
    if (plans.any((plan) => plan.ownerUid != ownerUid)) {
      throw ArgumentError('Owner mismatch');
    }
    _plans[ownerUid] = List<GreenhousePlan>.of(plans);
  }
}
