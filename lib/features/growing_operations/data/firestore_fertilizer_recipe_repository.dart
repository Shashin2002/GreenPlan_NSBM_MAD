import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../domain/fertilizer_mix_calculation.dart';
import '../domain/fertilizer_recipe.dart';
import '../domain/fertilizer_recipe_repository.dart';

/// Uses only Firestore's own cache/queue, always under the captured owner's path.
class FirestoreFertilizerRecipeRepository implements FertilizerRecipeLibrary {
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
