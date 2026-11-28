const { initializeApp, cert } = require('firebase-admin/app');
const { getFirestore, FieldValue } = require('firebase-admin/firestore');
const { getMessaging } = require('firebase-admin/messaging');
const serviceAccount = require('./serviceAccountKey.json'); // NO lo subas a GitHub

initializeApp({ credential: cert(serviceAccount) });
const db = getFirestore();
const messaging = getMessaging();

const money = (n) => '$' + Number(n).toLocaleString('es-MX', { maximumFractionDigits: 2 });

/** Envía una notificación a todos los celulares de los usuarios indicados. */
async function sendToUsers(uids, title, body, data = {}) {
  const tokens = [];
  const owner = {};
  for (const uid of uids) {
    const snap = await db.collection('fcmTokens').doc(uid).get();
    const list = snap.exists ? snap.data().tokens || [] : [];
    for (const t of list) {
      tokens.push(t);
      owner[t] = uid;
    }
  }
  if (tokens.length === 0) return;

  const res = await messaging.sendEachForMulticast({
    tokens,
    notification: { title, body },
    data, // valores como texto
    android: { priority: 'high' },
  });
  console.log(`📨 "${title}" -> ${res.successCount} enviada(s), ${res.failureCount} fallida(s)`);

  // Limpia tokens que ya no existen
  const bad = {};
  res.responses.forEach((r, i) => {
    const code = r.error && r.error.code;
    if (!r.success && (code === 'messaging/registration-token-not-registered' || code === 'messaging/invalid-registration-token')) {
      const t = tokens[i];
      (bad[owner[t]] = bad[owner[t]] || []).push(t);
    }
  });
  for (const [uid, list] of Object.entries(bad)) {
    await db.collection('fcmTokens').doc(uid).update({
      tokens: FieldValue.arrayRemove(...list),
    });
  }
}

/** Escucha una consulta y llama a handler solo con los cambios NUEVOS (ignora la carga inicial). */
function listen(name, query, handler) {
  let first = true;
  query.onSnapshot(
    (snap) => {
      if (first) {
        first = false;
        return;
      }
      snap.docChanges().forEach((c) => handler(c).catch((e) => console.error(`Error en ${name}:`, e)));
    },
    (err) => console.error(`Error escuchando ${name}:`, err.message)
  );
  console.log(`👂 Escuchando ${name}...`);
}

// 1) Invitación nueva o reenviada -> avisa a la persona invitada
listen('invitaciones', db.collection('invitations'), async (c) => {
  if (c.type === 'removed') return;
  const inv = c.doc.data();
  if (inv.status !== 'pending') return;
  const q = await db.collection('users').where('email', '==', inv.toEmail).limit(1).get();
  if (q.empty) return; // aún no se registra: la verá al entrar
  await sendToUsers([q.docs[0].id], 'Nueva invitación',
    `${inv.fromName} te invitó a "${inv.groupName}"`, { type: 'invitation' });
});

// 2) Gasto nuevo -> avisa a los demás integrantes del grupo
listen('gastos', db.collectionGroup('expenses'), async (c) => {
  if (c.type !== 'added') return;
  const e = c.doc.data();
  const gid = c.doc.ref.parent.parent.id;
  const g = (await db.collection('groups').doc(gid).get()).data();
  if (!g) return;
  const payerDoc = await db.collection('users').doc(e.paidBy).get();
  const payer = payerDoc.exists ? payerDoc.data().name : 'Alguien';
  const targets = (g.memberIds || []).filter((id) => id !== e.paidBy);
  await sendToUsers(targets, g.name,
    `${payer} registró "${e.title}" por ${money(e.amount)}`, { type: 'expense', groupId: gid });
});

// 3) Pago registrado -> avisa a quien recibe el pago
listen('pagos', db.collectionGroup('payments'), async (c) => {
  if (c.type !== 'added') return;
  const p = c.doc.data();
  const gid = c.doc.ref.parent.parent.id;
  const fromDoc = await db.collection('users').doc(p.fromId).get();
  const from = fromDoc.exists ? fromDoc.data().name : 'Alguien';
  await sendToUsers([p.toId], 'Pago registrado',
    `${from} registró un pago de ${money(p.amount)} para ti`, { type: 'payment', groupId: gid });
});

console.log('✅ Notificador de SplitFlow en marcha. Déjalo abierto.');
