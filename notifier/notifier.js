// Servicio de notificaciones GRATIS para SplitFlow (Android).
// Corre en tu computadora con Node.js y escucha Firestore en tiempo real.
// Mientras esté corriendo, envía los avisos aunque la app esté cerrada.
//
// Uso:  node notifier.js     (déjalo abierto; Ctrl+C para detenerlo)

const { initializeApp, cert } = require('firebase-admin/app');
const { getFirestore, FieldValue, Timestamp } = require('firebase-admin/firestore');
const { getAuth } = require('firebase-admin/auth');
const { getMessaging } = require('firebase-admin/messaging');
const serviceAccount = require('./serviceAccountKey.json'); // NO lo subas a GitHub

initializeApp({ credential: cert(serviceAccount) });
const db = getFirestore();
const messaging = getMessaging();
const auth = getAuth();

const money = (n) => '$' + Number(n).toLocaleString('es-MX', { maximumFractionDigits: 2 });

/** Envía una notificación a todos los celulares de los usuarios indicados. */
async function sendToUsers(uids, title, body, data = {}) {
  const tokens = [];
  const owner = {};
  for (const uid of uids) {
    // Si la persona apagó sus notificaciones, no se le envía nada.
    const prof = await db.collection('users').doc(uid).get();
    if (prof.exists && prof.data().notificationsOn === false) continue;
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

// 5) Reporte nuevo -> avisa a los administradores de la app
listen('reportes', db.collection('reports'), async (c) => {
  if (c.type === 'added') {
    const r = c.doc.data();
    if (r.status !== 'open') return;
    const admins = await db.collection('users').where('role', '==', 'admin').get();
    await sendToUsers(admins.docs.map((d) => d.id), 'Nuevo reporte',
      `${r.reporterName} reportó a ${r.reportedName} (${r.groupName})`, { type: 'report' });
  } else if (c.type === 'modified') {
    // 6) Reporte atendido -> avisa a quien lo envió
    const r = c.doc.data();
    if (r.status === 'open') return;
    const note = r.resolution ? `: ${r.resolution}` : '';
    await sendToUsers([r.reporterId], 'Reporte atendido',
      `Tu reporte sobre ${r.reportedName} fue ${r.status === 'dismissed' ? 'descartado' : 'resuelto'}${note}`, { type: 'report' });
  }
});

// 7) Solicitudes de salida del grupo
listen('solicitudes de salida', db.collection('leaveRequests'), async (c) => {
  const l = c.doc.data();
  if (c.type === 'removed') return;
  if (l.status === 'pending') {
    const g = (await db.collection('groups').doc(l.groupId).get()).data();
    if (!g) return;
    await sendToUsers([g.organizerId], l.groupName,
      `${l.userName} pidió salirse del grupo`, { type: 'leave', groupId: l.groupId });
  } else {
    await sendToUsers([l.userId], l.groupName,
      l.status === 'approved' ? 'Tu solicitud de salida fue aprobada' : 'Tu solicitud de salida fue rechazada',
      { type: 'leave', groupId: l.groupId });
  }
});

// 4) Eliminación completa de cuentas (la pide el administrador desde la app)
async function purgeUser(uid, email) {
  console.log(`🗑️  Eliminando cuenta ${email || uid}...`);

  // a) Cuenta de acceso (Authentication): ya no podrá iniciar sesión.
  //    Los invitados sin cuenta no tienen, por eso se ignora "user-not-found".
  try {
    await auth.deleteUser(uid);
  } catch (e) {
    if (e.code !== 'auth/user-not-found') throw e;
  }

  // b) Gastos: se borran los que pagó; en los que solo participó se le quita su parte.
  const exps = await db.collectionGroup('expenses').get();
  for (const d of exps.docs) {
    const e = d.data();
    if (e.paidBy === uid) {
      await d.ref.delete();
    } else if (e.shares && e.shares[uid] !== undefined) {
      const rest = { ...e.shares };
      delete rest[uid];
      if (Object.keys(rest).length === 0) {
        await d.ref.delete();
      } else {
        const amount = Object.values(rest).reduce((s, v) => s + Number(v), 0);
        await d.ref.update({ shares: rest, amount });
      }
    }
  }

  // c) Pagos en los que participó
  const pays = await db.collectionGroup('payments').get();
  for (const d of pays.docs) {
    const p = d.data();
    if (p.fromId === uid || p.toId === uid) await d.ref.delete();
  }

  // d) Invitaciones enviadas o recibidas
  const sent = await db.collection('invitations').where('fromId', '==', uid).get();
  const got = email ? await db.collection('invitations').where('toEmail', '==', email).get() : { docs: [] };
  for (const d of [...sent.docs, ...got.docs]) await d.ref.delete();

  // d2) Reportes y solicitudes de salida relacionados
  for (const col of [['reports', 'reportedId'], ['reports', 'reporterId'], ['leaveRequests', 'userId']]) {
    const q = await db.collection(col[0]).where(col[1], '==', uid).get();
    for (const d of q.docs) await d.ref.delete();
  }

  // e) Grupos: sale de todos; si era organizador, pasa al siguiente integrante con cuenta,
  //    y si no queda nadie, el grupo se elimina completo.
  const groups = await db.collection('groups').get();
  for (const g of groups.docs) {
    const data = g.data();
    const members = data.memberIds || [];
    if (!members.includes(uid) && data.organizerId !== uid) continue;
    const rest = members.filter((m) => m !== uid);
    if (data.organizerId === uid) {
      let next = null;
      for (const m of rest) {
        const u = await db.collection('users').doc(m).get();
        if (u.exists && u.data().guest !== true) {
          next = m;
          break;
        }
      }
      if (!next) {
        await db.recursiveDelete(g.ref);
        continue;
      }
      await g.ref.update({ memberIds: rest, organizerId: next });
    } else {
      await g.ref.update({ memberIds: rest });
    }
  }

  // f) Perfil y tokens de notificaciones
  await db.collection('fcmTokens').doc(uid).delete();
  await db.collection('users').doc(uid).delete();
}

// Procesa las solicitudes pendientes (también las que quedaron mientras estaba apagado)
db.collection('userDeletions')
  .where('status', '==', 'pending')
  .onSnapshot(
    (snap) =>
      snap.docChanges().forEach((c) => {
        if (c.type !== 'added') return;
        const uid = c.doc.id;
        const email = String(c.doc.data().email || '').toLowerCase();
        purgeUser(uid, email)
          .then(() => c.doc.ref.update({ status: 'done', doneAt: Timestamp.now() }))
          .then(() => console.log('✅ Cuenta eliminada por completo:', email || uid))
          .catch((e) => console.error('Error eliminando cuenta:', e));
      }),
    (err) => console.error('Error escuchando eliminaciones:', err.message)
  );
console.log('👂 Escuchando eliminaciones de cuentas...');

console.log('✅ Notificador de SplitFlow en marcha. Déjalo abierto.');
