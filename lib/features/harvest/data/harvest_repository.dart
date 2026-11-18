import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../finance/finance_store.dart';
import 'harvest_models.dart';
import 'harvest_photo_upload_service.dart';

class HarvestPhotoUploadFailure {
  const HarvestPhotoUploadFailure(this.file, this.error);

  final XFile file;
  final Object error;
}

class HarvestPhotoAsset {
  const HarvestPhotoAsset({
    required this.secureUrl,
    required this.publicId,
  });

  final String secureUrl;
  final String publicId;
}

class HarvestPhotoUploadResult {
  const HarvestPhotoUploadResult({
    required this.assets,
    required this.failures,
  });

  final List<HarvestPhotoAsset> assets;
  final List<HarvestPhotoUploadFailure> failures;
}

class HarvestRepository {
  HarvestRepository({
    FirebaseFirestore? firestore,
    String Function()? currentUserId,
  })  : _firestore = firestore,
        _currentUserId = currentUserId;
  final FirebaseFirestore? _firestore;
  final String Function()? _currentUserId;
  FirebaseFirestore get _db => _firestore ?? FirebaseFirestore.instance;

  static final HarvestRepository instance = HarvestRepository();
  static const Uuid _uuid = Uuid();
  final HarvestPhotoUploadService _photoUploadService =
      HarvestPhotoUploadService();
  final StreamController<void> _localChanges =
      StreamController<void>.broadcast();

  String get userId {
    if (_currentUserId != null) return _currentUserId();
    if (Firebase.apps.isNotEmpty) {
      return FirebaseAuth.instance.currentUser?.uid ?? 'local';
    }
    return 'local';
  }

  bool get _useCloud =>
      userId != 'local' && (_firestore != null || Firebase.apps.isNotEmpty);

  String _localKey(String collection) =>
      'greenplan.harvest.v1.$userId.$collection';

  Stream<List<T>> _watch<T>(
    String collection,
    T Function(String, Map<String, dynamic>) decode,
  ) {
    if (_useCloud) {
      return _cloudCollection(collection).snapshots().map(
            (snapshot) =>
                snapshot.docs.map((doc) => decode(doc.id, doc.data())).toList(),
          );
    }
    return Stream<List<T>>.multi((controller) async {
      Future<void> emit() async {
        final rows = await _readLocal(collection);
        controller.add(rows.map((row) => decode(row.key, row.value)).toList());
      }

      await emit();
      final subscription = _localChanges.stream.listen((_) => emit());
      controller.onCancel = subscription.cancel;
    });
  }

  Future<List<MapEntry<String, Map<String, dynamic>>>> _readLocal(
    String collection,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_localKey(collection));
    if (raw == null) return [];
    final values =
        (jsonDecode(raw) as List<dynamic>).cast<Map<dynamic, dynamic>>();
    return values
        .map(
          (row) => MapEntry(
            row['id'] as String,
            Map<String, dynamic>.from(
              row['data'] as Map<dynamic, dynamic>,
            ),
          ),
        )
        .toList();
  }

  Future<void> _write(
    String collection,
    String id,
    Map<String, dynamic> data,
  ) async {
    if (_useCloud) {
      await _cloudCollection(collection).doc(id).set(data);
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    final rows = await _readLocal(collection);
    final next = [
      ...rows.where((row) => row.key != id),
      MapEntry(id, _jsonSafeMap(data)),
    ];
    final saved = await prefs.setString(
      _localKey(collection),
      jsonEncode([
        for (final row in next) {'id': row.key, 'data': row.value},
      ]),
    );
    if (!saved) throw StateError('Could not save harvest data on this device.');
    _localChanges.add(null);
  }

  Future<void> _delete(String collection, String id) async {
    if (_useCloud) {
      await _cloudCollection(collection).doc(id).delete();
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    final next =
        (await _readLocal(collection)).where((row) => row.key != id).toList();
    final saved = await prefs.setString(
      _localKey(collection),
      jsonEncode([
        for (final row in next) {'id': row.key, 'data': row.value},
      ]),
    );
    if (!saved) {
      throw StateError('Could not update harvest data on this device.');
    }
    _localChanges.add(null);
  }

  Map<String, dynamic> _jsonSafeMap(Map<String, dynamic> data) {
    dynamic convert(dynamic value) {
      if (value is Timestamp) return value.toDate().toIso8601String();
      if (value is DateTime) return value.toIso8601String();
      if (value is List) return value.map(convert).toList();
      if (value is Map) {
        return value
            .map((key, value) => MapEntry(key.toString(), convert(value)));
      }
      return value;
    }

    return Map<String, dynamic>.from(convert(data) as Map);
  }

  CollectionReference<Map<String, dynamic>> _cloudCollection(String name) =>
      _db.collection('farmers').doc(userId).collection(name);

  Stream<List<Harvest>> watchHarvests() {
    if (!_useCloud) return _watch('harvests', Harvest.fromMap);
    return Stream<List<Harvest>>.multi((controller) {
      var current = <String, Harvest>{};
      var legacy = <String, Harvest>{};
      void emit() {
        final combined = {...legacy, ...current};
        controller.add(
          combined.values.toList()
            ..sort((a, b) => a.dateTime.compareTo(b.dateTime)),
        );
      }

      final currentSubscription =
          _cloudCollection('harvests').snapshots().listen(
        (snapshot) {
          current = {
            for (final doc in snapshot.docs)
              doc.id: Harvest.fromMap(doc.id, doc.data()),
          };
          emit();
        },
        onError: controller.addError,
      );
      final legacySubscription = _cloudCollection('records').snapshots().listen(
        (snapshot) {
          legacy = {
            for (final doc in snapshot.docs)
              if (doc.data()['type'] == 'harvest')
                doc.id: _fromLegacyRecord(doc.id, doc.data()),
          };
          emit();
        },
        onError: controller.addError,
      );
      controller.onCancel = () async {
        await currentSubscription.cancel();
        await legacySubscription.cancel();
      };
    });
  }

  Stream<List<GreenhousePlot>> watchPlots() {
    if (!_useCloud) return _watch('greenhouses', GreenhousePlot.fromMap);
    final owner = userId;
    return Stream<List<GreenhousePlot>>.multi((controller) {
      var manual = <GreenhousePlot>[];
      var designed = <GreenhousePlot>[];
      void emit() {
        if (userId == owner) controller.add([...manual, ...designed]);
      }

      final plots = _watch('greenhouses', GreenhousePlot.fromMap).listen(
        (items) {
          manual = items;
          emit();
        },
        onError: controller.addError,
      );
      final farm = _db.collection('Farmers').doc(owner).snapshots().listen(
        (doc) {
          designed = designerHarvestPlots(owner, doc.data());
          emit();
        },
        onError: controller.addError,
      );
      controller.onCancel = () async {
        await plots.cancel();
        await farm.cancel();
      };
    });
  }

  /// Read the existing active greenhouse crops without duplicating their plans.
  static List<GreenhousePlot> designerHarvestPlots(
    String owner,
    Map<String, dynamic>? farm,
  ) {
    final result = <GreenhousePlot>[];
    for (final raw in farm?['greenhousePlans'] as List? ?? []) {
      if (raw is! Map || raw['ownerUid'] != owner || raw['id'] is! String) {
        continue;
      }
      final crop = raw['activeCrop'];
      if (crop is! Map ||
          crop['endedAt'] != null ||
          '${crop['name'] ?? ''}'.trim().isEmpty) {
        continue;
      }
      final layout = raw['layout'];
      final count = layout is Map
          ? harvestInt(layout['rows']) *
              harvestInt(layout['columns']) *
              harvestInt(layout['tiers'])
          : 0;
      result.add(
        GreenhousePlot(
          id: 'designer:${raw['id']}',
          userId: owner,
          name: '${raw['name'] ?? ''}',
          cropType: '${crop['name']}',
          plantCount: count,
        ),
      );
    }
    for (final raw in farm?['crops'] as List? ?? []) {
      if (raw is! Map || raw['id'] is! String || '${raw['id']}'.isEmpty) {
        continue;
      }
      final name = '${raw['name'] ?? ''}'.trim();
      if (name.isEmpty) continue;
      result.add(
        GreenhousePlot(
          id: 'crop:${raw['id']}',
          userId: owner,
          name: '${raw['plotName'] ?? raw['greenhouseName'] ?? name}',
          cropType: name,
          plantCount: harvestInt(raw['plantCount']),
        ),
      );
    }
    return result;
  }

  static const List<CropLibraryCrop> _defaultCrops = [
    CropLibraryCrop(
      id: 'seed-tomato',
      name: 'Tomato',
      emoji: '🍅',
      userId: '',
    ),
    CropLibraryCrop(
      id: 'seed-cucumber',
      name: 'Cucumber',
      emoji: '🥒',
      userId: '',
    ),
    CropLibraryCrop(
      id: 'seed-bell-pepper',
      name: 'Bell Pepper',
      emoji: '🫑',
      userId: '',
    ),
    CropLibraryCrop(
      id: 'seed-lettuce',
      name: 'Lettuce',
      emoji: '🥬',
      userId: '',
    ),
    CropLibraryCrop(
      id: 'seed-green-chili',
      name: 'Green Chili',
      emoji: '🌶️',
      userId: '',
    ),
    CropLibraryCrop(
      id: 'seed-brinjal',
      name: 'Brinjal',
      emoji: '🍆',
      userId: '',
    ),
    CropLibraryCrop(
      id: 'seed-kale',
      name: 'Kale',
      emoji: '🥬',
      userId: '',
    ),
    CropLibraryCrop(
      id: 'seed-basil',
      name: 'Basil',
      emoji: '🌿',
      userId: '',
    ),
    CropLibraryCrop(
      id: 'seed-strawberry',
      name: 'Strawberry',
      emoji: '🍓',
      userId: '',
    ),
    CropLibraryCrop(
      id: 'seed-spinach',
      name: 'Spinach',
      emoji: '🥬',
      userId: '',
    ),
    CropLibraryCrop(
      id: 'seed-coriander',
      name: 'Coriander',
      emoji: '🌿',
      userId: '',
    ),
    CropLibraryCrop(
      id: 'seed-ginger',
      name: 'Ginger',
      emoji: '🫚',
      userId: '',
    ),
  ];

  Future<void> _ensureCropLibrary() async {
    final existing = await _load('cropLibrary', CropLibraryCrop.fromMap);
    final existingIds = existing.map((crop) => crop.id).toSet();
    final missing =
        _defaultCrops.where((crop) => !existingIds.contains(crop.id)).toList();
    if (_useCloud && missing.isNotEmpty) {
      final batch = FirebaseFirestore.instance.batch();
      for (final crop in missing) {
        batch.set(
          _cloudCollection('cropLibrary').doc(crop.id),
          CropLibraryCrop(
            id: crop.id,
            name: crop.name,
            emoji: crop.emoji,
            userId: userId,
          ).toMap(),
        );
      }
      await batch.commit();
      return;
    }
    for (final crop in missing) {
      await _write(
        'cropLibrary',
        crop.id,
        CropLibraryCrop(
          id: crop.id,
          name: crop.name,
          emoji: crop.emoji,
          userId: userId,
        ).toMap(),
      );
    }
  }

  List<CropLibraryCrop> _sortCropLibrary(List<CropLibraryCrop> crops) {
    final ordered = [...crops]..sort((first, second) {
        final firstDefault =
            _defaultCrops.indexWhere((crop) => crop.id == first.id);
        final secondDefault =
            _defaultCrops.indexWhere((crop) => crop.id == second.id);
        if (firstDefault >= 0 || secondDefault >= 0) {
          if (firstDefault < 0) return 1;
          if (secondDefault < 0) return -1;
          return firstDefault.compareTo(secondDefault);
        }
        return first.name.toLowerCase().compareTo(second.name.toLowerCase());
      });
    return ordered;
  }

  Stream<List<CropLibraryCrop>> watchCropLibrary() async* {
    // The built-in catalog is usable offline. Emit it immediately so callers
    // never remain behind an indeterminate loader while cloud/local seeding is
    // in progress; the repository stream below replaces it with synced data.
    yield _sortCropLibrary(
      _defaultCrops
          .map(
            (crop) => CropLibraryCrop(
              id: crop.id,
              userId: userId,
              name: crop.name,
              emoji: crop.emoji,
            ),
          )
          .toList(),
    );
    await _ensureCropLibrary();
    yield* _watch('cropLibrary', CropLibraryCrop.fromMap).map(_sortCropLibrary);
  }

  Future<List<CropLibraryCrop>> loadCropLibrary() async {
    await _ensureCropLibrary();
    return _sortCropLibrary(
      await _load('cropLibrary', CropLibraryCrop.fromMap),
    );
  }

  Future<CropLibraryCrop> saveCustomCrop({
    required String name,
    required String emoji,
  }) async {
    final trimmedName = name.trim();
    if (trimmedName.length < 2 || trimmedName.length > 30) {
      throw StateError('Crop name must be 2 to 30 characters.');
    }
    await _ensureCropLibrary();
    final duplicate = (await _load('cropLibrary', CropLibraryCrop.fromMap)).any(
      (crop) => crop.name.trim().toLowerCase() == trimmedName.toLowerCase(),
    );
    if (duplicate) throw StateError('A crop with this name already exists.');
    final crop = CropLibraryCrop(
      id: _uuid.v4(),
      userId: userId,
      name: trimmedName,
      emoji: emoji.isEmpty ? '🌱' : emoji,
      isCustom: true,
    );
    await _write('cropLibrary', crop.id, crop.toMap());
    return crop;
  }

  Stream<List<HarvestBuyer>> watchBuyers() =>
      _watch('buyers', HarvestBuyer.fromMap);

  Stream<List<HarvestSale>> watchSales() =>
      _watch('sales', HarvestSale.fromMap);

  Stream<List<HarvestChecklistItem>> watchChecklist(String dateKey) =>
      _watch('checklist', HarvestChecklistItem.fromMap).map(
        (items) => items.where((item) => item.dateKey == dateKey).toList(),
      );

  Stream<List<HarvestReminder>> watchReminders() =>
      _watch('reminders', HarvestReminder.fromMap);

  Future<List<Harvest>> loadHarvests() async {
    if (!_useCloud) return _load('harvests', Harvest.fromMap);
    final results = <String, Harvest>{};
    final current = await _cloudCollection('harvests').get();
    for (final doc in current.docs) {
      results[doc.id] = Harvest.fromMap(doc.id, doc.data());
    }
    final legacy = await _cloudCollection('records').get();
    for (final doc in legacy.docs) {
      if (doc.data()['type'] == 'harvest') {
        results.putIfAbsent(
          doc.id,
          () => _fromLegacyRecord(doc.id, doc.data()),
        );
      }
    }
    return results.values.toList()
      ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
  }

  Harvest _fromLegacyRecord(String id, Map<String, dynamic> map) {
    final description = map['description'] as String? ?? '';
    return Harvest.fromMap(id, {
      ...map,
      'userId': map['userId'] ?? userId,
      'cropType': map['cropName'],
      'plotName': description.split(' • ').first,
      'weightKg': map['harvestQuantity'],
      'quality': switch (harvestInt(map['qualityRating'])) {
        >= 5 => 'Excellent',
        4 => 'Good',
        _ => 'Fair',
      },
      'grade': switch (harvestInt(map['qualityRating'])) {
        >= 5 => 'A',
        4 => 'B',
        _ => 'C',
      },
    });
  }

  Map<String, dynamic> _legacyRecord(Harvest harvest) => {
        'id': harvest.id,
        'userId': userId,
        'type': 'harvest',
        'cropName': harvest.cropType,
        'cropId': harvest.cropId,
        'cropEmoji': harvest.displayCropEmoji,
        'plotName': harvest.plotName,
        if (harvest.plotId != null) 'plotId': harvest.plotId,
        'crates': harvest.crates,
        'quality': harvest.quality,
        'grade': harvest.grade,
        'status': harvest.status,
        'date': harvest.dateTime.toIso8601String(),
        'description':
            '${harvest.plotName} • ${harvest.crates} crates • ${harvest.quality} quality',
        'harvestQuantity': harvest.weightKg,
        'harvestUnit': 'kg',
        'qualityRating': switch (harvest.quality) {
          'Excellent' => 5,
          'Good' => 4,
          _ => 3,
        },
        'notes': harvest.notes,
        'photoUrls': harvest.photoUrls,
        'imageUrls': harvest.photoUrls,
        'photoPublicIds': harvest.photoPublicIds,
        'createdAt': harvest.createdAt.toIso8601String(),
        'updatedAt': harvest.updatedAt.toIso8601String(),
      };

  Future<List<GreenhousePlot>> loadPlots() async =>
      _load('greenhouses', GreenhousePlot.fromMap);

  Future<List<HarvestBuyer>> loadBuyers() async =>
      _load('buyers', HarvestBuyer.fromMap);

  Future<List<HarvestSale>> loadSales() async =>
      _load('sales', HarvestSale.fromMap);

  Future<List<HarvestReminder>> loadReminders() async =>
      _load('reminders', HarvestReminder.fromMap);

  Future<List<T>> _load<T>(
    String collection,
    T Function(String, Map<String, dynamic>) decode,
  ) async {
    if (_useCloud) {
      final snapshot = await _cloudCollection(collection).get();
      return snapshot.docs.map((doc) => decode(doc.id, doc.data())).toList();
    }
    return (await _readLocal(collection))
        .map((row) => decode(row.key, row.value))
        .toList();
  }

  Future<Harvest> saveHarvest(Harvest harvest) async {
    final now = DateTime.now();
    final saved = harvest.copyWith(
      userId: userId,
      createdAt: harvest.id.isEmpty ? now : harvest.createdAt,
      updatedAt: now,
    );
    final id = saved.id.isEmpty ? _uuid.v4() : saved.id;
    final record = saved.copyWith(id: id);
    if (_useCloud) {
      final firestore = _db;
      final batch = firestore.batch()
        ..set(_cloudCollection('harvests').doc(id), record.toMap())
        ..set(_cloudCollection('records').doc(id), _legacyRecord(record));
      await batch.commit();
    } else {
      await _write('harvests', id, record.toMap());
    }
    await FinanceStore.syncHarvest(
      owner: userId,
      id: record.id,
      crop: record.cropType,
      cropId: record.cropId,
      cropEmoji: record.displayCropEmoji,
      weight: record.weightKg,
      date: record.dateTime,
    );
    return record;
  }

  Future<void> deleteHarvest(Harvest harvest) async {
    if (_useCloud) {
      final firestore = _db;
      final batch = firestore.batch()
        ..delete(_cloudCollection('harvests').doc(harvest.id))
        ..delete(_cloudCollection('records').doc(harvest.id));
      final linkedSales = (await _cloudCollection('sales').get()).docs.where(
            (doc) => doc.data()['harvestId'] == harvest.id,
          );
      for (final sale in linkedSales) {
        batch.delete(sale.reference);
      }
      await batch.commit();
    } else {
      await _delete('harvests', harvest.id);
      final linkedSales =
          (await loadSales()).where((sale) => sale.harvestId == harvest.id);
      for (final sale in linkedSales) {
        await _delete('sales', sale.id);
      }
    }
    final finance = FinanceStore(userId);
    try {
      await finance.load();
      await finance.commit(
        newHarvests:
            finance.harvests.where((row) => row['id'] != harvest.id).toList(),
        newSales: finance.sales
            .where((row) => row['harvestId'] != harvest.id)
            .toList(),
      );
    } finally {
      finance.dispose();
    }
  }

  Future<void> savePlot(GreenhousePlot plot) async {
    final id = plot.id.isEmpty ? _uuid.v4() : plot.id;
    await _write(
      'greenhouses',
      id,
      GreenhousePlot(
        id: id,
        userId: userId,
        name: plot.name,
        cropType: plot.cropType,
        plantCount: plot.plantCount,
      ).toMap(),
    );
  }

  Future<void> saveBuyer(HarvestBuyer buyer) async {
    final id = buyer.id.isEmpty ? _uuid.v4() : buyer.id;
    final saved = HarvestBuyer(
      id: id,
      userId: userId,
      name: buyer.name,
      phone: buyer.phone,
      location: buyer.location,
      notes: buyer.notes,
      contact: buyer.contact,
      crops: buyer.crops,
      terms: buyer.terms,
    );
    await _write('buyers', id, saved.toMap());
    await FinanceStore.syncBuyer(
      owner: userId,
      id: id,
      name: saved.name,
      phone: saved.phone,
      location: saved.location,
      notes: saved.notes,
      contact: saved.contact,
      crops: saved.crops,
      terms: saved.terms,
    );
  }

  Future<void> saveSale(HarvestSale sale) async {
    if (sale.weightKg <= 0 || sale.pricePerKg <= 0) {
      throw StateError('Enter a valid positive weight and price per kilogram.');
    }
    if (sale.buyerId == null) throw StateError('Select a saved buyer.');
    if (!(await loadBuyers()).any((buyer) => buyer.id == sale.buyerId)) {
      throw StateError('Select a saved buyer.');
    }
    final harvests = await loadHarvests();
    final harvest =
        harvests.where((item) => item.id == sale.harvestId).firstOrNull;
    if (harvest == null) throw StateError('Select a saved harvest entry.');
    final sales = await loadSales();
    final alreadySold = sales
        .where((item) => item.harvestId == sale.harvestId && item.id != sale.id)
        .fold<double>(0, (total, item) => total + item.weightKg);
    if (sale.weightKg > harvest.weightKg - alreadySold) {
      throw StateError('Sale quantity exceeds the remaining harvest quantity.');
    }
    final id = sale.id.isEmpty ? _uuid.v4() : sale.id;
    final saved = HarvestSale(
      id: id,
      userId: userId,
      harvestId: sale.harvestId,
      buyerId: sale.buyerId,
      marketName: sale.marketName,
      date: sale.date,
      weightKg: sale.weightKg,
      pricePerKg: sale.pricePerKg,
      total: sale.weightKg * sale.pricePerKg,
      paymentStatus: sale.paymentStatus,
      paymentMethod: sale.paymentMethod,
    );
    await _write('sales', id, saved.toMap());
    await FinanceStore.syncSale(
      owner: userId,
      id: id,
      harvestId: saved.harvestId,
      crop: harvest.cropType,
      cropId: harvest.cropId,
      cropEmoji: harvest.displayCropEmoji,
      buyerId: saved.buyerId!,
      weight: saved.weightKg,
      rate: saved.pricePerKg,
      date: saved.date,
      status: saved.paymentStatus,
      method: saved.paymentMethod,
    );
  }

  Future<void> saveChecklistItem(HarvestChecklistItem item) async {
    final id = item.id.isEmpty ? _uuid.v4() : item.id;
    await _write(
      'checklist',
      id,
      HarvestChecklistItem(
        id: id,
        userId: userId,
        dateKey: item.dateKey,
        harvestId: item.harvestId,
        label: item.label,
        isDone: item.isDone,
      ).toMap(),
    );
  }

  Future<void> saveReminder(
    HarvestReminder reminder, {
    String? expectedUserId,
  }) async {
    if (expectedUserId != null &&
        (userId != expectedUserId ||
            reminder.userId != expectedUserId ||
            expectedUserId == 'local')) {
      throw StateError('The signed-in account changed. Reopen the calendar.');
    }
    final id = reminder.id.isEmpty ? _uuid.v4() : reminder.id;
    await _write(
      'reminders',
      id,
      HarvestReminder(
        id: id,
        userId: userId,
        harvestId: reminder.harvestId,
        predictedDate: reminder.predictedDate,
        remindAt: reminder.remindAt,
        leadTimeDays: reminder.leadTimeDays,
        enabled: reminder.enabled,
        cropType: reminder.cropType,
        plotName: reminder.plotName,
        activityTitle: reminder.activityTitle,
        activityCategory: reminder.activityCategory,
        activityStatus: reminder.activityStatus,
        subjectId: reminder.subjectId,
        notes: reminder.notes,
      ).toMap(),
    );
  }

  Future<void> deleteReminder(String id) => _delete('reminders', id);

  Future<HarvestPhotoUploadResult> uploadPhotos(Iterable<XFile> files) async {
    final assets = <HarvestPhotoAsset>[];
    final failures = <HarvestPhotoUploadFailure>[];
    for (final file in files) {
      try {
        final uploaded = await _photoUploadService.upload(file);
        assets.add(
          HarvestPhotoAsset(
            secureUrl: uploaded.secureUrl,
            publicId: uploaded.publicId,
          ),
        );
      } on Exception catch (error) {
        failures.add(HarvestPhotoUploadFailure(file, error));
      }
    }
    return HarvestPhotoUploadResult(assets: assets, failures: failures);
  }

  /// Uploads one harvest image using Firebase Storage for signed-in users.
  ///
  /// The existing [uploadPhotos] method remains available for the separate
  /// batch-upload service, preserving callers that need asset public IDs.
  /// For local/demo use, returns a data URI without uploading to the cloud.
  Future<String> uploadPhoto(XFile file) async {
    final ownerUid = userId;
    final bytes = await file.readAsBytes();
    if (userId != ownerUid) {
      throw StateError(
        'The signed-in account changed. Retry the photo upload.',
      );
    }

    if (ownerUid == 'local' || Firebase.apps.isEmpty) {
      return 'data:${file.mimeType ?? 'image/jpeg'};base64,'
          '${base64Encode(bytes)}';
    }

    // Keep the user-provided filename within a single Storage object path.
    final safeName = file.name.replaceAll(RegExp('[^A-Za-z0-9._-]'), '_');
    final ref = FirebaseStorage.instance.ref(
      'farmers/$ownerUid/harvests/${_uuid.v4()}_$safeName',
    );
    final result = await ref.putData(
      bytes,
      SettableMetadata(contentType: file.mimeType),
    );
    if (userId != ownerUid) {
      throw StateError(
        'The signed-in account changed. Retry the photo upload.',
      );
    }
    return result.ref.getDownloadURL();
  }
}
