import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smart_gebere/features/finance/finance_store.dart';
import 'package:smart_gebere/features/harvest/data/harvest_models.dart';
import 'package:smart_gebere/features/harvest/data/harvest_repository.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('local harvest, buyer, sale, checklist, and reminder data persists',
      () async {
    final repository = HarvestRepository.instance;
    final analyticsStore = FinanceStore('local');
    addTearDown(analyticsStore.dispose);
    await analyticsStore.load();
    final harvest = await repository.saveHarvest(
      Harvest(
        id: '',
        userId: '',
        cropType: 'Tomato',
        cropId: 'seed-tomato',
        cropEmoji: '🍅',
        plotName: 'North Plot',
        dateTime: DateTime(2026, 10, 4, 7, 30),
        weightKg: 18,
        crates: 2,
        quality: 'Excellent',
        grade: 'A',
        notes: 'Morning collection',
        photoUrls: const [
          'https://res.cloudinary.com/test/image/upload/harvest.jpg',
        ],
        photoPublicIds: const ['greenplan/harvests/harvest'],
        status: 'Collected',
        buyerId: null,
        pricePerKg: 0,
        totalValue: 0,
        paymentStatus: 'Pending',
        paymentMethod: '',
        cycleNumber: 1,
        avgPerPlantGrams: 0,
        createdAt: DateTime(2026, 10, 4),
        updatedAt: DateTime(2026, 10, 4),
      ),
    );
    const buyer = HarvestBuyer(
      id: '',
      userId: '',
      name: 'Local Buyer',
      phone: '5550100',
      location: 'Kandy',
      notes: '',
    );
    await repository.saveBuyer(buyer);
    final savedBuyer = (await repository.loadBuyers()).single;
    await repository.saveSale(
      HarvestSale(
        id: '',
        userId: '',
        harvestId: harvest.id,
        buyerId: savedBuyer.id,
        marketName: 'Kandy',
        date: DateTime(2026, 10, 5),
        weightKg: 8,
        pricePerKg: 12,
        total: 0,
        paymentStatus: 'Paid',
        paymentMethod: 'Cash',
      ),
    );
    await repository.saveChecklistItem(
      const HarvestChecklistItem(
        id: 'check-1',
        userId: '',
        dateKey: '2026-10-04',
        harvestId: null,
        label: 'Prepare clean crates',
        isDone: true,
      ),
    );
    await repository.saveReminder(
      HarvestReminder(
        id: 'reminder-1',
        userId: '',
        harvestId: harvest.id,
        predictedDate: DateTime(2026, 10, 8),
        remindAt: DateTime(2026, 10, 7),
        leadTimeDays: 1,
        enabled: true,
        cropType: 'Tomato',
        plotName: 'North Plot',
      ),
    );

    expect((await repository.loadHarvests()).single.weightKg, 18);
    final loadedHarvest = (await repository.loadHarvests()).single;
    expect(loadedHarvest.cropId, 'seed-tomato');
    expect(loadedHarvest.cropName, 'Tomato');
    expect(loadedHarvest.cropEmoji, '🍅');
    expect(
      loadedHarvest.photoUrls,
      ['https://res.cloudinary.com/test/image/upload/harvest.jpg'],
    );
    expect(loadedHarvest.photoPublicIds, ['greenplan/harvests/harvest']);
    expect(analyticsStore.harvests.single['id'], harvest.id);
    expect((await repository.loadBuyers()).single.name, 'Local Buyer');
    expect(analyticsStore.buyers.single['name'], 'Local Buyer');
    final sale = (await repository.loadSales()).single;
    expect(sale.weightKg, 8);
    expect(sale.total, 96);
    expect(analyticsStore.sales.single['id'], sale.id);
    expect((await repository.loadReminders()).single.cropType, 'Tomato');
    final checklist = await repository.watchChecklist('2026-10-04').first;
    expect(checklist.single.isDone, isTrue);
  });

  test('custom crops persist in the library and duplicate names are rejected',
      () async {
    final repository = HarvestRepository.instance;
    final crop = await repository.saveCustomCrop(
      name: '  Dragon Fruit  ',
      emoji: '🐉',
    );

    expect(crop.name, 'Dragon Fruit');
    expect(crop.isCustom, isTrue);
    expect(crop.userId, repository.userId);
    final library = await repository.loadCropLibrary();
    expect(
      library.any((saved) => saved.id == crop.id && saved.emoji == '🐉'),
      isTrue,
    );
    expect(
      library.take(3).map((item) => item.name),
      ['Tomato', 'Cucumber', 'Bell Pepper'],
    );
    await expectLater(
      repository.saveCustomCrop(name: 'dragon fruit', emoji: '🌱'),
      throwsStateError,
    );
    await expectLater(
      repository.saveCustomCrop(name: 'A', emoji: '🌱'),
      throwsStateError,
    );
  });

  test('legacy harvests retain their stored crop name and fallback emoji',
      () async {
    final harvest = Harvest.fromMap(
      'legacy-harvest',
      {'cropName': 'Kale'},
    );

    expect(harvest.cropType, 'Kale');
    expect(harvest.cropId, isNull);
    expect(harvest.displayCropEmoji, '🌱');
  });

  test('sale cannot exceed remaining harvest quantity', () async {
    final repository = HarvestRepository.instance;
    final harvest = await repository.saveHarvest(
      Harvest(
        id: 'harvest-capacity',
        userId: '',
        cropType: 'Beans',
        plotName: 'East Plot',
        dateTime: DateTime(2026, 10, 4),
        weightKg: 5,
        crates: 1,
        quality: 'Good',
        grade: 'B',
        notes: '',
        photoUrls: const [],
        status: 'Collected',
        buyerId: null,
        pricePerKg: 0,
        totalValue: 0,
        paymentStatus: 'Pending',
        paymentMethod: '',
        cycleNumber: 1,
        avgPerPlantGrams: 0,
        createdAt: DateTime(2026, 10, 4),
        updatedAt: DateTime(2026, 10, 4),
      ),
    );
    await repository.saveBuyer(
      const HarvestBuyer(
        id: 'buyer-capacity',
        userId: '',
        name: 'Buyer',
        phone: '',
        location: '',
        notes: '',
      ),
    );

    await expectLater(
      repository.saveSale(
        HarvestSale(
          id: '',
          userId: '',
          harvestId: harvest.id,
          buyerId: 'buyer-capacity',
          marketName: '',
          date: DateTime(2026, 10, 4),
          weightKg: 6,
          pricePerKg: 2,
          total: 0,
          paymentStatus: 'Pending',
          paymentMethod: '',
        ),
      ),
      throwsStateError,
    );
  });
}
