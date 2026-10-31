// Separate SDK process: no in-memory state is shared between write and read.
const assert = require('node:assert/strict');
const { initializeTestEnvironment } = require('@firebase/rules-unit-testing');
const { doc, setDoc, deleteDoc, getDocFromServer, serverTimestamp } = require('firebase/firestore');

(async () => {
  const env = await initializeTestEnvironment({
    projectId: 'demo-greenplan-recipes',
    firestore: { host: '127.0.0.1', port: 8186 },
  });
  try {
    const db = env.authenticatedContext('restart-owner').firestore();
    const reference = doc(db, 'users/restart-owner/fertilizer_recipes/restart');
    if (process.argv[2] === 'write') {
      await setDoc(reference, {
        product: 'calciumNitrate', plantCount: 288, waterPerPlantMl: 250,
        concentrationGramsPerLitre: 2, tankCapacityLitres: 100,
        savedAt: serverTimestamp(),
      });
    } else if (process.argv[2] === 'delete') {
      await deleteDoc(reference);
    } else if (process.argv[2] === 'read-deleted') {
      const snapshot = await getDocFromServer(reference);
      assert.equal(snapshot.exists(), false);
      assert.equal(snapshot.metadata.hasPendingWrites, false);
    } else {
      const snapshot = await getDocFromServer(reference);
      assert.equal(snapshot.exists(), true);
      assert.equal(snapshot.data().product, 'calciumNitrate');
      assert.equal(snapshot.data().plantCount, 288);
      assert.equal(snapshot.data().waterPerPlantMl, 250);
      assert.equal(snapshot.data().concentrationGramsPerLitre, 2);
      assert.equal(snapshot.data().tankCapacityLitres, 100);
      assert.ok(snapshot.data().savedAt);
      assert.equal(snapshot.metadata.hasPendingWrites, false);
    }
  } finally {
    await env.cleanup();
  }
})().catch(error => { console.error(error); process.exitCode = 1; });
