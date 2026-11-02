const assert = require('node:assert/strict');
const { readFileSync } = require('node:fs');
const { before, after, beforeEach, test } = require('node:test');
const { initializeTestEnvironment, assertSucceeds, assertFails } = require('@firebase/rules-unit-testing');
const { doc, setDoc, getDocFromServer, getDocs, collection, updateDoc, deleteDoc, serverTimestamp, Timestamp,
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

test('terminal transitions cannot reopen, mutate doses, repeat, or delete', async () => {
  const db = client('alice');
  await setDoc(ref(db), entry());
  await assertFails(updateDoc(ref(db), {cropId: 'crop-b', cropIndex: 1, updatedAt: serverTimestamp()}));
  await assertFails(updateDoc(ref(db), {status: 'completed', plantCount: 999, completedAt: serverTimestamp(), updatedAt: serverTimestamp()}));
  await assertSucceeds(updateDoc(ref(db), {status: 'cancelled', updatedAt: serverTimestamp()}));
  for (const data of [{status: 'scheduled'}, {notes: 'changed'}, {status: 'completed', completedAt: serverTimestamp()}]) {
    await assertFails(updateDoc(ref(db), {...data, updatedAt: serverTimestamp()}));
  }
  await assertFails(deleteDoc(ref(db)));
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
