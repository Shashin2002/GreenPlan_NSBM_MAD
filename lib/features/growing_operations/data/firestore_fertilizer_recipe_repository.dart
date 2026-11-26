import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../domain/custom_fertilizer.dart';
import '../domain/fertilizer_mix_calculation.dart';
import '../domain/fertilizer_recipe.dart';
import '../domain/fertilizer_recipe_repository.dart';

/// Uses only Firestore's own cache/queue, always under the captured owner's path.
class FirestoreFertilizerRecipeRepository
    implements FertilizerRecipeLibrary, CustomFertilizerLibrary {
  FirestoreFertilizerRecipeRepository({
    required this.ownerUid,
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  // UI status for SDK futures only; not another cache or synchronization queue.
  final _deletions = <String, _RecipeDeletion>{};
  final _deletionChanges = StreamController<void>.broadcast(sync: true);
  @override
  final String ownerUid;
  @override
  bool get isCurrentOwner => _auth.currentUser?.uid == ownerUid;
  @override
  Stream<String?> get authChanges => _auth.authStateChanges().map((user) {
        if (user?.uid != ownerUid && _deletions.isNotEmpty) {
          _deletions.clear();
          _deletionChanges.add(null);
        }
        return user?.uid;
      }).distinct();

  CollectionReference<Map<String, dynamic>> get _collection => _firestore
      .collection('users')
      .doc(ownerUid)
      .collection('fertilizer_recipes');

  CollectionReference<Map<String, dynamic>> get _customCollection => _firestore
      .collection('users')
      .doc(ownerUid)
      .collection('custom_fertilizers');

  void _validateCustom(CustomFertilizer f) {
    _checkOwner();
    if (f.name.trim().isEmpty ||
        !f.mixingRateGramsPerLitre.isFinite ||
        f.mixingRateGramsPerLitre <
            FertilizerMixCalculation.minimumConcentrationGramsPerLitre ||
        f.mixingRateGramsPerLitre >
            FertilizerMixCalculation.maximumConcentrationGramsPerLitre) {
      throw ArgumentError('Enter a name and a rate from 0.5 to 4 g/L.');
    }
    if (f.id.isEmpty || f.id.contains('/') || f.id == '.' || f.id == '..') {
      throw ArgumentError.value(f.id, 'fertilizerId');
    }
  }

  @override
  Stream<List<CustomFertilizer>> watchCustomFertilizers() {
    _checkOwner();
    return _customCollection.orderBy('name').snapshots().map((snapshot) {
      _checkOwner();
      return snapshot.docs
          .map((doc) => _decodeCustom(doc.id, doc.data()))
          .toList();
    });
  }

  static Map<String, dynamic> _encodeCustom(CustomFertilizer f) => {
        'name': f.name.trim(),
        'normalizedName': f.normalizedName,
        'description': f.description.trim(),
        'npkComposition': f.npkComposition.trim(),
        'form': f.form.trim(),
        'mixingRateGramsPerLitre': f.mixingRateGramsPerLitre,
        'updatedAt': FieldValue.serverTimestamp(),
      };

  static CustomFertilizer _decodeCustom(String id, Map<String, dynamic> data) =>
      CustomFertilizer(
        id: id,
        name: data['name'] as String,
        description: data['description'] as String? ?? '',
        npkComposition: data['npkComposition'] as String? ?? '',
        form: data['form'] as String? ?? '',
        mixingRateGramsPerLitre:
            (data['mixingRateGramsPerLitre'] as num).toDouble(),
      );

  Future<void> _ensureUniqueName(CustomFertilizer f) async {
    if (FertilizerProduct.values.any(
      (product) => product.displayName.trim().toLowerCase() == f.normalizedName,
    )) {
      throw StateError('A built-in fertilizer already uses this name.');
    }
    final matches = await _customCollection
        .where('normalizedName', isEqualTo: f.normalizedName)
        .get();
    if (matches.docs.any((doc) => doc.id != f.id)) {
      throw StateError('A fertilizer with this name already exists.');
    }
  }

  @override
  Future<CustomFertilizer> createCustomFertilizer(CustomFertilizer f) async {
    _checkOwner();
    if (f.name.trim().isEmpty ||
        !f.mixingRateGramsPerLitre.isFinite ||
        f.mixingRateGramsPerLitre <
            FertilizerMixCalculation.minimumConcentrationGramsPerLitre ||
        f.mixingRateGramsPerLitre >
            FertilizerMixCalculation.maximumConcentrationGramsPerLitre) {
      throw ArgumentError('Enter a name and a rate from 0.5 to 4 g/L.');
    }
    final id = _customCollection.doc().id;
    final created = CustomFertilizer(
      id: id,
      name: f.name,
      description: f.description,
      npkComposition: f.npkComposition,
      form: f.form,
      mixingRateGramsPerLitre: f.mixingRateGramsPerLitre,
    );
    await _ensureUniqueName(created);
    _checkOwner();
    await _customCollection.doc(id).set(
      {..._encodeCustom(created), 'createdAt': FieldValue.serverTimestamp()},
    );
    _checkOwner();
    return created;
  }

  @override
  Future<void> updateCustomFertilizer(CustomFertilizer f) async {
    _validateCustom(f);
    await _ensureUniqueName(f);
    _checkOwner();
    await _customCollection.doc(f.id).update(_encodeCustom(f));
    _checkOwner();
  }

  @override
  Future<void> deleteCustomFertilizer(String id) async {
    _checkOwner();
    if (id.isEmpty || id.contains('/') || id == '.' || id == '..') {
      throw ArgumentError.value(id, 'fertilizerId');
    }
    await _customCollection.doc(id).delete();
    _checkOwner();
  }

  void _checkOwner() {
    if (!isCurrentOwner) throw StateError('The signed-in account has changed.');
  }

  @override
  Future<void> save(FertilizerRecipe recipe) async {
    _checkOwner();
    // Validate before issuing a write; calculated results are never persisted.
    FertilizerMixCalculation.calculate(recipe.parameters);
    await _collection.doc(recipe.id).set(encode(recipe));
    _checkOwner();
  }

  @override
  Future<void> delete(FertilizerRecipe recipe) {
    _checkOwner();
    if (recipe.id.isEmpty ||
        recipe.id.contains('/') ||
        recipe.id == '.' ||
        recipe.id == '..') {
      throw ArgumentError.value(recipe.id, 'recipeId');
    }
    final existing = _deletions[recipe.id];
    if (existing?.state == FertilizerRecipeDeletionState.pending) {
      return existing!.completion!;
    }
    final operation = _RecipeDeletion(recipe);
    _deletions[recipe.id] = operation;
    operation.completion = _deleteFromCloud(operation);
    _deletionChanges.add(null);
    return operation.completion!;
  }

  Future<void> _deleteFromCloud(_RecipeDeletion operation) async {
    try {
      await _collection.doc(operation.recipe.id).delete();
      _checkOwner();
      if (identical(_deletions[operation.recipe.id], operation)) {
        _deletions.remove(operation.recipe.id);
      }
    } on Object {
      if (isCurrentOwner &&
          identical(_deletions[operation.recipe.id], operation)) {
        operation.state = FertilizerRecipeDeletionState.failed;
      } else if (identical(_deletions[operation.recipe.id], operation)) {
        _deletions.remove(operation.recipe.id);
      }
      rethrow;
    } finally {
      _deletionChanges.add(null);
    }
  }

  static Map<String, dynamic> encode(FertilizerRecipe recipe) => {
        'product': recipe.product.name,
        'plantCount': recipe.parameters.plantCount,
        'waterPerPlantMl': recipe.parameters.waterPerPlantMl,
        'concentrationGramsPerLitre':
            recipe.parameters.concentrationGramsPerLitre,
        'tankCapacityLitres': recipe.parameters.tankCapacityLitres,
        'savedAt': FieldValue.serverTimestamp(),
        if (recipe.customFertilizer case final f?) ...{
          'customFertilizerId': f.id,
          'customFertilizerName': f.name,
          'customFertilizerDescription': f.description,
          'customFertilizerNpkComposition': f.npkComposition,
          'customFertilizerForm': f.form,
          'customFertilizerMixingRateGramsPerLitre': f.mixingRateGramsPerLitre,
        },
      };

  static FertilizerRecipe decode(
    String id,
    Map<String, dynamic> data, {
    bool hasPendingWrites = false,
  }) {
    final parameters = FertilizerMixParameters(
      plantCount: data['plantCount'] as int,
      waterPerPlantMl: (data['waterPerPlantMl'] as num).toDouble(),
      concentrationGramsPerLitre:
          (data['concentrationGramsPerLitre'] as num).toDouble(),
      tankCapacityLitres: (data['tankCapacityLitres'] as num).toDouble(),
    );
    final timestamp = data['savedAt'];
    if (timestamp is! Timestamp && !hasPendingWrites) {
      throw const FormatException('Recipe has no saved timestamp.');
    }
    return FertilizerRecipe(
      id: id,
      product: FertilizerProduct.values.byName(data['product'] as String),
      parameters: parameters,
      calculation: FertilizerMixCalculation.calculate(parameters),
      savedAt: timestamp is Timestamp ? timestamp.toDate() : DateTime(1970),
      hasPendingWrites: hasPendingWrites,
      customFertilizer: data['customFertilizerId'] == null
          ? null
          : CustomFertilizer(
              id: data['customFertilizerId'] as String,
              name: data['customFertilizerName'] as String,
              description: data['customFertilizerDescription'] as String? ?? '',
              npkComposition:
                  data['customFertilizerNpkComposition'] as String? ?? '',
              form: data['customFertilizerForm'] as String? ?? '',
              mixingRateGramsPerLitre:
                  (data['customFertilizerMixingRateGramsPerLitre'] as num?)
                          ?.toDouble() ??
                      parameters.concentrationGramsPerLitre,
            ),
    );
  }

  @override
  Stream<FertilizerRecipeListing> watch() {
    _checkOwner();
    return Stream<FertilizerRecipeListing>.multi((controller) {
      QuerySnapshot<Map<String, dynamic>>? latest;
      void emit() {
        if (latest == null) return;
        try {
          _checkOwner();
          final snapshot = latest!;
          final recipes = {
            for (final doc in snapshot.docs)
              doc.id: decode(
                doc.id,
                doc.data(),
                hasPendingWrites: doc.metadata.hasPendingWrites,
              ),
          };
          // Keep pending/failed cards visible through optimistic removal and
          // rejection rollback, including after the user reopens this view.
          for (final operation in _deletions.values) {
            recipes.putIfAbsent(operation.recipe.id, () => operation.recipe);
          }
          controller.add(
            FertilizerRecipeListing(
              isFromCache: snapshot.metadata.isFromCache,
              recipes: recipes.values.toList(growable: false)
                ..sort((a, b) => b.savedAt.compareTo(a.savedAt)),
              deletions: Map.unmodifiable({
                for (final entry in _deletions.entries)
                  entry.key: entry.value.state,
              }),
            ),
          );
        } on Object catch (error, stack) {
          controller.addError(error, stack);
        }
      }

      final query = _collection
          .orderBy('savedAt', descending: true)
          .snapshots(includeMetadataChanges: true)
          .listen(
        (snapshot) {
          latest = snapshot;
          emit();
        },
        onError: controller.addError,
        onDone: controller.close,
      );
      final changes = _deletionChanges.stream.listen((_) => emit());
      controller.onCancel = () async {
        await query.cancel();
        await changes.cancel();
      };
    });
  }
}

class _RecipeDeletion {
  _RecipeDeletion(this.recipe);
  final FertilizerRecipe recipe;
  FertilizerRecipeDeletionState state = FertilizerRecipeDeletionState.pending;
  Future<void>? completion;
}
