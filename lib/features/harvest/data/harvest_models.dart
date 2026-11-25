import 'package:cloud_firestore/cloud_firestore.dart';

DateTime harvestDate(dynamic value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  return DateTime.tryParse(value?.toString() ?? '') ?? DateTime.now();
}

double harvestNumber(dynamic value) =>
    value is num ? value.toDouble() : double.tryParse('$value') ?? 0;

int harvestInt(dynamic value) =>
    value is num ? value.toInt() : int.tryParse('$value') ?? 0;

String harvestCropEmoji(dynamic value) =>
    value is String && value.isNotEmpty ? value : '🌱';

class Harvest {
  const Harvest({
    required this.id,
    required this.userId,
    required this.cropType,
    required this.plotName,
    required this.dateTime,
    required this.weightKg,
    required this.crates,
    required this.quality,
    required this.grade,
    required this.notes,
    required this.photoUrls,
    required this.status,
    required this.buyerId,
    required this.pricePerKg,
    required this.totalValue,
    required this.paymentStatus,
    required this.paymentMethod,
    required this.cycleNumber,
    required this.avgPerPlantGrams,
    required this.createdAt,
    required this.updatedAt,
    this.photoPublicIds = const [],
    this.cropId,
    this.cropEmoji,
    this.plotId,
  });

  factory Harvest.fromMap(String id, Map<String, dynamic> map) => Harvest(
        id: id,
        userId: map['userId'] as String? ?? '',
        cropType:
            map['cropName'] as String? ?? map['cropType'] as String? ?? '',
        cropId: map['cropId'] as String?,
        cropEmoji: harvestCropEmoji(map['cropEmoji'] ?? map['emoji']),
        plotName: map['plotName'] as String? ?? '',
        plotId: map['plotId'] as String?,
        dateTime: harvestDate(map['dateTime'] ?? map['date']),
        weightKg: harvestNumber(map['weightKg'] ?? map['harvestQuantity']),
        crates: harvestInt(map['crates']),
        quality: map['quality'] as String? ?? '',
        grade: map['grade'] as String? ?? '',
        notes: map['notes'] as String? ?? '',
        photoUrls:
            (map['photoUrls'] as List? ?? map['imageUrls'] as List? ?? [])
                .map((value) => value.toString())
                .toList(),
        photoPublicIds: (map['photoPublicIds'] as List? ?? [])
            .map((value) => value.toString())
            .toList(),
        status: map['status'] as String? ?? 'Collected',
        buyerId: map['buyerId'] as String?,
        pricePerKg: harvestNumber(map['pricePerKg']),
        totalValue: harvestNumber(map['totalValue']),
        paymentStatus: map['paymentStatus'] as String? ?? 'Pending',
        paymentMethod: map['paymentMethod'] as String? ?? '',
        cycleNumber: harvestInt(map['cycleNumber']),
        avgPerPlantGrams: harvestNumber(map['avgPerPlantGrams']),
        createdAt: harvestDate(map['createdAt']),
        updatedAt: harvestDate(map['updatedAt']),
      );

  final String id;
  final String userId;
  final String cropType;
  final String? cropId;
  final String? cropEmoji;
  String get cropName => cropType;
  String get displayCropEmoji => harvestCropEmoji(cropEmoji);
  String get cropKey => 'name:${cropType.trim().toLowerCase()}';
  bool sameGrowingSource(Harvest other) {
    final sameCrop = cropId != null && other.cropId != null
        ? cropId == other.cropId
        : cropKey == other.cropKey;
    final samePlot = plotId != null && other.plotId != null
        ? plotId == other.plotId
        : plotName.trim().toLowerCase() == other.plotName.trim().toLowerCase();
    return sameCrop && samePlot;
  }

  final String plotName;
  final String? plotId;
  final DateTime dateTime;
  final double weightKg;
  final int crates;
  final String quality;
  final String grade;
  final String notes;
  final List<String> photoUrls;
  final List<String> photoPublicIds;
  final String status;
  final String? buyerId;
  final double pricePerKg;
  final double totalValue;
  final String paymentStatus;
  final String paymentMethod;
  final int cycleNumber;
  final double avgPerPlantGrams;
  final DateTime createdAt;
  final DateTime updatedAt;

  Map<String, dynamic> toMap() => {
        'userId': userId,
        'cropType': cropType,
        'cropName': cropType,
        if (cropId != null) 'cropId': cropId,
        'cropEmoji': displayCropEmoji,
        'plotName': plotName,
        if (plotId != null) 'plotId': plotId,
        'dateTime': Timestamp.fromDate(dateTime),
        'weightKg': weightKg,
        'crates': crates,
        'quality': quality,
        'grade': grade,
        'notes': notes,
        'photoUrls': photoUrls,
        'photoPublicIds': photoPublicIds,
        'status': status,
        'buyerId': buyerId,
        'pricePerKg': pricePerKg,
        'totalValue': totalValue,
        'paymentStatus': paymentStatus,
        'paymentMethod': paymentMethod,
        'cycleNumber': cycleNumber,
        'avgPerPlantGrams': avgPerPlantGrams,
        'createdAt': Timestamp.fromDate(createdAt),
        'updatedAt': Timestamp.fromDate(updatedAt),
      };

  Harvest copyWith({
    String? id,
    String? userId,
    String? cropType,
    String? cropId,
    String? cropEmoji,
    String? plotName,
    String? plotId,
    DateTime? dateTime,
    double? weightKg,
    int? crates,
    String? quality,
    String? grade,
    String? notes,
    List<String>? photoUrls,
    List<String>? photoPublicIds,
    String? status,
    String? buyerId,
    double? pricePerKg,
    double? totalValue,
    String? paymentStatus,
    String? paymentMethod,
    int? cycleNumber,
    double? avgPerPlantGrams,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      Harvest(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        cropType: cropType ?? this.cropType,
        cropId: cropId ?? this.cropId,
        cropEmoji: cropEmoji ?? this.cropEmoji,
        plotName: plotName ?? this.plotName,
        plotId: plotId ?? this.plotId,
        dateTime: dateTime ?? this.dateTime,
        weightKg: weightKg ?? this.weightKg,
        crates: crates ?? this.crates,
        quality: quality ?? this.quality,
        grade: grade ?? this.grade,
        notes: notes ?? this.notes,
        photoUrls: photoUrls ?? this.photoUrls,
        photoPublicIds: photoPublicIds ?? this.photoPublicIds,
        status: status ?? this.status,
        buyerId: buyerId ?? this.buyerId,
        pricePerKg: pricePerKg ?? this.pricePerKg,
        totalValue: totalValue ?? this.totalValue,
        paymentStatus: paymentStatus ?? this.paymentStatus,
        paymentMethod: paymentMethod ?? this.paymentMethod,
        cycleNumber: cycleNumber ?? this.cycleNumber,
        avgPerPlantGrams: avgPerPlantGrams ?? this.avgPerPlantGrams,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
}

class CropLibraryCrop {
  const CropLibraryCrop({
    required this.id,
    required this.name,
    required this.userId,
    this.emoji = '🌱',
    this.isCustom = false,
  });
  factory CropLibraryCrop.fromMap(String id, Map<String, dynamic> map) =>
      CropLibraryCrop(
        id: id,
        name: map['name'] as String? ?? '',
        emoji: harvestCropEmoji(map['emoji']),
        isCustom: map['isCustom'] == true,
        userId: map['userId'] as String? ?? '',
      );

  final String id;
  final String name;
  final String emoji;
  final bool isCustom;
  final String userId;

  Map<String, dynamic> toMap() => {
        'userId': userId,
        'name': name,
        'emoji': emoji.isEmpty ? '🌱' : emoji,
        'isCustom': isCustom,
      };
}

class GreenhousePlot {
  const GreenhousePlot({
    required this.id,
    required this.userId,
    required this.name,
    required this.cropType,
    required this.plantCount,
  });
  factory GreenhousePlot.fromMap(String id, Map<String, dynamic> map) =>
      GreenhousePlot(
        id: id,
        userId: map['userId'] as String? ?? '',
        name: map['name'] as String? ?? '',
        cropType: map['cropType'] as String? ?? '',
        plantCount: harvestInt(map['plantCount']),
      );

  final String id;
  final String userId;
  final String name;
  final String cropType;
  final int plantCount;

  Map<String, dynamic> toMap() => {
        'userId': userId,
        'name': name,
        'cropType': cropType,
        'plantCount': plantCount,
      };
}

class HarvestBuyer {
  const HarvestBuyer({
    required this.id,
    required this.userId,
    required this.name,
    required this.phone,
    required this.location,
    required this.notes,
    this.contact = '',
    this.crops = const [],
    this.terms = '',
  });
  factory HarvestBuyer.fromMap(String id, Map<String, dynamic> map) =>
      HarvestBuyer(
        id: id,
        userId: map['userId'] as String? ?? '',
        name: map['name'] as String? ?? '',
        phone: map['phone'] as String? ?? '',
        location: map['location'] as String? ?? '',
        notes: map['notes'] as String? ?? '',
        contact: map['contact'] as String? ?? '',
        crops: (map['crops'] as List? ?? [])
            .map((value) => value.toString())
            .toList(),
        terms: map['terms'] as String? ?? '',
      );

  final String id;
  final String userId;
  final String name;
  final String phone;
  final String location;
  final String notes;
  final String contact;
  final List<String> crops;
  final String terms;

  Map<String, dynamic> toMap() => {
        'userId': userId,
        'name': name,
        'phone': phone,
        'location': location,
        'notes': notes,
        'contact': contact,
        'crops': crops,
        'terms': terms,
      };
}

class HarvestSale {
  const HarvestSale({
    required this.id,
    required this.userId,
    required this.harvestId,
    required this.buyerId,
    required this.marketName,
    required this.date,
    required this.weightKg,
    required this.pricePerKg,
    required this.total,
    required this.paymentStatus,
    required this.paymentMethod,
  });
  factory HarvestSale.fromMap(String id, Map<String, dynamic> map) =>
      HarvestSale(
        id: id,
        userId: map['userId'] as String? ?? '',
        harvestId: map['harvestId'] as String? ?? '',
        buyerId: map['buyerId'] as String?,
        marketName: map['marketName'] as String? ?? '',
        date: harvestDate(map['date']),
        weightKg: harvestNumber(map['weightKg']),
        pricePerKg: harvestNumber(map['pricePerKg']),
        total: harvestNumber(map['total']),
        paymentStatus: map['paymentStatus'] as String? ?? 'Pending',
        paymentMethod: map['paymentMethod'] as String? ?? '',
      );

  final String id;
  final String userId;
  final String harvestId;
  final String? buyerId;
  final String marketName;
  final DateTime date;
  final double weightKg;
  final double pricePerKg;
  final double total;
  final String paymentStatus;
  final String paymentMethod;

  Map<String, dynamic> toMap() => {
        'userId': userId,
        'harvestId': harvestId,
        'buyerId': buyerId,
        'marketName': marketName,
        'date': Timestamp.fromDate(date),
        'weightKg': weightKg,
        'pricePerKg': pricePerKg,
        'total': total,
        'paymentStatus': paymentStatus,
        'paymentMethod': paymentMethod,
      };
}

class HarvestChecklistItem {
  const HarvestChecklistItem({
    required this.id,
    required this.userId,
    required this.dateKey,
    required this.harvestId,
    required this.label,
    required this.isDone,
  });
  factory HarvestChecklistItem.fromMap(
    String id,
    Map<String, dynamic> map,
  ) =>
      HarvestChecklistItem(
        id: id,
        userId: map['userId'] as String? ?? '',
        dateKey: map['dateKey'] as String? ?? '',
        harvestId: map['harvestId'] as String?,
        label: map['label'] as String? ?? '',
        isDone: map['isDone'] == true,
      );

  final String id;
  final String userId;
  final String dateKey;
  final String? harvestId;
  final String label;
  final bool isDone;

  Map<String, dynamic> toMap() => {
        'userId': userId,
        'dateKey': dateKey,
        'harvestId': harvestId,
        'label': label,
        'isDone': isDone,
      };
}

class HarvestReminder {
  const HarvestReminder({
    required this.id,
    required this.userId,
    required this.harvestId,
    required this.predictedDate,
    required this.remindAt,
    required this.leadTimeDays,
    required this.enabled,
    required this.cropType,
    required this.plotName,
    this.activityTitle,
    this.activityCategory,
    this.activityStatus,
    this.subjectId,
    this.notes,
  });
  factory HarvestReminder.fromMap(String id, Map<String, dynamic> map) =>
      HarvestReminder(
        id: id,
        userId: map['userId'] as String? ?? '',
        harvestId: map['harvestId'] as String?,
        predictedDate: harvestDate(map['predictedDate']),
        remindAt: harvestDate(map['remindAt']),
        leadTimeDays: harvestInt(map['leadTimeDays'] ?? 1),
        enabled: map['enabled'] != false,
        cropType: map['cropType'] as String? ?? '',
        plotName: map['plotName'] as String? ?? '',
        activityTitle: map['activityTitle'] as String?,
        activityCategory: map['activityCategory'] as String?,
        activityStatus: map['activityStatus'] as String?,
        subjectId: map['subjectId'] as String?,
        notes: map['notes'] as String?,
      );

  final String id;
  final String userId;
  final String? harvestId;
  final DateTime predictedDate;
  final DateTime remindAt;
  final int leadTimeDays;
  final bool enabled;
  final String cropType;
  final String plotName;
  final String? activityTitle,
      activityCategory,
      activityStatus,
      subjectId,
      notes;

  Map<String, dynamic> toMap() => {
        'userId': userId,
        'harvestId': harvestId,
        'predictedDate': Timestamp.fromDate(predictedDate),
        'remindAt': Timestamp.fromDate(remindAt),
        'leadTimeDays': leadTimeDays,
        'enabled': enabled,
        'cropType': cropType,
        'plotName': plotName,
        if (activityTitle != null) 'activityTitle': activityTitle,
        if (activityCategory != null) 'activityCategory': activityCategory,
        if (activityStatus != null) 'activityStatus': activityStatus,
        if (subjectId != null) 'subjectId': subjectId,
        if (notes != null) 'notes': notes,
      };

  HarvestReminder copyWith({
    DateTime? remindAt,
    int? leadTimeDays,
    bool? enabled,
    String? activityStatus,
  }) =>
      HarvestReminder(
        id: id,
        userId: userId,
        harvestId: harvestId,
        predictedDate: predictedDate,
        remindAt: remindAt ?? this.remindAt,
        leadTimeDays: leadTimeDays ?? this.leadTimeDays,
        enabled: enabled ?? this.enabled,
        cropType: cropType,
        plotName: plotName,
        activityTitle: activityTitle,
        activityCategory: activityCategory,
        activityStatus: activityStatus ?? this.activityStatus,
        subjectId: subjectId,
        notes: notes,
      );
}
