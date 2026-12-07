import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  deleteDoc,
  doc,
  getDoc,
  serverTimestamp,
  setLogLevel,
  setDoc,
  Timestamp,
  writeBatch,
} from 'firebase/firestore';

setLogLevel('silent');

test('reportes y fotos respetan las reglas de acceso', async () => {
  const rules = readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8');
  const environment = await initializeTestEnvironment({
    projectId: 'demo-pawspot',
    firestore: { host: '127.0.0.1', port: 8080, rules },
  });

  try {
    await environment.clearFirestore();
    const alice = environment.authenticatedContext('alice').firestore();
    const bob = environment.authenticatedContext('bob').firestore();
    const guest = environment.unauthenticatedContext().firestore();
    const report = doc(alice, 'reports', 'report-1');
    const photo = doc(alice, 'report_photos', 'report-1');

    await assertFails(getDoc(doc(guest, 'reports', 'report-1')));
    await assertFails(setDoc(photo, { ownerId: 'alice', imageBase64: '/9j/' }));

    const batch = writeBatch(alice);
    batch.set(report, {
      ownerId: 'alice',
      petType: 'dog',
      description: 'Collar verde',
      latitude: -16.5,
      longitude: -68.15,
      observedAt: Timestamp.now(),
      createdAt: serverTimestamp(),
      photoId: 'report-1',
    });
    batch.set(photo, { ownerId: 'alice', imageBase64: '/9j/' });
    await assertSucceeds(batch.commit());

    await assertSucceeds(getDoc(doc(bob, 'reports', 'report-1')));
    await assertSucceeds(getDoc(doc(bob, 'report_photos', 'report-1')));
    await assertFails(getDoc(doc(guest, 'report_photos', 'report-1')));
    await assertFails(setDoc(doc(bob, 'reports', 'report-1'), { description: 'Cambiado' }, { merge: true }));
    await assertFails(deleteDoc(report));
  } finally {
    await environment.cleanup();
  }
});
