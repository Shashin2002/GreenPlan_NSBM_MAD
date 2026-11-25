import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_gebere/features/growing_operations/data/firestore_fertilizer_recipe_repository.dart';
import 'package:smart_gebere/features/growing_operations/domain/fertilizer_mix_calculation.dart';
import 'package:smart_gebere/features/growing_operations/domain/fertilizer_recipe.dart';
import 'package:smart_gebere/features/growing_operations/domain/fertilizer_recipe_repository.dart';

class _Auth extends Mock implements FirebaseAuth {}

class _Firestore extends Mock implements FirebaseFirestore {}

// Control SDK acknowledgement timing; query snapshots use FakeFirestore.
// ignore: subtype_of_sealed_class
class _Collection extends Mock
    implements CollectionReference<Map<String, dynamic>> {}

// ignore: subtype_of_sealed_class
class _Document extends Mock
    implements DocumentReference<Map<String, dynamic>> {}

class _User extends Mock implements User {}

void main() {
  const inputs = FertilizerMixParameters(
    plantCount: 288,
    waterPerPlantMl: 250,
    concentrationGramsPerLitre: 2,
    tankCapacityLitres: 100,
  );
  FertilizerRecipe recipe(String id) => FertilizerRecipe(
        id: id,
        product: FertilizerProduct.calciumNitrate,
        parameters: inputs,
        calculation: FertilizerMixCalculation.calculate(inputs),
        savedAt: DateTime(2026),
      );

  test('stores only approved fields and recomputes after repository recreation',
      () async {
    final db = FakeFirebaseFirestore();
    final auth = _Auth();
    final user = _User();
    when(() => user.uid).thenReturn('alice');
    when(() => auth.currentUser).thenReturn(user);
    final repository = FirestoreFertilizerRecipeRepository(
      ownerUid: 'alice',
      firestore: db,
      auth: auth,
    );
    await repository.save(recipe('one'));
    final document = await db.doc('users/alice/fertilizer_recipes/one').get();
    expect(
      document.data()!.keys,
      unorderedEquals([
        'product',
        'plantCount',
        'waterPerPlantMl',
        'concentrationGramsPerLitre',
        'tankCapacityLitres',
        'savedAt',
      ]),
    );
    final restarted = FirestoreFertilizerRecipeRepository(
      ownerUid: 'alice',
      firestore: db,
      auth: auth,
    );
    final loaded = (await restarted.watch().first).recipes.single;
    expect(loaded.product, FertilizerProduct.calciumNitrate);
    expect(loaded.parameters.plantCount, 288);
    expect(loaded.parameters.waterPerPlantMl, 250);
    expect(loaded.parameters.tankCapacityLitres, 100);
    expect(loaded.calculation.waterLitres, 72);
    expect(loaded.calculation.fertilizerGrams, 144);
  });

  test('UID-scoped paths and stale repository rejects after switch or logout',
      () async {
    final db = FakeFirebaseFirestore();
    final auth = _Auth();
    final alice = _User();
    final bob = _User();
    when(() => alice.uid).thenReturn('alice');
    when(() => bob.uid).thenReturn('bob');
    when(() => auth.currentUser).thenReturn(alice);
    final a = FirestoreFertilizerRecipeRepository(
      ownerUid: 'alice',
      firestore: db,
      auth: auth,
    );
    await a.save(recipe('a'));
    when(() => auth.currentUser).thenReturn(bob);
    final b = FirestoreFertilizerRecipeRepository(
      ownerUid: 'bob',
      firestore: db,
      auth: auth,
    );
    expect((await b.watch().first).recipes, isEmpty);
    await b.save(recipe('b'));
    expect((await b.watch().first).recipes.single.id, 'b');
    await expectLater(a.save(recipe('wrong')), throwsStateError);
    expect(a.watch, throwsStateError);
    when(() => auth.currentUser).thenReturn(null);
    await expectLater(b.save(recipe('signed-out')), throwsStateError);
    expect(b.watch, throwsStateError);
  });

  test(
      'malformed saved inputs fail rather than inventing results; pending is explicit',
      () {
    final data = FirestoreFertilizerRecipeRepository.encode(recipe('one'));
    data['savedAt'] = null;
    final pending = FirestoreFertilizerRecipeRepository.decode(
      'one',
      data,
      hasPendingWrites: true,
    );
    expect(pending.hasPendingWrites, isTrue);
    expect(
      () => FirestoreFertilizerRecipeRepository.decode('one', data),
      throwsFormatException,
    );
    data['plantCount'] = 0;
    expect(
      () => FirestoreFertilizerRecipeRepository.decode(
        'one',
        data,
        hasPendingWrites: true,
      ),
      throwsArgumentError,
    );
  });
  test(
      'delete removes only selected owner recipe and survives repository recreation',
      () async {
    final db = FakeFirebaseFirestore();
    final auth = _Auth();
    final user = _User();
    when(() => user.uid).thenReturn('alice');
    when(() => auth.currentUser).thenReturn(user);
    final repository = FirestoreFertilizerRecipeRepository(
      ownerUid: 'alice',
      firestore: db,
      auth: auth,
    );
    await repository.save(recipe('first'));
    await repository.save(recipe('second'));
    await db.doc('users/bob/fertilizer_recipes/first').set({'untouched': true});
    await db.doc('users/alice/inventory/first').set({'quantity': 5});
    await repository.delete(recipe('first'));
    final restarted = FirestoreFertilizerRecipeRepository(
      ownerUid: 'alice',
      firestore: db,
      auth: auth,
    );
    expect(
      (await restarted.watch().first).recipes.map((r) => r.id),
      ['second'],
    );
    expect(
      (await db.doc('users/bob/fertilizer_recipes/first').get()).exists,
      isTrue,
    );
    expect(
      (await db.doc('users/alice/inventory/first').get()).data(),
      {'quantity': 5},
    );
    when(() => auth.currentUser).thenReturn(null);
    expect(() => repository.delete(recipe('second')), throwsStateError);
    final bob = _User();
    when(() => bob.uid).thenReturn('bob');
    when(() => auth.currentUser).thenReturn(bob);
    expect(() => repository.delete(recipe('second')), throwsStateError);
    when(() => auth.currentUser).thenReturn(user);
    for (final id in ['', '.', '..', 'nested/child']) {
      expect(() => repository.delete(recipe(id)), throwsArgumentError);
    }
  });

  test(
      'pending delete survives optimistic removal and view reopening; rejected delete reconciles and retries',
      () async {
    final db = FakeFirebaseFirestore();
    final actual =
        db.collection('users').doc('alice').collection('fertilizer_recipes');
    await actual
        .doc('first')
        .set(FirestoreFertilizerRecipeRepository.encode(recipe('first')));
    final auth = _Auth();
    final user = _User();
    when(() => user.uid).thenReturn('alice');
    when(() => auth.currentUser).thenReturn(user);
    final firestore = _Firestore();
    final users = _Collection();
    final owner = _Document();
    final recipes = _Collection();
    final selected = _Document();
    when(() => firestore.collection('users')).thenReturn(users);
    when(() => users.doc('alice')).thenReturn(owner);
    when(() => owner.collection('fertilizer_recipes')).thenReturn(recipes);
    when(() => recipes.orderBy('savedAt', descending: true))
        .thenReturn(actual.orderBy('savedAt', descending: true));
    when(() => recipes.doc('first')).thenReturn(selected);
    var acknowledgement = Completer<void>();
    var calls = 0;
    when(selected.delete).thenAnswer((_) {
      calls++;
      return acknowledgement.future;
    });
    final repository = FirestoreFertilizerRecipeRepository(
      ownerUid: 'alice',
      firestore: firestore,
      auth: auth,
    );
    final events = <FertilizerRecipeListing>[];
    final errors = <Object>[];
    final subscription =
        repository.watch().listen(events.add, onError: errors.add);
    addTearDown(subscription.cancel);
    await pumpEventQueue();
    final deleting = repository.delete(recipe('first'));
    expect(identical(repository.delete(recipe('first')), deleting), isTrue);
    expect(calls, 1);
    await actual.doc('first').delete();
    await pumpEventQueue();
    expect(events.last.recipes.single.id, 'first');
    expect(
      events.last.deletions['first'],
      FertilizerRecipeDeletionState.pending,
    );
    final reopened = await repository.watch().first;
    expect(reopened.recipes.single.id, 'first');
    expect(reopened.deletions['first'], FertilizerRecipeDeletionState.pending);
    final failed = expectLater(deleting, throwsStateError);
    acknowledgement.completeError(StateError('permission denied'));
    await failed;
    await pumpEventQueue();
    expect(
      events.last.deletions['first'],
      FertilizerRecipeDeletionState.failed,
    );
    await actual
        .doc('first')
        .set(FirestoreFertilizerRecipeRepository.encode(recipe('first')));
    await pumpEventQueue();
    expect(events.last.recipes, hasLength(1));
    acknowledgement = Completer<void>();
    final retry = repository.delete(recipe('first'));
    await actual.doc('first').delete();
    acknowledgement.complete();
    await retry;
    await pumpEventQueue();
    expect(calls, 2);
    expect(events.last.recipes, isEmpty);
    expect(events.last.deletions, isEmpty);

    final authEvents = StreamController<User?>.broadcast();
    addTearDown(authEvents.close);
    when(auth.authStateChanges).thenAnswer((_) => authEvents.stream);
    final authSubscription = repository.authChanges.listen((_) {});
    addTearDown(authSubscription.cancel);
    acknowledgement = Completer<void>();
    final oldOwnerDelete = repository.delete(recipe('first'));
    final rejectedOwner = expectLater(oldOwnerDelete, throwsStateError);
    final bob = _User();
    when(() => bob.uid).thenReturn('bob');
    when(() => auth.currentUser).thenReturn(bob);
    authEvents.add(bob);
    await pumpEventQueue();
    acknowledgement.complete();
    await rejectedOwner;
    expect(repository.watch, throwsStateError);
    verifyNever(() => users.doc('bob'));
    expect(errors, isNotEmpty);
    when(() => auth.currentUser).thenReturn(user);
    authEvents.add(user);
    await pumpEventQueue();
    expect((await repository.watch().first).deletions, isEmpty);
  });
}
