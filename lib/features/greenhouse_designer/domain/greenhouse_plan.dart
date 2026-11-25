import 'dart:convert';

enum GreenhouseClimateZone {
  tropical,
  highland,
  dryZone;

  String get label => switch (this) {
        GreenhouseClimateZone.tropical => 'Tropical',
        GreenhouseClimateZone.highland => 'Highland',
        GreenhouseClimateZone.dryZone => 'Dry zone',
      };

  static GreenhouseClimateZone? parse(Object? value) {
    for (final zone in values) {
      if (zone.name == value) return zone;
    }
    return null;
  }
}

enum GreenhouseWaterSource {
  well,
  rainwater,
  municipal,
  other;

  String get label => switch (this) {
        GreenhouseWaterSource.well => 'Well',
        GreenhouseWaterSource.rainwater => 'Rainwater',
        GreenhouseWaterSource.municipal => 'Municipal',
        GreenhouseWaterSource.other => 'Other',
      };

  static GreenhouseWaterSource? parse(Object? value) {
    for (final source in values) {
      if (source.name == value) return source;
    }
    return null;
  }
}

enum GreenhouseOrientation {
  northSouth,
  eastWest;

  String get label => switch (this) {
        GreenhouseOrientation.northSouth => 'North-South',
        GreenhouseOrientation.eastWest => 'East-West',
      };

  static GreenhouseOrientation? parse(Object? value) {
    for (final orientation in values) {
      if (orientation.name == value) return orientation;
    }
    return null;
  }
}

enum GreenhouseIrrigationMethod {
  drip,
  sprinkler,
  manual;

  String get label => switch (this) {
        GreenhouseIrrigationMethod.drip => 'Drip irrigation',
        GreenhouseIrrigationMethod.sprinkler => 'Sprinkler',
        GreenhouseIrrigationMethod.manual => 'Manual watering',
      };

  static GreenhouseIrrigationMethod? parse(Object? value) {
    for (final method in values) {
      if (method.name == value) return method;
    }
    return null;
  }
}

/// Lifecycle describes the planning record, independently of an active crop.
/// Older records have no lifecycle field are treated as [draft] because their
/// historical finalization state is unknown.
enum GreenhousePlanLifecycle {
  draft,
  completed;

  static GreenhousePlanLifecycle parse(Object? value) {
    for (final lifecycle in values) {
      if (lifecycle.name == value) return lifecycle;
    }
    return GreenhousePlanLifecycle.draft;
  }
}

class GreenhouseFarmLocation {
  const GreenhouseFarmLocation({
    required this.latitude,
    required this.longitude,
    required this.climateZone,
    required this.waterSource,
  });

  final double latitude;
  final double longitude;
  final GreenhouseClimateZone climateZone;
  final GreenhouseWaterSource waterSource;

  Map<String, Object> toJson() => {
        'latitude': latitude,
        'longitude': longitude,
        'climateZone': climateZone.name,
        'waterSource': waterSource.name,
      };

  static GreenhouseFarmLocation? fromJson(Object? value) {
    if (value is! Map) return null;
    final latitude = _asDouble(value['latitude']);
    final longitude = _asDouble(value['longitude']);
    final climateZone = GreenhouseClimateZone.parse(value['climateZone']);
    final waterSource = GreenhouseWaterSource.parse(value['waterSource']);
    if (latitude == null ||
        longitude == null ||
        climateZone == null ||
        waterSource == null) {
      return null;
    }
    return GreenhouseFarmLocation(
      latitude: latitude,
      longitude: longitude,
      climateZone: climateZone,
      waterSource: waterSource,
    );
  }
}

class GreenhouseCropCycle {
  const GreenhouseCropCycle({
    required this.name,
    required this.plantedAt,
    required this.durationDays,
    this.endedAt,
  });

  final String name;
  final DateTime plantedAt;
  final int durationDays;
  final DateTime? endedAt;

  DateTime get expectedHarvestAt => plantedAt.add(Duration(days: durationDays));

  Map<String, Object?> toJson() => {
        'name': name,
        'plantedAt': plantedAt.toIso8601String(),
        'durationDays': durationDays,
        if (endedAt != null) 'endedAt': endedAt!.toIso8601String(),
      };

  static GreenhouseCropCycle? fromJson(Object? value) {
    if (value is! Map) return null;
    final name = value['name'];
    final plantedAt = DateTime.tryParse('${value['plantedAt'] ?? ''}');
    final durationDays = _asInt(value['durationDays']);
    final endedAt = value['endedAt'] == null
        ? null
        : DateTime.tryParse('${value['endedAt']}');
    if (name is! String ||
        name.trim().isEmpty ||
        plantedAt == null ||
        durationDays == null ||
        durationDays <= 0 ||
        (value['endedAt'] != null && endedAt == null)) {
      return null;
    }
    return GreenhouseCropCycle(
      name: name,
      plantedAt: plantedAt,
      durationDays: durationDays,
      endedAt: endedAt,
    );
  }

  GreenhouseCropCycle copyWith({DateTime? endedAt}) => GreenhouseCropCycle(
        name: name,
        plantedAt: plantedAt,
        durationDays: durationDays,
        endedAt: endedAt ?? this.endedAt,
      );
}

class GreenhouseLayout {
  const GreenhouseLayout({
    required this.rows,
    required this.columns,
    required this.tiers,
    required this.plantSpacingMeters,
    required this.rowSpacingMeters,
  });

  final int rows;
  final int columns;
  final int tiers;
  final double plantSpacingMeters;
  final double rowSpacingMeters;

  int get plantCount => rows * columns * tiers;

  Map<String, Object> toJson() => {
        'rows': rows,
        'columns': columns,
        'tiers': tiers,
        'plantSpacingMeters': plantSpacingMeters,
        'rowSpacingMeters': rowSpacingMeters,
      };

  static GreenhouseLayout? fromJson(Object? value) {
    if (value is! Map) return null;
    final rows = _asInt(value['rows']);
    final columns = _asInt(value['columns']);
    final tiers = _asInt(value['tiers']);
    final plantSpacingMeters = _asDouble(value['plantSpacingMeters']);
    final rowSpacingMeters = _asDouble(value['rowSpacingMeters']);
    if (rows == null ||
        columns == null ||
        tiers == null ||
        plantSpacingMeters == null ||
        rowSpacingMeters == null) {
      return null;
    }
    final layout = GreenhouseLayout(
      rows: rows,
      columns: columns,
      tiers: tiers,
      plantSpacingMeters: plantSpacingMeters,
      rowSpacingMeters: rowSpacingMeters,
    );
    return GreenhousePlanValidator.validateLayout(layout) == null
        ? layout
        : null;
  }
}

class GreenhousePlanMaterial {
  const GreenhousePlanMaterial({
    required this.id,
    required this.name,
    required this.specification,
    required this.quantity,
    required this.unit,
    required this.selected,
  });

  final String id;
  final String name;
  final String specification;
  final double quantity;
  final String unit;
  final bool selected;

  GreenhousePlanMaterial copyWith({double? quantity, bool? selected}) =>
      GreenhousePlanMaterial(
        id: id,
        name: name,
        specification: specification,
        quantity: quantity ?? this.quantity,
        unit: unit,
        selected: selected ?? this.selected,
      );

  Map<String, Object> toJson() => {
        'id': id,
        'name': name,
        'specification': specification,
        'quantity': quantity,
        'unit': unit,
        'selected': selected,
      };

  static GreenhousePlanMaterial? fromJson(Object? value) {
    if (value is! Map) return null;
    final id = value['id'];
    final name = value['name'];
    final specification = value['specification'];
    final quantity = _asDouble(value['quantity']);
    final unit = value['unit'];
    final selected = value['selected'];
    if (id is! String ||
        name is! String ||
        specification is! String ||
        quantity == null ||
        quantity < 0 ||
        unit is! String ||
        selected is! bool) {
      return null;
    }
    return GreenhousePlanMaterial(
      id: id,
      name: name,
      specification: specification,
      quantity: quantity,
      unit: unit,
      selected: selected,
    );
  }
}

class GreenhouseActivity {
  const GreenhouseActivity({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.occurredAt,
    this.quantity,
    this.unit,
  });

  final String id;
  final String type;
  final String title;
  final String description;
  final DateTime occurredAt;
  final double? quantity;
  final String? unit;

  Map<String, Object?> toJson() => {
        'id': id,
        'type': type,
        'title': title,
        'description': description,
        'occurredAt': occurredAt.toIso8601String(),
        if (quantity != null) 'quantity': quantity,
        if (unit != null) 'unit': unit,
      };

  static GreenhouseActivity? fromJson(Object? value) {
    if (value is! Map) return null;
    final id = value['id'];
    final type = value['type'];
    final title = value['title'];
    final description = value['description'];
    final occurredAt = DateTime.tryParse('${value['occurredAt'] ?? ''}');
    final quantity =
        value['quantity'] == null ? null : _asDouble(value['quantity']);
    final unit = value['unit'];
    if (id is! String ||
        type is! String ||
        title is! String ||
        description is! String ||
        occurredAt == null ||
        (value['quantity'] != null && quantity == null) ||
        (unit != null && unit is! String)) {
      return null;
    }
    return GreenhouseActivity(
      id: id,
      type: type,
      title: title,
      description: description,
      occurredAt: occurredAt,
      quantity: quantity,
      unit: unit as String?,
    );
  }
}

class GreenhousePlan {
  const GreenhousePlan({
    required this.id,
    required this.ownerUid,
    required this.name,
    required this.lengthMeters,
    required this.widthMeters,
    required this.heightMeters,
    required this.budgetLkr,
    required this.orientation,
    required this.irrigationMethod,
    required this.layout,
    required this.location,
    required this.createdAt,
    required this.updatedAt,
    this.activeCrop,
    this.cropHistory = const [],
    this.materials = const [],
    this.activities = const [],
    this.landPhotoReference,
    this.landPhotoPreviewBase64,
    this.aisleWidthMeters = 0,
    this.growingSystem = 'Pots / Grow Bags',
    this.templateId,
    this.lifecycle = GreenhousePlanLifecycle.draft,
  });

  final String id;
  final String ownerUid;
  final String name;
  final double lengthMeters;
  final double widthMeters;
  final double heightMeters;
  final double budgetLkr;
  final GreenhouseOrientation orientation;
  final GreenhouseIrrigationMethod irrigationMethod;
  final GreenhouseLayout layout;
  final GreenhouseFarmLocation location;
  final DateTime createdAt;
  final DateTime updatedAt;
  final GreenhouseCropCycle? activeCrop;
  final List<GreenhouseCropCycle> cropHistory;
  final List<GreenhousePlanMaterial> materials;
  final List<GreenhouseActivity> activities;
  final String? landPhotoReference;
  final String? landPhotoPreviewBase64;
  final double aisleWidthMeters;
  final String growingSystem;
  final String? templateId;
  final GreenhousePlanLifecycle lifecycle;

  double get areaSquareMeters => lengthMeters * widthMeters;

  Map<String, Object?> toJson({bool includeLocalPhotoPreview = false}) => {
        'id': id,
        'ownerUid': ownerUid,
        'name': name,
        'lengthMeters': lengthMeters,
        'widthMeters': widthMeters,
        'heightMeters': heightMeters,
        'budgetLkr': budgetLkr,
        'orientation': orientation.name,
        'irrigationMethod': irrigationMethod.name,
        'layout': layout.toJson(),
        'location': location.toJson(),
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        if (activeCrop != null) 'activeCrop': activeCrop!.toJson(),
        'cropHistory': cropHistory.map((crop) => crop.toJson()).toList(),
        'materials': materials.map((material) => material.toJson()).toList(),
        'activities': activities.map((activity) => activity.toJson()).toList(),
        'aisleWidthMeters': aisleWidthMeters,
        'growingSystem': growingSystem,
        'lifecycle': lifecycle.name,
        if (templateId != null) 'templateId': templateId,
        if (landPhotoReference != null)
          'landPhotoReference': landPhotoReference,
        if (includeLocalPhotoPreview && landPhotoPreviewBase64 != null)
          'landPhotoPreviewBase64': landPhotoPreviewBase64,
      };

  String toJsonString({bool includeLocalPhotoPreview = false}) =>
      jsonEncode(toJson(includeLocalPhotoPreview: includeLocalPhotoPreview));

  static GreenhousePlan? fromJson(Object? value) {
    if (value is String) {
      try {
        return fromJson(jsonDecode(value));
      } on FormatException {
        return null;
      }
    }
    if (value is! Map) return null;
    final id = value['id'];
    final ownerUid = value['ownerUid'];
    final name = value['name'];
    final lengthMeters = _asDouble(value['lengthMeters']);
    final widthMeters = _asDouble(value['widthMeters']);
    final heightMeters = _asDouble(value['heightMeters']);
    final budgetLkr = _asDouble(value['budgetLkr']);
    final orientation = GreenhouseOrientation.parse(value['orientation']);
    final irrigationMethod =
        GreenhouseIrrigationMethod.parse(value['irrigationMethod']);
    final layout = GreenhouseLayout.fromJson(value['layout']);
    final location = GreenhouseFarmLocation.fromJson(value['location']);
    final createdAt = DateTime.tryParse('${value['createdAt'] ?? ''}');
    final updatedAt = DateTime.tryParse('${value['updatedAt'] ?? ''}');
    final activeCrop = value['activeCrop'] == null
        ? null
        : GreenhouseCropCycle.fromJson(value['activeCrop']);
    final cropHistory =
        _parseList(value['cropHistory'], GreenhouseCropCycle.fromJson);
    final materials =
        _parseList(value['materials'], GreenhousePlanMaterial.fromJson);
    final activities =
        _parseList(value['activities'], GreenhouseActivity.fromJson);
    final landPhotoReference = value['landPhotoReference'];
    final preview = value['landPhotoPreviewBase64'];
    final aisleWidthMeters = value['aisleWidthMeters'] == null
        ? 0.0
        : _asDouble(value['aisleWidthMeters']);
    final growingSystem = value['growingSystem'] ?? 'Pots / Grow Bags';
    final templateId = value['templateId'];
    final lifecycle = GreenhousePlanLifecycle.parse(value['lifecycle']);
    if (id is! String ||
        ownerUid is! String ||
        ownerUid.isEmpty ||
        name is! String ||
        name.trim().isEmpty ||
        lengthMeters == null ||
        widthMeters == null ||
        heightMeters == null ||
        budgetLkr == null ||
        orientation == null ||
        irrigationMethod == null ||
        layout == null ||
        location == null ||
        createdAt == null ||
        updatedAt == null ||
        (value['activeCrop'] != null && activeCrop == null) ||
        cropHistory == null ||
        materials == null ||
        activities == null ||
        (landPhotoReference != null && landPhotoReference is! String) ||
        (preview != null && preview is! String) ||
        aisleWidthMeters == null ||
        aisleWidthMeters < 0 ||
        growingSystem is! String ||
        growingSystem.trim().isEmpty ||
        (templateId != null && templateId is! String)) {
      return null;
    }
    final plan = GreenhousePlan(
      id: id,
      ownerUid: ownerUid,
      name: name,
      lengthMeters: lengthMeters,
      widthMeters: widthMeters,
      heightMeters: heightMeters,
      budgetLkr: budgetLkr,
      orientation: orientation,
      irrigationMethod: irrigationMethod,
      layout: layout,
      location: location,
      createdAt: createdAt,
      updatedAt: updatedAt,
      activeCrop: activeCrop,
      cropHistory: cropHistory,
      materials: materials,
      activities: activities,
      landPhotoReference: landPhotoReference as String?,
      landPhotoPreviewBase64: preview as String?,
      aisleWidthMeters: aisleWidthMeters,
      growingSystem: growingSystem,
      templateId: templateId as String?,
      lifecycle: lifecycle,
    );
    return GreenhousePlanValidator.validatePlan(plan) == null ? plan : null;
  }

  GreenhousePlan copyWith({
    String? name,
    double? lengthMeters,
    double? widthMeters,
    double? heightMeters,
    double? budgetLkr,
    GreenhouseOrientation? orientation,
    GreenhouseIrrigationMethod? irrigationMethod,
    GreenhouseLayout? layout,
    GreenhouseFarmLocation? location,
    DateTime? updatedAt,
    GreenhouseCropCycle? activeCrop,
    bool clearActiveCrop = false,
    List<GreenhouseCropCycle>? cropHistory,
    List<GreenhousePlanMaterial>? materials,
    List<GreenhouseActivity>? activities,
    String? landPhotoReference,
    String? landPhotoPreviewBase64,
    double? aisleWidthMeters,
    String? growingSystem,
    String? templateId,
    GreenhousePlanLifecycle? lifecycle,
  }) =>
      GreenhousePlan(
        id: id,
        ownerUid: ownerUid,
        name: name ?? this.name,
        lengthMeters: lengthMeters ?? this.lengthMeters,
        widthMeters: widthMeters ?? this.widthMeters,
        heightMeters: heightMeters ?? this.heightMeters,
        budgetLkr: budgetLkr ?? this.budgetLkr,
        orientation: orientation ?? this.orientation,
        irrigationMethod: irrigationMethod ?? this.irrigationMethod,
        layout: layout ?? this.layout,
        location: location ?? this.location,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        activeCrop: clearActiveCrop ? null : activeCrop ?? this.activeCrop,
        cropHistory: cropHistory ?? this.cropHistory,
        materials: materials ?? this.materials,
        activities: activities ?? this.activities,
        landPhotoReference: landPhotoReference ?? this.landPhotoReference,
        landPhotoPreviewBase64:
            landPhotoPreviewBase64 ?? this.landPhotoPreviewBase64,
        aisleWidthMeters: aisleWidthMeters ?? this.aisleWidthMeters,
        growingSystem: growingSystem ?? this.growingSystem,
        templateId: templateId ?? this.templateId,
        lifecycle: lifecycle ?? this.lifecycle,
      );
}

class GreenhousePlanValidator {
  static String? validateDimensions({
    required double lengthMeters,
    required double widthMeters,
    required double heightMeters,
    required double budgetThousandsLkr,
  }) {
    if (!_isInRange(lengthMeters, 1, 1000) ||
        !_isInRange(widthMeters, 1, 1000) ||
        !_isInRange(heightMeters, 1, 100)) {
      return 'Enter positive greenhouse dimensions within supported limits.';
    }
    if (!_isInRange(budgetThousandsLkr, 0, 1000000000)) {
      return 'Enter a valid budget in thousands of LKR.';
    }
    return null;
  }

  static String? validateCoordinates(double latitude, double longitude) {
    if (!latitude.isFinite ||
        !longitude.isFinite ||
        latitude < -90 ||
        latitude > 90 ||
        longitude < -180 ||
        longitude > 180) {
      return 'Enter valid latitude and longitude coordinates.';
    }
    return null;
  }

  static String? validateLayout(GreenhouseLayout layout) {
    if (layout.rows < 1 ||
        layout.columns < 1 ||
        layout.tiers < 1 ||
        layout.rows > 1000 ||
        layout.columns > 1000 ||
        layout.tiers > 20 ||
        layout.plantCount > 100000 ||
        !_isInRange(layout.plantSpacingMeters, 0.01, 20) ||
        !_isInRange(layout.rowSpacingMeters, 0.01, 20)) {
      return 'Keep layout counts and spacing within supported limits.';
    }
    return null;
  }

  static String? validatePlan(GreenhousePlan plan) {
    final dimensions = validateDimensions(
      lengthMeters: plan.lengthMeters,
      widthMeters: plan.widthMeters,
      heightMeters: plan.heightMeters,
      budgetThousandsLkr: plan.budgetLkr / 1000,
    );
    if (dimensions != null) return dimensions;
    if (!plan.aisleWidthMeters.isFinite ||
        plan.aisleWidthMeters < 0 ||
        plan.aisleWidthMeters >= plan.widthMeters) {
      return 'Enter an aisle width smaller than the greenhouse width.';
    }
    final coordinates = validateCoordinates(
      plan.location.latitude,
      plan.location.longitude,
    );
    if (coordinates != null) return coordinates;
    return validateLayout(plan.layout);
  }

  static bool _isInRange(double value, double minimum, double maximum) =>
      value.isFinite && value >= minimum && value <= maximum;
}

double? _asDouble(Object? value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value);
  return null;
}

int? _asInt(Object? value) {
  if (value is int) return value;
  if (value is num && value.isFinite && value == value.roundToDouble()) {
    return value.toInt();
  }
  if (value is String) return int.tryParse(value);
  return null;
}

List<T>? _parseList<T>(Object? value, T? Function(Object?) parseItem) {
  if (value == null) return const [];
  if (value is! List) return null;
  final result = <T>[];
  for (final item in value) {
    final parsed = parseItem(item);
    if (parsed == null) return null;
    result.add(parsed);
  }
  return result;
}
