const assert = require('node:assert/strict');
const { readFileSync } = require('node:fs');
const { before, after, beforeEach, test } = require('node:test');
const { initializeTestEnvironment, assertSucceeds, assertFails } = require('@firebase/rules-unit-testing');
const { doc, setDoc, getDocFromServer, getDocs, getDocsFromServer, collection, updateDoc, deleteDoc, serverTimestamp, Timestamp,
  runTransaction, disableNetwork, enableNetwork } = require('firebase/firestore');
let env;
const clients = new Set();
function client(uid) {
  const db = (uid == null ? env.unauthenticatedContext() : env.authenticatedContext(uid)).firestore();
  clients.add(db);
  return db;
}
const ref = (db, uid = 'alice', id = 'feeding') => doc(db, `Farmers/${uid}/fertilizer_entries/${id}`);
const entry = () => ({ cropId: 'crop-a', cropIndex: 0, product: 'calciumNitrate',
  scheduledAt: Timestamp.fromDate(new Date('2026-11-02T04:30:00Z')), utcOffsetMinutes: 330,
  plantCount: 288, waterPerPlantMl: 250, concentrationGramsPerLitre: 2, tankCapacityLitres: 100,
  status: 'scheduled', notes: '', createdAt: serverTimestamp(), updatedAt: serverTimestamp(), completedAt: null });
before(async () => {
  env = await initializeTestEnvironment({ projectId: 'demo-greenplan-recipes',
    firestore: { host: '127.0.0.1', port: 8186, rules: readFileSync('../../firestore.rules', 'utf8') } });
});
beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async context => {
    await setDoc(doc(context.firestore(), 'Farmers/alice'), { crops: [{ id: 'crop-a', name: 'Tomatoes' }, {id: 'crop-b', name: 'Beans'}] });
    await setDoc(doc(context.firestore(), 'Farmers/bob'), { crops: [{id: 'bob-crop', name: 'Peppers'}] });
  });
});
after(async () => { await Promise.all([...clients].map(db => db.terminate())); await env?.cleanup(); });

test('owner creates, lists, edits and explicitly completes only the selected feeding', async () => {
  const db = client('alice');
  await assertSucceeds(setDoc(ref(db), entry()));
  await setDoc(ref(db, 'alice', 'other'), {...entry(), cropId: 'crop-b', cropIndex: 1});
  await assertSucceeds(updateDoc(ref(db), {notes: 'Measured from my label', plantCount: 300, updatedAt: serverTimestamp()}));
  assert.equal((await getDocs(collection(db, 'Farmers/alice/fertilizer_entries'))).size, 2);
  await assertSucceeds(updateDoc(ref(db), {status: 'completed', completedAt: serverTimestamp(), updatedAt: serverTimestamp()}));
  assert.equal((await getDocFromServer(ref(db))).data().status, 'completed');
  assert.equal((await getDocFromServer(ref(db, 'alice', 'other'))).data().status, 'scheduled');
  assert.deepEqual((await getDocFromServer(doc(db, 'Farmers/alice'))).data().crops,
    [{id: 'crop-a', name: 'Tomatoes'}, {id: 'crop-b', name: 'Beans'}]);
});

test('anonymous and other users cannot read, list, create, edit or complete another owner entries', async () => {
  await setDoc(ref(client('alice')), entry());
  for (const db of [client(null), client('bob')]) {
    await assertFails(getDocFromServer(ref(db)));
    await assertFails(getDocs(collection(db, 'Farmers/alice/fertilizer_entries')));
    await assertFails(setDoc(ref(db, 'alice', 'attack'), entry()));
    await assertFails(updateDoc(ref(db), {notes: 'attack', updatedAt: serverTimestamp()}));
    await assertFails(updateDoc(ref(db), {status: 'completed', completedAt: serverTimestamp(), updatedAt: serverTimestamp()}));
    await assertFails(deleteDoc(ref(db)));
  }
  await assertSucceeds(setDoc(ref(client('bob'), 'bob'), {...entry(), cropId: 'bob-crop'}));
});

test('rejects invalid references, quantities, timestamps, statuses and unapproved fields', async () => {
  const db = client('alice');
  for (const invalid of [
    {cropId: 'bob-crop'}, {cropIndex: -1}, {cropIndex: 2}, {cropIndex: 1}, {cropIndex: 0.5},
    {product: 'unknown'}, {plantCount: 0}, {plantCount: 2.5}, {waterPerPlantMl: Infinity},
    {concentrationGramsPerLitre: NaN}, {concentrationGramsPerLitre: 4.1},
    {tankCapacityLitres: 0}, {notes: 'x'.repeat(2001)}, {notes: 3},
    {utcOffsetMinutes: 841}, {utcOffsetMinutes: 3.5}, {scheduledAt: 'tomorrow'},
    {status: 'completed', completedAt: serverTimestamp()}, {status: 'cancelled'},
    {status: 'applied'}, {createdAt: Timestamp.fromMillis(0)},
    {updatedAt: Timestamp.fromMillis(0)}, {completedAt: serverTimestamp()}, {fertilizerGrams: 144},
  ]) await assertFails(setDoc(ref(db), {...entry(), ...invalid}));
  const missing = entry(); delete missing.notes;
  await assertFails(setDoc(ref(db), missing));
  await assertFails(setDoc(ref(client('missing'), 'missing'), entry()));
});

test('terminal transitions cannot reopen, mutate doses or repeat; owner may delete', async () => {
  const db = client('alice');
  await setDoc(ref(db), entry());
  await assertFails(updateDoc(ref(db), {cropId: 'crop-b', cropIndex: 1, updatedAt: serverTimestamp()}));
  await assertFails(updateDoc(ref(db), {status: 'completed', plantCount: 999, completedAt: serverTimestamp(), updatedAt: serverTimestamp()}));
  await assertSucceeds(updateDoc(ref(db), {status: 'cancelled', updatedAt: serverTimestamp()}));
  for (const data of [{status: 'scheduled'}, {notes: 'changed'}, {status: 'completed', completedAt: serverTimestamp()}]) {
    await assertFails(updateDoc(ref(db), {...data, updatedAt: serverTimestamp()}));
  }
  await assertSucceeds(deleteDoc(ref(db)));
});

test('stale crop index and removed crop reject writes; resolving current index works', async () => {
  const db = client('alice');
  await setDoc(ref(db), entry());
  await updateDoc(doc(db, 'Farmers/alice'), {crops: [{id: 'crop-b'}, {id: 'crop-a'}]});
  await assertFails(updateDoc(ref(db), {notes: 'stale', updatedAt: serverTimestamp()}));
  await assertSucceeds(updateDoc(ref(db), {notes: 'resolved', cropIndex: 1, updatedAt: serverTimestamp()}));
  await updateDoc(doc(db, 'Farmers/alice'), {crops: []});
  await assertFails(updateDoc(ref(db), {status: 'cancelled', updatedAt: serverTimestamp()}));
  await assertSucceeds(getDocFromServer(ref(db)));
});

test('disconnected transport rejects reference-check transaction without creating an entry', {timeout: 45000}, async () => {
  // disableNetwork does not disable this Node SDK's direct transaction transport.
  // Disconnect a real local TCP bridge instead of treating that flag as offline.
  const net = require('node:net');
  const sockets = new Set();
  const bridge = net.createServer(incoming => {
    const outgoing = net.connect(8186, '127.0.0.1');
    for (const socket of [incoming, outgoing]) {
      sockets.add(socket);
      socket.on('error', () => { incoming.destroy(); outgoing.destroy(); });
      socket.on('close', () => sockets.delete(socket));
    }
    incoming.pipe(outgoing); outgoing.pipe(incoming);
  });
  await new Promise(resolve => bridge.listen(0, '127.0.0.1', resolve));
  const disconnected = await initializeTestEnvironment({projectId: 'demo-greenplan-recipes',
    firestore: {host: '127.0.0.1', port: bridge.address().port}});
  const db = disconnected.authenticatedContext('alice').firestore();
  try {
    await getDocFromServer(doc(db, 'Farmers/alice'));
    for (const socket of sockets) socket.destroy();
    await new Promise(resolve => bridge.close(resolve));
    await assert.rejects(runTransaction(db, async tx => {
      await tx.get(doc(db, 'Farmers/alice'));
      tx.set(ref(db), entry());
    }, {maxAttempts: 1}));
    assert.equal((await getDocFromServer(ref(client('alice')))).exists(), false);
  } finally {
    for (const socket of sockets) socket.destroy();
    if (bridge.listening) await new Promise(resolve => bridge.close(resolve));
    await db.terminate(); await disconnected.cleanup();
  }
});

test('schedule save and completion persist across independent SDK process restarts', async () => {
  const { spawnSync } = require('node:child_process');
  for (const mode of ['schedule-write', 'schedule-read', 'schedule-complete', 'schedule-read-completed']) {
    const result = spawnSync(process.execPath, ['schedule-restart-client.cjs', mode], {encoding: 'utf8', timeout: 45000});
    assert.equal(result.status, 0, result.stdout + result.stderr);
  }
});

test('Designer active crop references are owner-bound, source-immutable and re-resolved', async () => {
  const db = client('alice');
  const plantedAt = '2026-11-04T10:00:00.000';
  const plan = {id: 'greenhouse-1', ownerUid: 'alice', activeCrop: {name: 'Tomato', plantedAt, durationDays: 90}};
  // No legacy crops field: production Designer writes greenhousePlans only.
  await setDoc(doc(db, 'Farmers/alice'), {greenhousePlans: [plan]});
  const data = {...entry(), cropSource: 'greenhousePlans', cropId: `greenhouse-1:${plantedAt}`};
  await assertSucceeds(setDoc(ref(db), data));
  await assertSucceeds(updateDoc(ref(db), {notes: 'Designer feeding', updatedAt: serverTimestamp()}));
  await assertFails(updateDoc(ref(db), {cropSource: 'crops', updatedAt: serverTimestamp()}));
  for (const invalid of [{cropId: 'greenhouse-1:other-cycle'}, {cropIndex: 1}, {cropSource: 'unknown'}]) {
    await assertFails(setDoc(ref(db, 'alice', 'invalid'), {...data, ...invalid}));
  }
  await assertFails(setDoc(ref(client('bob'), 'alice', 'attack'), data));
  await updateDoc(doc(db, 'Farmers/alice'), {greenhousePlans: [{...plan, id: 'other'}, plan]});
  await assertFails(updateDoc(ref(db), {notes: 'stale index', updatedAt: serverTimestamp()}));
  await assertSucceeds(updateDoc(ref(db), {cropIndex: 1, updatedAt: serverTimestamp()}));
  await assertSucceeds(updateDoc(ref(db), {status: 'completed', completedAt: serverTimestamp(), updatedAt: serverTimestamp()}));
  await assertFails(updateDoc(ref(db), {notes: 'terminal', updatedAt: serverTimestamp()}));
  await assertSucceeds(deleteDoc(ref(db)));
  for (const invalidPlan of [{...plan, ownerUid: 'bob'}, {...plan, activeCrop: null},
      {...plan, activeCrop: {...plan.activeCrop, endedAt: plantedAt}},
      {...plan, activeCrop: {...plan.activeCrop, plantedAt: 'replacement'}},
      {...plan, activeCrop: {...plan.activeCrop, durationDays: 0}}]) {
    await updateDoc(doc(db, 'Farmers/alice'), {greenhousePlans: [invalidPlan]});
    await assertFails(setDoc(ref(db, 'alice', 'invalid'), data));
  }
});

test('owner deletes each status and missing-crop history without touching other records', async () => {
  const db = client('alice');
  await setDoc(ref(db, 'alice', 'keep'), entry());
  for (const status of ['scheduled', 'completed', 'cancelled']) {
    const target = ref(db, 'alice', status);
    await setDoc(target, entry());
    if (status !== 'scheduled') await updateDoc(target, {status, updatedAt: serverTimestamp(),
      ...(status === 'completed' ? {completedAt: serverTimestamp()} : {})});
  }
  await updateDoc(doc(db, 'Farmers/alice'), {crops: []});
  for (const status of ['scheduled', 'completed', 'cancelled']) {
    await assertSucceeds(deleteDoc(ref(db, 'alice', status)));
    assert.equal((await getDocFromServer(ref(db, 'alice', status))).exists(), false);
  }
  assert.equal((await getDocFromServer(doc(db, 'Farmers/alice'))).exists(), true);
  assert.equal((await getDocFromServer(ref(db, 'alice', 'keep'))).exists(), true);
});

test('Designer creation transaction reads missing target, acknowledges exact payload and reports denied reads', async () => {
  const db = client('alice');
  const plantedAt = '2026-11-05T10:00:00.000';
  await setDoc(doc(db, 'Farmers/alice'), {greenhousePlans: [{id: 'greenhouse-form', ownerUid: 'alice',
    activeCrop: {name: 'Tomato', plantedAt, durationDays: 90}}]});
  const target = ref(db, 'alice', 'form-create');
  await assertSucceeds(runTransaction(db, async transaction => {
    const parent = await transaction.get(doc(db, 'Farmers/alice'));
    const previous = await transaction.get(target);
    assert.equal(previous.exists(), false);
    const cropId = `greenhouse-form:${plantedAt}`;
    const cropIndex = parent.data().greenhousePlans.findIndex(p => `${p.id}:${p.activeCrop.plantedAt}` === cropId);
    transaction.set(target, {...entry(), cropSource: 'greenhousePlans', cropId, cropIndex});
  }));
  const saved = await getDocFromServer(target);
  assert.equal(saved.data().status, 'scheduled');
  assert.equal(saved.data().cropSource, 'greenhousePlans');
  assert.equal(saved.data().cropId, `greenhouse-form:${plantedAt}`);
  assert.equal(saved.data().scheduledAt.toDate().toISOString(), '2026-11-02T04:30:00.000Z');
  assert.equal(saved.metadata.hasPendingWrites, false);
  assert.equal((await getDocs(collection(db, 'Farmers/alice/fertilizer_entries'))).size, 1);
  const bob = client('bob');
  const denied = await assertFails(runTransaction(bob, async transaction => {
    await transaction.get(ref(bob, 'alice', 'form-create'));
  }));
  assert.equal(denied.code, 'permission-denied');
});

test('one Designer crop supports two independent feedings across client reload and mutations', async () => {
  const db = client('alice');
  const plantedAt = '2026-11-05T10:00:00.000';
  const cropId = `one-greenhouse:${plantedAt}`;
  await setDoc(doc(db, 'Farmers/alice'), {greenhousePlans: [{id: 'one-greenhouse', ownerUid: 'alice',
    activeCrop: {name: 'Tomato', plantedAt, durationDays: 90}}]});
  const path = 'Farmers/alice/fertilizer_entries';
  const first = doc(collection(db, path));
  const second = doc(collection(db, path));
  assert.notEqual(first.id, second.id);
  const dates = ['2026-11-10T04:30:00.000Z', '2026-11-11T04:30:00.000Z'];
  for (const [i, target] of [first, second].entries()) {
    await assertSucceeds(setDoc(target, {...entry(), cropId, cropSource: 'greenhousePlans',
      scheduledAt: Timestamp.fromDate(new Date(dates[i]))}));
  }
  const restarted = client('alice');
  const listed = await getDocsFromServer(collection(restarted, path));
  assert.equal(listed.size, 2);
  assert.deepEqual(new Set(listed.docs.map(d => d.id)), new Set([first.id, second.id]));
  assert.deepEqual(listed.docs.map(d => d.data().scheduledAt.toDate().toISOString()).sort(), dates);
  assert.ok(listed.docs.every(d => d.data().cropId === cropId));
  await updateDoc(first, {notes: 'Only first edited', updatedAt: serverTimestamp()});
  await updateDoc(first, {status: 'completed', completedAt: serverTimestamp(), updatedAt: serverTimestamp()});
  assert.equal((await getDocFromServer(second)).data().status, 'scheduled');
  assert.equal((await getDocFromServer(second)).data().notes, '');
  await updateDoc(second, {status: 'cancelled', updatedAt: serverTimestamp()});
  assert.equal((await getDocFromServer(first)).data().status, 'completed');
  await deleteDoc(first);
  const remaining = await getDocsFromServer(collection(restarted, path));
  assert.equal(remaining.size, 1);
  assert.equal(remaining.docs[0].id, second.id);
  assert.equal(remaining.docs[0].data().scheduledAt.toDate().toISOString(), dates[1]);
  assert.equal(remaining.docs[0].data().status, 'cancelled');
});
