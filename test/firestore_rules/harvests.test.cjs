const { readFileSync } = require('node:fs');
const { before, after, beforeEach, test } = require('node:test');
const assert = require('node:assert/strict');
const { initializeTestEnvironment, assertSucceeds, assertFails } = require('@firebase/rules-unit-testing');
const { doc, collection, setDoc, getDoc, getDocs, writeBatch } = require('firebase/firestore');
let env;
const clients = new Set();
function client(uid) {
  const context = uid == null ? env.unauthenticatedContext() : env.authenticatedContext(uid);
  const db = context.firestore();
  clients.add(db);
  return db;
}
before(async () => {
  env = await initializeTestEnvironment({ projectId: 'demo-greenplan-recipes',
    firestore: { host: '127.0.0.1', port: Number(process.env.HARVEST_TEST_PORT || 8186), rules: readFileSync('../../firestore.rules', 'utf8') } });
});
beforeEach(async () => env.clearFirestore());
after(async () => {
  await Promise.all([...clients].map(db => db.terminate()));
  await env?.cleanup();
});
const path = (name, id = 'h1') => `farmers/alice/${name}/${id}`;
test('owner saves both harvest records atomically and reopens notes', async () => {
  const db = client('alice');
  const batch = writeBatch(db);
  const notes = 'Morning collection\nGood fruit quality';
  batch.set(doc(db, path('harvests')), { userId: 'alice', notes, weightKg: 18 });
  batch.set(doc(db, path('records')), { userId: 'alice', type: 'harvest', notes });
  await assertSucceeds(batch.commit());
  const saved = await assertSucceeds(getDoc(doc(db, path('harvests'))));
  assert.equal(saved.data().notes, notes);
  await assertSucceeds(setDoc(doc(db, path('greenhouses')), { name: 'North Plot' }));
  await assertSucceeds(setDoc(doc(db, path('cropLibrary')), { name: 'Tomato' }));
  for (const name of ['harvests', 'records', 'greenhouses', 'cropLibrary', 'buyers', 'sales', 'reminders', 'checklist']) {
    await assertSucceeds(getDocs(collection(db, `farmers/alice/${name}`)));
  }
});
test('other users and anonymous clients cannot access harvest collections', async () => {
  for (const db of [client('bob'), client(null)]) {
    for (const name of ['harvests', 'records', 'greenhouses', 'cropLibrary', 'buyers', 'sales', 'reminders', 'checklist']) {
      await assertFails(setDoc(doc(db, path(name)), { notes: 'forbidden' }));
      await assertFails(getDoc(doc(db, path(name))));
      await assertFails(getDocs(collection(db, `farmers/alice/${name}`)));
    }
  }
});
test('unrelated farmer subcollections remain denied', async () => {
  const db = client('alice');
  await assertFails(setDoc(doc(db, path('privateSettings')), { value: true }));
});
