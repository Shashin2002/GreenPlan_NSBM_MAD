const assert = require('node:assert/strict');
const { initializeTestEnvironment } = require('@firebase/rules-unit-testing');
const { doc, setDoc, updateDoc, getDocFromServer, serverTimestamp, Timestamp } = require('firebase/firestore');
(async () => {
  const env = await initializeTestEnvironment({projectId: 'demo-greenplan-recipes', firestore: {host: '127.0.0.1', port: 8186}});
  const db = env.authenticatedContext('alice').firestore();
  try {
    const ref = doc(db, 'Farmers/alice/fertilizer_entries/restart');
    const mode = process.argv[2];
    if (mode === 'schedule-write') {
      await setDoc(ref, {cropId: 'crop-a', cropIndex: 0, product: 'calciumNitrate',
        scheduledAt: Timestamp.fromMillis(1800000000000), utcOffsetMinutes: 330,
        plantCount: 288, waterPerPlantMl: 250, concentrationGramsPerLitre: 2, tankCapacityLitres: 100,
        status: 'scheduled', notes: 'Restart fixture', createdAt: serverTimestamp(), updatedAt: serverTimestamp(), completedAt: null});
    } else if (mode === 'schedule-complete') {
      await updateDoc(ref, {status: 'completed', completedAt: serverTimestamp(), updatedAt: serverTimestamp()});
    } else {
      const snapshot = await getDocFromServer(ref);
      assert.equal(snapshot.data().status, mode === 'schedule-read' ? 'scheduled' : 'completed');
      assert.equal(snapshot.data().plantCount, 288);
      assert.equal(snapshot.data().product, 'calciumNitrate');
      assert.equal(snapshot.metadata.hasPendingWrites, false);
      assert.ok(snapshot.data().createdAt);
    }
  } finally { await db.terminate(); await env.cleanup(); }
})().catch(e => { console.error(e); process.exitCode = 1; });
