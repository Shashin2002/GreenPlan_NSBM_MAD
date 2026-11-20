const { readFileSync } = require('node:fs');
const { before, after, beforeEach, test } = require('node:test');
const { initializeTestEnvironment, assertSucceeds, assertFails } = require('@firebase/rules-unit-testing');
const { doc, setDoc, getDoc, getDocs, collection, updateDoc, deleteDoc, serverTimestamp, Timestamp } = require('firebase/firestore');
let env;
const clients = new Set();
function client(uid) {
  const context = uid == null ? env.unauthenticatedContext() : env.authenticatedContext(uid);
  const db = context.firestore();
  clients.add(db);
  return db;
}
const recipe = () => ({ product: 'npk202020', plantCount: 288, waterPerPlantMl: 250,
  concentrationGramsPerLitre: 2, tankCapacityLitres: 100, savedAt: serverTimestamp() });
const ref = (db, uid = 'alice', id = 'recipe') => doc(db, `users/${uid}/fertilizer_recipes/${id}`);
const customRef = (db, uid = 'alice', id = 'custom') => doc(db, `users/${uid}/custom_fertilizers/${id}`);
const customFertilizer = () => ({ name: 'My blend', normalizedName: 'my blend',
  description: '', npkComposition: '10-10-10', form: 'granular',
  mixingRateGramsPerLitre: 2, createdAt: serverTimestamp(), updatedAt: serverTimestamp() });
before(async () => {
  env = await initializeTestEnvironment({ projectId: 'demo-greenplan-recipes',
    firestore: { host: '127.0.0.1', port: 8186, rules: readFileSync('../../firestore.rules', 'utf8') } });
});
beforeEach(async () => env.clearFirestore());
after(async () => {
  // RulesTestContext returns the compat API, so terminate through that API.
  await Promise.all([...clients].map(db => db.terminate()));
  await env?.cleanup();
});
test('owner creates, reads, lists and reopens persisted inputs from a new client', async () => {
  const db = client('alice');
  await assertSucceeds(setDoc(ref(db), recipe()));
  const restarted = client('alice');
  const saved = await assertSucceeds(getDoc(ref(restarted)));
  if (saved.data().plantCount !== 288 || saved.data().savedAt == null) throw Error('Not persisted');
  await assertSucceeds(getDocs(collection(restarted, 'users/alice/fertilizer_recipes')));
});
test('anonymous and a second user cannot read, list or write the first user recipes', async () => {
  const alice = client('alice');
  await setDoc(ref(alice), recipe());
  for (const db of [client(null), client('bob')]) {
    await assertFails(getDoc(ref(db)));
    await assertFails(getDocs(collection(db, 'users/alice/fertilizer_recipes')));
    await assertFails(setDoc(ref(db, 'alice', 'other'), recipe()));
    await assertFails(deleteDoc(ref(db)));
  }
  const bob = client('bob');
  await assertSucceeds(setDoc(ref(bob, 'bob'), recipe()));
  const result = await getDocs(collection(bob, 'users/bob/fertilizer_recipes'));
  if (result.size !== 1) throw Error('Account isolation failed');
});
test('rejects invalid fields, missing fields, extra calculated results and client timestamps', async () => {
  const db = client('alice');
  const invalid = [
    {product: 'unknown'}, {plantCount: 0}, {plantCount: 1.5}, {plantCount: '288'},
    {waterPerPlantMl: 0}, {waterPerPlantMl: -1}, {waterPerPlantMl: NaN},
    {waterPerPlantMl: Infinity}, {concentrationGramsPerLitre: 0.4},
    {concentrationGramsPerLitre: 4.1}, {tankCapacityLitres: -1},
    {savedAt: Timestamp.fromMillis(0)}, {fertilizerGrams: 144},
  ];
  for (const fields of invalid) await assertFails(setDoc(ref(db), {...recipe(), ...fields}));
  const missing = recipe(); delete missing.product;
  await assertFails(setDoc(ref(db), missing));
});
test('recipe updates remain denied; owners can delete; unrelated paths remain denied', async () => {
  const db = client('alice');
  await setDoc(ref(db), recipe());
  await assertFails(updateDoc(ref(db), {plantCount: 300}));
  await assertSucceeds(deleteDoc(ref(db)));
  if ((await getDoc(ref(db))).exists()) throw Error('Recipe still exists');
  await assertFails(setDoc(doc(db, 'users/alice/inventory/item'), {quantity: 1}));
});

test('custom fertilizer create and update preserve creation time and stay owner-only', async () => {
  const alice = client('alice');
  const reference = customRef(alice);
  await assertSucceeds(setDoc(reference, customFertilizer()));
  await assertSucceeds(updateDoc(reference, {
    name: 'My blend updated', normalizedName: 'my blend updated',
    description: 'Updated description', npkComposition: '12-12-12',
    form: 'liquid', mixingRateGramsPerLitre: 1.5,
    updatedAt: serverTimestamp(),
  }));
  await assertFails(updateDoc(customRef(client('bob')), {
    name: 'Other', normalizedName: 'other', description: '',
    npkComposition: '1-1-1', form: 'granular',
    mixingRateGramsPerLitre: 1, updatedAt: serverTimestamp(),
  }));
});

test('offline writes remain pending until acknowledged by the emulator', async () => {
  const { disableNetwork, enableNetwork, onSnapshot } = require('firebase/firestore');
  const db = client('alice');
  await disableNetwork(db);
  let unsubscribe;
  const pending = new Promise((resolve, reject) => {
    unsubscribe = onSnapshot(ref(db), {includeMetadataChanges: true}, snapshot => {
      if (snapshot.exists() && snapshot.metadata.hasPendingWrites) resolve();
    }, reject);
  });
  let confirmed = false;
  const write = setDoc(ref(db), recipe()).then(() => { confirmed = true; });
  await pending;
  if (confirmed) throw Error('Offline write reported confirmed');
  await enableNetwork(db);
  await write;
  unsubscribe();
  const anotherClient = client('alice');
  const result = await getDoc(ref(anotherClient));
  if (!result.exists() || result.metadata.hasPendingWrites) throw Error('Cloud confirmation missing');
});

test('confirmed recipe survives a client process restart', () => {
  const { execFileSync } = require('node:child_process');
  execFileSync(process.execPath, ['restart-client.cjs', 'write'], {timeout: 15000});
  execFileSync(process.execPath, ['restart-client.cjs', 'read'], {timeout: 15000});
});

test('deletes only the selected owner recipe and leaves related records untouched', async () => {
  const alice = client('alice');
  const bob = client('bob');
  await setDoc(ref(alice), recipe());
  await setDoc(ref(alice, 'alice', 'second'), recipe());
  await setDoc(ref(bob, 'bob'), recipe());
  // Seed/read unrelated records through the local emulator's admin REST API.
  // Production clients still have no access to these paths under these rules.
  const fixtureRoot = 'http://127.0.0.1:8186/v1/projects/demo-greenplan-recipes/databases/(default)/documents/users/alice';
  const headers = {Authorization: 'Bearer owner', 'Content-Type': 'application/json'};
  for (const [path, fields] of [
    ['inventory/item', {quantity: {integerValue: '5'}}],
    ['schedules/item', {complete: {booleanValue: false}}],
  ]) {
    const response = await fetch(`${fixtureRoot}/${path}`, {method: 'PATCH', headers,
      body: JSON.stringify({fields})});
    if (!response.ok) throw Error(await response.text());
    await response.arrayBuffer();
  }
  await assertSucceeds(deleteDoc(ref(alice)));
  if (!(await getDoc(ref(alice, 'alice', 'second'))).exists()) throw Error('Other recipe changed');
  if (!(await getDoc(ref(bob, 'bob'))).exists()) throw Error('Other owner recipe changed');
  const stock = await (await fetch(`${fixtureRoot}/inventory/item`, {headers})).json();
  const schedule = await (await fetch(`${fixtureRoot}/schedules/item`, {headers})).json();
  if (stock.fields.quantity.integerValue !== '5') throw Error('Stock changed');
  if (schedule.fields.complete.booleanValue !== false) throw Error('Schedule changed');
});

test('offline deletion stays pending until server acknowledgement', {timeout: 15000}, async () => {
  const { disableNetwork, enableNetwork, onSnapshot, getDocFromServer } = require('firebase/firestore');
  const db = client('alice');
  await setDoc(ref(db), recipe());
  await disableNetwork(db);
  let unsubscribe;
  const pending = new Promise((resolve, reject) => {
    unsubscribe = onSnapshot(ref(db), {includeMetadataChanges: true}, snapshot => {
      // A removed document may not carry hasPendingWrites. The unresolved
      // delete promise, not a missing document's metadata, tracks acknowledgement.
      if (!snapshot.exists()) resolve();
    }, reject);
  });
  let confirmed = false;
  const deletion = deleteDoc(ref(db)).then(() => { confirmed = true; });
  await pending;
  if (confirmed) throw Error('Offline deletion claimed cloud success');
  const otherClient = client('alice');
  if (!(await getDocFromServer(ref(otherClient))).exists()) throw Error('Deleted from cloud while offline');
  await enableNetwork(db);
  await deletion;
  unsubscribe();
  if ((await getDocFromServer(ref(otherClient))).exists()) throw Error('Confirmed deletion missing');
});

test('rejected offline deletion rolls the recipe back into the SDK view', {timeout: 15000}, async () => {
  const { disableNetwork, enableNetwork, onSnapshot, getDocFromServer } = require('firebase/firestore');
  const db = client('alice');
  await setDoc(ref(db), recipe());
  const rules = readFileSync('../../firestore.rules', 'utf8');
  // Isolated fixture for a deployed policy rejecting an otherwise valid delete.
  const denied = await initializeTestEnvironment({projectId: 'demo-greenplan-recipes',
    firestore: {host: '127.0.0.1', port: 8186,
      rules: rules.replace('allow delete: if isOwner(uid);', 'allow delete: if false;')}});
  let unsubscribe;
  try {
    await disableNetwork(db);
    let removedResolve, restoredResolve;
    const removed = new Promise(resolve => { removedResolve = resolve; });
    const restored = new Promise(resolve => { restoredResolve = resolve; });
    let wasRemoved = false;
    unsubscribe = onSnapshot(ref(db), {includeMetadataChanges: true}, snapshot => {
      if (!snapshot.exists()) {
        wasRemoved = true; removedResolve();
      }
      if (wasRemoved && snapshot.exists() && !snapshot.metadata.hasPendingWrites) restoredResolve();
    });
    const rejected = assertFails(deleteDoc(ref(db)));
    await removed;
    await enableNetwork(db);
    await rejected;
    await restored;
    if (!(await getDocFromServer(ref(db))).exists()) throw Error('Rejected delete lost recipe');
  } finally {
    unsubscribe?.();
    await enableNetwork(db);
    await denied.cleanup();
    const reset = await initializeTestEnvironment({projectId: 'demo-greenplan-recipes',
      firestore: {host: '127.0.0.1', port: 8186, rules}});
    await reset.cleanup();
  }
});

test('confirmed deletion survives a client process restart', () => {
  const { execFileSync } = require('node:child_process');
  execFileSync(process.execPath, ['restart-client.cjs', 'write'], {timeout: 15000});
  execFileSync(process.execPath, ['restart-client.cjs', 'delete'], {timeout: 15000});
  execFileSync(process.execPath, ['restart-client.cjs', 'read-deleted'], {timeout: 15000});
});
