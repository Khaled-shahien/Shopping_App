import { readFileSync } from 'node:fs';
import { after, before, beforeEach, describe, it } from 'node:test';

import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  arrayRemove,
  arrayUnion,
  collection,
  deleteDoc,
  deleteField,
  doc,
  getDoc,
  getDocs,
  setDoc,
  setLogLevel,
} from 'firebase/firestore';

const ALICE = 'alice';
const BOB = 'bob';

let env;

const as = (uid) => env.authenticatedContext(uid).firestore();
const guest = () => env.unauthenticatedContext().firestore();
const userRef = (db, uid = ALICE) => doc(db, `users/${uid}`);
const profile = (overrides = {}) => ({
  id: ALICE,
  name: 'Alice',
  email: 'alice@example.com',
  favList: [],
  ...overrides,
});

/** Writes data without the rules, as the console would. */
async function seed(path, data) {
  await env.withSecurityRulesDisabled(async (context) => {
    await setDoc(doc(context.firestore(), path), data);
  });
}

before(async () => {
  setLogLevel('error');
  env = await initializeTestEnvironment({
    projectId: 'demo-shopping',
    firestore: {
      rules: readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8'),
      host: '127.0.0.1',
      port: 8080,
    },
  });
});

beforeEach(() => env.clearFirestore());
after(() => env.cleanup());

describe('users', () => {
  it('can be read by their owner only', async () => {
    await seed(`users/${ALICE}`, profile());
    await assertSucceeds(getDoc(userRef(as(ALICE))));
    await assertFails(getDoc(userRef(as(BOB))));
    await assertFails(getDoc(userRef(guest())));
  });

  it('cannot be listed, not even by a signed-in user', async () => {
    await seed(`users/${ALICE}`, profile());
    await assertFails(getDocs(collection(as(ALICE), 'users')));
    await assertFails(getDocs(collection(guest(), 'users')));
  });

  it('can be created by their owner only', async () => {
    await assertFails(setDoc(userRef(guest()), profile()));
    await assertFails(setDoc(userRef(as(BOB)), profile()));
    await assertFails(setDoc(userRef(as(ALICE)), profile({ id: BOB })));
    await assertSucceeds(setDoc(userRef(as(ALICE)), profile()));
  });

  it('accept favorites the way every version of the app writes them', async () => {
    const mine = userRef(as(ALICE));
    // Version 1.0.0: the whole list, also when the document is missing.
    await assertSucceeds(setDoc(mine, { favList: ['p1'] }, { merge: true }));
    await assertSucceeds(setDoc(mine, { favList: arrayUnion('p2') }, { merge: true }));
    await assertSucceeds(setDoc(mine, { favList: arrayRemove('p1') }, { merge: true }));
    await assertFails(setDoc(mine, { favList: 'p1' }, { merge: true }));
    await assertFails(
      setDoc(userRef(as(BOB)), { favList: ['p1'] }, { merge: true }),
    );
  });

  it('accept bag lines and their removal', async () => {
    const mine = userRef(as(ALICE));
    const line = { productId: 'p1', size: 'M', quantity: 2 };
    await assertSucceeds(setDoc(mine, { bag: { 'p1|M': line } }, { merge: true }));
    await assertSucceeds(
      setDoc(mine, { bag: { 'p1|M': deleteField() } }, { merge: true }),
    );
    await assertFails(setDoc(mine, { bag: [line] }, { merge: true }));
    const tooMany = Object.fromEntries(
      Array.from({ length: 101 }, (_, i) => [`p${i}|`, line]),
    );
    await assertFails(setDoc(mine, { bag: tooMany }, { merge: true }));
  });

  it('reject unknown fields and oversized texts', async () => {
    const mine = userRef(as(ALICE));
    await assertFails(setDoc(mine, profile({ isAdmin: true })));
    await assertFails(setDoc(mine, profile({ name: 'x'.repeat(101) })));
    await assertFails(setDoc(mine, profile({ email: 7 })));
  });

  it('never take a password, and let the app remove an old one', async () => {
    const mine = userRef(as(ALICE));
    await assertFails(setDoc(mine, profile({ password: 'sample' })));

    await seed(`users/${ALICE}`, profile({ password: 'sample' }));
    // An old document stays usable.
    await assertSucceeds(setDoc(mine, { favList: ['p1'] }, { merge: true }));
    await assertFails(setDoc(mine, { password: 'other' }, { merge: true }));
    await assertSucceeds(setDoc(mine, { password: deleteField() }, { merge: true }));
    await assertFails(setDoc(mine, { password: 'sample' }, { merge: true }));
  });

  it('can be deleted by their owner only', async () => {
    await seed(`users/${ALICE}`, profile());
    await assertFails(deleteDoc(userRef(as(BOB))));
    await assertFails(deleteDoc(userRef(guest())));
    await assertSucceeds(deleteDoc(userRef(as(ALICE))));
  });
});

describe('products', () => {
  it('can be read by everyone and written by nobody', async () => {
    await seed('products/p1', { name: 'Shirt', price: 10 });
    await assertSucceeds(getDocs(collection(guest(), 'products')));
    await assertSucceeds(getDoc(doc(as(ALICE), 'products/p1')));
    await assertFails(setDoc(doc(as(ALICE), 'products/p1'), { price: 0 }));
    await assertFails(setDoc(doc(guest(), 'products/p2'), { name: 'Spam' }));
    await assertFails(deleteDoc(doc(as(ALICE), 'products/p1')));
  });
});

describe('everything else', () => {
  it('is closed', async () => {
    await assertFails(getDoc(doc(as(ALICE), 'orders/o1')));
    await assertFails(setDoc(doc(as(ALICE), 'orders/o1'), { total: 1 }));
    await assertFails(setDoc(doc(as(ALICE), `users/${ALICE}/private/x`), { a: 1 }));
  });
});
