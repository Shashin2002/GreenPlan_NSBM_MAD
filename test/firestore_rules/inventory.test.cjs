const { readFileSync } = require('node:fs');
const { after, before, beforeEach, test } = require('node:test');
const {
  initializeTestEnvironment,
  assertFails,
  assertSucceeds,
} = require('@firebase/rules-unit-testing');
const {
  collection,
  deleteDoc,
  doc,
  getDoc,
  getDocs,
  runTransaction,
  serverTimestamp,
  setDoc,
  updateDoc,
} = require('firebase/firestore');

let environment;
const clients = new Set();

function client(uid) {
  const context = uid == null
    ? environment.unauthenticatedContext()
    : environment.authenticatedContext(uid);
  const firestore = context.firestore();
  clients.add(firestore);
  return firestore;
}

const itemRef = (db, uid = 'alice', id = 'fertilizer-1') =>
  doc(db, `Farmers/${uid}/fertilizer_inventory/${id}`);
const historyRef = (db, uid = 'alice', id = 'purchase-1') =>
  doc(db, `Farmers/${uid}/fertilizer_purchase_history/${id}`);
const operationRef = (db, uid = 'alice', id = 'operation-1') =>
  doc(db, `Farmers/${uid}/fertilizer_inventory_operations/${id}`);

const inventoryItem = (overrides = {}) => ({
  name: 'NPK 20-20-20',
  description: 'Balanced fertilizer',
  category: 'fertilizer',
  quantity: 5,
  maximumQuantity: 10,
  lowStockThreshold: 2,
  unit: 'kg',
  createdAt: serverTimestamp(),
  updatedAt: serverTimestamp(),
  ...overrides,
});

const purchase = (overrides = {}) => ({
  itemId: 'fertilizer-1',
  itemName: 'NPK 20-20-20',
  quantity: 5,
  unit: 'kg',
  purchasedAt: serverTimestamp(),
  supplier: 'Green Supplies',
  totalPriceLkr: 2500,
  notes: '',
  createdAt: serverTimestamp(),
  ...overrides,
});

const operation = (type, quantity = 5, overrides = {}) => ({
  itemId: 'fertilizer-1',
  type,
  quantity,
  unit: 'kg',
  createdAt: serverTimestamp(),
  ...overrides,
});

before(async () => {
  environment = await initializeTestEnvironment({
    projectId: 'demo-greenplan-recipes',
    firestore: {
      host: '127.0.0.1',
      port: 8186,
      rules: readFileSync('../../firestore.rules', 'utf8'),
    },
  });
});

beforeEach(async () => environment.clearFirestore());

after(async () => {
  await Promise.all([...clients].map((db) => db.terminate()));
  await environment?.cleanup();
});

test('owner can create, read, update and delete inventory; history survives item deletion', async () => {
  const db = client('alice');
  await assertSucceeds(setDoc(itemRef(db), inventoryItem()));
  const item = await assertSucceeds(getDoc(itemRef(db)));
  if (item.data().quantity !== 5) throw Error('Inventory quantity was not persisted');
  await assertSucceeds(updateDoc(itemRef(db), {
    quantity: 3,
    updatedAt: serverTimestamp(),
  }));
  await assertSucceeds(setDoc(historyRef(db), purchase()));
  await assertSucceeds(deleteDoc(itemRef(db)));
  if ((await getDoc(historyRef(db))).exists() !== true) {
    throw Error('Purchase history was removed with its inventory item');
  }
});

test('unauthenticated and non-owner clients cannot access or mutate owner data', async () => {
  const alice = client('alice');
  await setDoc(itemRef(alice), inventoryItem());
  await setDoc(historyRef(alice), purchase());
  await setDoc(operationRef(alice), operation('deduct'));

  for (const other of [client(null), client('bob')]) {
    await assertFails(getDoc(itemRef(other)));
    await assertFails(getDocs(collection(other, 'Farmers/alice/fertilizer_inventory')));
    await assertFails(setDoc(itemRef(other, 'alice', 'attack'), inventoryItem()));
    await assertFails(updateDoc(itemRef(other), {
      quantity: 0,
      updatedAt: serverTimestamp(),
    }));
    await assertFails(deleteDoc(itemRef(other)));
    await assertFails(getDoc(historyRef(other)));
    await assertFails(setDoc(historyRef(other, 'alice', 'attack'), purchase()));
    await assertFails(getDoc(operationRef(other)));
  }
});

test('rejects invalid quantities, units, categories, ownership fields and timestamps', async () => {
  const db = client('alice');
  for (const invalid of [
    { name: '' },
    { name: 'x'.repeat(121) },
    { category: 'unknown' },
    { unit: 'gallons' },
    { quantity: -1 },
    { quantity: '5' },
    { maximumQuantity: 0 },
    { lowStockThreshold: -1 },
    { description: 'x'.repeat(501) },
    { ownerUid: 'bob' },
    { updatedAt: new Date() },
  ]) {
    await assertFails(setDoc(itemRef(db), inventoryItem(invalid)));
  }
  await assertFails(setDoc(itemRef(db), inventoryItem({ quantity: Infinity })));
});

test('purchase history is immutable and validates item, price, unit and date fields', async () => {
  const db = client('alice');
  for (const invalid of [
    { quantity: 0 },
    { quantity: -1 },
    { unit: 'buckets' },
    { totalPriceLkr: -1 },
    { supplier: 'x'.repeat(121) },
    { notes: 'x'.repeat(501) },
    { purchasedAt: new Date(Date.now() + 60_000) },
    { extra: 'unapproved' },
  ]) {
    await assertFails(setDoc(historyRef(db), purchase(invalid)));
  }
  await assertSucceeds(setDoc(historyRef(db), purchase()));
  await assertFails(updateDoc(historyRef(db), { totalPriceLkr: 1 }));
  await assertFails(deleteDoc(historyRef(db)));
});

test('transactions atomically create and restock inventory with purchase history', async () => {
  const db = client('alice');
  const item = itemRef(db);
  const createOperation = operationRef(db, 'alice', 'create-item');
  const initialPurchase = historyRef(db, 'alice', 'initial-purchase');
  const operationDoc = operationRef(db, 'alice', 'first-restock');
  const purchaseDoc = historyRef(db, 'alice', 'first-restock');
  await assertSucceeds(runTransaction(db, async (transaction) => {
    transaction.set(item, inventoryItem({ quantity: 2 }));
    transaction.set(createOperation, operation('create', 2));
    transaction.set(initialPurchase, purchase({ quantity: 2 }));
  }));
  await assertSucceeds(runTransaction(db, async (transaction) => {
    const snapshot = await transaction.get(item);
    transaction.update(item, {
      quantity: snapshot.data().quantity + 3,
      updatedAt: serverTimestamp(),
    });
    transaction.set(operationDoc, operation('restock', 3));
    transaction.set(purchaseDoc, purchase({ quantity: 3 }));
  }));
  if ((await getDoc(item)).data().quantity !== 5) {
    throw Error('Restock transaction did not update stock');
  }
  if ((await getDocs(collection(db, 'Farmers/alice/fertilizer_purchase_history'))).size !== 2) {
    throw Error('Purchase history was not recorded for both stock additions');
  }
});

test('deduction rules allow nonnegative stock only and preserve unrelated permissions', async () => {
  const db = client('alice');
  await setDoc(itemRef(db), inventoryItem());
  await assertSucceeds(runTransaction(db, async (transaction) => {
    const snapshot = await transaction.get(itemRef(db));
    transaction.update(itemRef(db), {
      quantity: snapshot.data().quantity - 5,
      updatedAt: serverTimestamp(),
    });
    transaction.set(operationRef(db, 'alice', 'deduct-1'), operation('deduct', 5));
  }));
  await assertFails(updateDoc(itemRef(db), {
    quantity: -1,
    updatedAt: serverTimestamp(),
  }));
  await assertFails(setDoc(doc(db, 'users/alice/fertilizer_recipes/recipe'), {
    unexpected: true,
  }));
});


test('optional barcode persists and rejects invalid types or excessive length', async () => {
  const db = client('alice');
  await assertSucceeds(setDoc(itemRef(db), inventoryItem({ barcode: '0012345678905' })));
  const stored = await assertSucceeds(getDoc(itemRef(db)));
  if (stored.data().barcode !== '0012345678905') throw Error('Barcode was not preserved');
  for (const barcode of ['', 12345, 'x'.repeat(129)]) {
    await assertFails(updateDoc(itemRef(db), { barcode, updatedAt: serverTimestamp() }));
  }
});
