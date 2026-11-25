import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

typedef FinanceRow = Map<String, dynamic>;

/// Device-local, account-scoped ledger. No cloud synchronization is implied.
class FinanceStore extends ChangeNotifier {
  FinanceStore(this.owner) {
    _instances.putIfAbsent(owner, () => <FinanceStore>{}).add(this);
  }

  static final Map<String, Set<FinanceStore>> _instances = {};

  final String owner;
  List<FinanceRow> buyers = [], sales = [], harvests = [], expenses = [];
  FinanceRow plan = {
    'Structure': 0.0,
    'Irrigation': 0.0,
    'Crop inputs': 0.0,
    'revenue': 0.0,
    'plants': 0,
    'loss': 0.0,
    'health': null,
  };
  bool demo = false;
  final _uuid = const Uuid();
  String get key => 'greenplan.finance.v1.$owner';
  String id() => _uuid.v4();
  Future<void> load() async {
    final raw = (await SharedPreferences.getInstance()).getString(key);
    if (raw != null) {
      final data = jsonDecode(raw) as FinanceRow;
      buyers = _rows(data['buyers']);
      sales = _rows(data['sales']);
      harvests = _rows(data['harvests']);
      expenses = _rows(data['expenses']);
      plan = {...plan, ...Map<String, dynamic>.from(data['plan'] as Map)};
      demo = data['demo'] == true;
    }
    notifyListeners();
  }

  static List<FinanceRow> _rows(dynamic value) => (value as List? ?? [])
      .map((e) => Map<String, dynamic>.from(e as Map))
      .toList();
  Future<void> commit({
    List<FinanceRow>? newBuyers,
    List<FinanceRow>? newSales,
    List<FinanceRow>? newHarvests,
    List<FinanceRow>? newExpenses,
    FinanceRow? newPlan,
    bool? isDemo,
  }) async {
    final data = {
      'buyers': newBuyers ?? buyers,
      'sales': newSales ?? sales,
      'harvests': newHarvests ?? harvests,
      'expenses': newExpenses ?? expenses,
      'plan': newPlan ?? plan,
      'demo': isDemo ?? demo,
    };
    final ok = await (await SharedPreferences.getInstance())
        .setString(key, jsonEncode(data));
    if (!ok) throw StateError('Could not save the ledger on this device.');
    _apply(data);
    for (final store in _instances[owner]?.toList() ?? const <FinanceStore>[]) {
      if (store == this) continue;
      store
        .._apply(data)
        ..notifyListeners();
    }
    notifyListeners();
  }

  void _apply(Map<String, dynamic> data) {
    buyers = _rows(data['buyers']);
    sales = _rows(data['sales']);
    harvests = _rows(data['harvests']);
    expenses = _rows(data['expenses']);
    plan = Map<String, dynamic>.from(data['plan']! as Map);
    demo = data['demo'] == true;
  }

  @override
  void dispose() {
    final instances = _instances[owner];
    instances?.remove(this);
    if (instances?.isEmpty ?? false) _instances.remove(owner);
    super.dispose();
  }

  Future<void> saveBuyer(FinanceRow buyer) => commit(
        newBuyers: [...buyers.where((b) => b['id'] != buyer['id']), buyer],
      );

  static Future<void> syncHarvest({
    required String owner,
    required String id,
    required String crop,
    required double weight,
    required DateTime date,
    String? cropId,
    String? cropEmoji,
  }) async {
    final store = FinanceStore(owner);
    try {
      await store.load();
      await store.commit(
        newHarvests: [
          ...store.harvests.where((row) => row['id'] != id),
          {
            'id': id,
            'crop': crop,
            'cropName': crop,
            if (cropId != null) 'cropId': cropId,
            if (cropEmoji != null) 'cropEmoji': cropEmoji,
            'weight': weight,
            'date': date.toIso8601String(),
          },
        ],
      );
    } finally {
      store.dispose();
    }
  }

  static Future<void> syncBuyer({
    required String owner,
    required String id,
    required String name,
    required String phone,
    required String location,
    required String notes,
    String contact = '',
    List<String> crops = const [],
    String terms = '',
  }) async {
    final store = FinanceStore(owner);
    try {
      await store.load();
      await store.saveBuyer({
        'id': id,
        'name': name,
        'phone': phone,
        'contact': contact,
        'location': location,
        'crops': crops,
        'terms': terms,
        'notes': notes,
      });
    } finally {
      store.dispose();
    }
  }

  static Future<void> syncSale({
    required String owner,
    required String id,
    required String harvestId,
    required String crop,
    required String buyerId,
    required double weight,
    required double rate,
    required DateTime date,
    required String status,
    required String method,
    String? cropId,
    String? cropEmoji,
  }) async {
    final store = FinanceStore(owner);
    try {
      await store.load();
      await store.commit(
        newSales: [
          ...store.sales.where((row) => row['id'] != id),
          {
            'id': id,
            'harvestId': harvestId,
            'crop': crop,
            'cropName': crop,
            if (cropId != null) 'cropId': cropId,
            if (cropEmoji != null) 'cropEmoji': cropEmoji,
            'buyerId': buyerId,
            'weight': weight,
            'rate': rate,
            'date': date.toIso8601String(),
            'status': status,
            'method': method,
            'notes': '',
            'draft': false,
          },
        ],
      );
    } finally {
      store.dispose();
    }
  }

  Future<void> saveSale(FinanceRow sale) async {
    final weight = number(sale['weight']), rate = number(sale['rate']);
    if (!weight.isFinite || weight <= 0 || !rate.isFinite || rate <= 0) {
      throw StateError('Enter a valid positive weight and rate.');
    }
    if (!buyers.any((b) => b['id'] == sale['buyerId'])) {
      throw StateError('Select a saved buyer.');
    }
    final harvest =
        harvests.where((h) => h['id'] == sale['harvestId']).firstOrNull;
    if (harvest == null) throw StateError('Select a harvest entry.');
    if (weight > available(harvest, excluding: sale['id'] as String?)) {
      throw StateError('Weight exceeds the remaining harvest quantity.');
    }
    await commit(
      newSales: [...sales.where((s) => s['id'] != sale['id']), sale],
    );
  }

  double available(FinanceRow harvest, {String? excluding}) =>
      number(harvest['weight']) -
      sales
          .where(
            (s) =>
                s['harvestId'] == harvest['id'] &&
                s['id'] != excluding &&
                s['draft'] != true,
          )
          .fold<double>(0, (sum, s) => sum + number(s['weight']));
  List<FinanceRow> between(DateTime start, DateTime end) => sales.where((s) {
        final date = DateTime.parse(s['date'] as String);
        return s['draft'] != true &&
            !date.isBefore(start) &&
            date.isBefore(end);
      }).toList();
  static double number(dynamic value) => (value as num?)?.toDouble() ?? 0;
  static double amount(FinanceRow row) =>
      number(row['weight']) * number(row['rate']);
  String buyerName(dynamic id) =>
      buyers.where((b) => b['id'] == id).firstOrNull?['name'] as String? ??
      'Unknown buyer';
  Future<void> seedDemo() async {
    if (buyers.isNotEmpty ||
        sales.isNotEmpty ||
        harvests.isNotEmpty ||
        expenses.isNotEmpty ||
        plan.values.any((v) => v is num && v != 0)) {
      throw StateError('Demo data can only be loaded into an empty ledger.');
    }
    final now = DateTime.now();
    final month = DateTime(now.year, now.month);
    final names = ['Tomato', 'Cucumber', 'Bell Pepper'];
    await commit(
      isDemo: true,
      newBuyers: [
        for (var i = 0; i < 3; i++)
          {
            'id': 'demo-b$i',
            'name': ['Kandy Market', 'Local Hotel', 'Neighbors'][i],
            'phone': '0779876543',
            'contact': '',
            'location': 'Kandy',
            'crops': [names[i]],
            'terms': 'Cash on delivery',
            'notes': '',
          },
      ],
      newHarvests: [
        for (var i = 0; i < 3; i++)
          {
            'id': 'demo-h$i',
            'crop': names[i],
            'weight': [126.0, 42.0, 18.0][i],
            'date': month.toIso8601String(),
          },
      ],
      newSales: [
        for (var i = 0; i < 12; i++)
          {
            'id': 'demo-s$i',
            'harvestId': 'demo-h${i % 3}',
            'crop': names[i % 3],
            'buyerId': 'demo-b${i % 3}',
            'weight': i % 3 == 0 ? 18.0 : 4.0,
            'rate': i % 3 == 0 ? 670.0 : 500.0,
            'date': month
                .add(Duration(days: (i * 2).clamp(0, now.day - 1)))
                .toIso8601String(),
            'status': i == 11 ? 'Pending' : 'Paid now',
            'method': 'Cash',
            'notes': '',
            'draft': false,
          },
      ],
      newExpenses: [
        {
          'id': 'demo-e',
          'category': 'Crop inputs',
          'description': 'Fertilizer purchase',
          'amount': 8500.0,
          'date': month
              .add(Duration(days: 2.clamp(0, now.day - 1)))
              .toIso8601String(),
        }
      ],
      newPlan: {
        'Structure': 126000.0,
        'Irrigation': 28000.0,
        'Crop inputs': 32000.0,
        'revenue': 322000.0,
        'plants': 408,
        'loss': 4.2,
        'health': 8.4,
      },
    );
  }
}
