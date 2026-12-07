import 'dart:async';
import 'dart:math' as math;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../models/models.dart';
import 'push_service.dart';

/// ============================================================
///  AppRepository (versión Firebase)
///  - Auth: Firebase Authentication (correo/contraseña)
///  - Datos: Cloud Firestore
///  Mantiene listas en memoria sincronizadas en tiempo real con
///  Firestore, así las pantallas siguen funcionando igual.
///
///  Estructura en Firestore:
///   users/{uid}                  nombre, correo, rol, guest, createdAt
///   groups/{gid}                 nombre, descripción, icono, organizerId, memberIds[]
///   groups/{gid}/expenses/{id}   gastos
///   groups/{gid}/payments/{id}   pagos
/// ============================================================
class AppRepository extends ChangeNotifier {
  AppRepository._();
  static final AppRepository instance = AppRepository._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final fb.FirebaseAuth _auth = fb.FirebaseAuth.instance;

  final List<AppUser> users = [];
  final List<Group> groups = [];
  final List<Expense> expenses = [];
  final List<Payment> payments = [];
  final List<AppNotification> notifications = []; // solo locales
  final List<Invitation> incoming = []; // invitaciones que me enviaron
  final List<Invitation> outgoing = []; // invitaciones que envié
  final List<UserReport> reports = []; // admin: todos; organizador: los que envió
  final List<LeaveRequest> leaveRequests = [];
  List<UserReport> get openReports =>
      reports.where((r) => r.status == ReportStatus.open).toList();
  List<Invitation> get pendingIncoming =>
      incoming.where((i) => i.status == InviteStatus.pending).toList();

  AppUser? currentUser;
  /// Preferencia de notificaciones de la cuenta (se guarda en Firestore).
  bool get notificationsOn => me.notificationsOn;
  ThemeMode themeMode = ThemeMode.light;
  String? lastError;

  static final AppUser _guest = AppUser(id: 'guest', name: 'Invitado', email: '');
  AppUser get me => currentUser ?? _guest;

  StreamSubscription? _usersSub;
  StreamSubscription? _groupsSub;
  StreamSubscription? _inSub;
  StreamSubscription? _outSub;
  StreamSubscription? _repSub;
  final Map<String, List<StreamSubscription>> _groupSubs = {};
  int _seq = 0;

  void _err(Object e) {
    lastError = e.toString();
    debugPrint('Firestore error: $e');
  }

  // ------------------------------------------------------------------
  //  SESIÓN
  // ------------------------------------------------------------------
  Future<bool> restoreSession() async {
    final fu = _auth.currentUser;
    if (fu == null) return false;
    try {
      await _startSession(fu);
      return true;
    } catch (e) {
      _err(e);
      return false;
    }
  }

  Future<String?> login(String email, String password) async {
    try {
      final c = await _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
      await _startSession(c.user!);
      return null;
    } on fb.FirebaseAuthException catch (e) {
      return _authMsg(e);
    } on _AccountDeleted {
      return 'Esta cuenta fue eliminada por el administrador';
    } on _AccountBlocked catch (e) {
      return e.message;
    } catch (e) {
      return 'Error: $e';
    }
  }

  Future<String?> register(String name, String email, String password) async {
    try {
      final c = await _auth.createUserWithEmailAndPassword(email: email.trim(), password: password);
      final u = c.user!;
      await u.updateDisplayName(name.trim());
      await _db.collection('users').doc(u.uid).set({
        'name': name.trim(),
        'email': email.trim().toLowerCase(),
        'role': 'member',
        'guest': false,
        'createdAt': Timestamp.now(),
      });
      await _startSession(u);
      return null;
    } on fb.FirebaseAuthException catch (e) {
      return _authMsg(e);
    } on _AccountDeleted {
      return 'Esta cuenta fue eliminada por el administrador';
    } on _AccountBlocked catch (e) {
      return e.message;
    } catch (e) {
      return 'Error: $e';
    }
  }

  /// Inicio de sesión con Google (Android y web) usando Firebase Auth.
  Future<({String? error, bool isNew})> loginWithGoogle() async {
  try {
    fb.UserCredential cred;
    if (kIsWeb) {
      final provider = fb.GoogleAuthProvider();
      cred = await _auth.signInWithPopup(provider);
    } else {
      final signIn = GoogleSignIn.instance;
      await signIn.initialize(
        serverClientId:
            '528957627653-s7lkpatlpbv6di6kh319tm44p721aacd.apps.googleusercontent.com',
      );
      final googleUser = await signIn.authenticate();
      final idToken = googleUser.authentication.idToken;
      final credential = fb.GoogleAuthProvider.credential(idToken: idToken);
      cred = await _auth.signInWithCredential(credential);
    }

    final user = cred.user;
    if (user == null) return (error: 'No se pudo iniciar sesión', isNew: false);
    await _startSession(user);
    return (error: null, isNew: cred.additionalUserInfo?.isNewUser ?? false);
  } on GoogleSignInException catch (e) {
    if (e.code == GoogleSignInExceptionCode.canceled) {
      return (error: 'Inicio de sesión cancelado', isNew: false);
    }
    return (error: 'Error de Google Sign-In (${e.code.name})', isNew: false);
  } on fb.FirebaseAuthException catch (e) {
    if (e.code == 'popup-closed-by-user' ||
        e.code == 'canceled' ||
        e.code == 'web-context-canceled') {
      return (error: 'Inicio de sesión cancelado', isNew: false);
    }
    return (error: _authMsg(e), isNew: false);
  } on _AccountDeleted {
    return (error: 'Esta cuenta fue eliminada por el administrador', isNew: false);
  } on _AccountBlocked catch (e) {
    return (error: e.message, isNew: false);
  } catch (e) {
    return (error: 'Error: $e', isNew: false);
  }
}

  Future<String?> sendRecovery(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return null;
    } on fb.FirebaseAuthException catch (e) {
      return _authMsg(e);
    } on _AccountDeleted {
      return 'Esta cuenta fue eliminada por el administrador';
    } on _AccountBlocked catch (e) {
      return e.message;
    } catch (e) {
      return 'Error: $e';
    }
  }

  String _authMsg(fb.FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Correo o contraseña incorrectos';
      case 'invalid-email':
        return 'Correo no válido';
      case 'email-already-in-use':
        return 'Ese correo ya está registrado';
      case 'weak-password':
        return 'La contraseña es muy débil (mínimo 6 caracteres)';
      case 'network-request-failed':
        return 'Sin conexión a internet';
      case 'too-many-requests':
        return 'Demasiados intentos. Intenta más tarde';
      default:
        return 'Error de autenticación (${e.code})';
    }
  }

  Future<void> _startSession(fb.User fu) async {
    _stopAll();
    // Si el administrador eliminó esta cuenta, no se permite entrar.
    final deleted = await _db.collection('userDeletions').doc(fu.uid).get();
    if (deleted.exists) {
      await _auth.signOut();
      throw _AccountDeleted();
    }
    // Si el administrador bloqueó la cuenta, no se permite entrar.
    final mine = await _db.collection('users').doc(fu.uid).get();
    if (mine.exists && mine.data()?['status'] == 'blocked') {
      final reason = (mine.data()?['blockReason'] ?? '').toString();
      await _auth.signOut();
      throw _AccountBlocked(reason);
    }
    // Asegura que exista su documento de usuario
    final ref = _db.collection('users').doc(fu.uid);
    final snap = await ref.get();
    if (!snap.exists) {
      await ref.set({
        'name': fu.displayName ?? (fu.email ?? 'Usuario').split('@').first,
        'email': (fu.email ?? '').toLowerCase(),
        'role': 'member',
        'guest': false,
        'createdAt': Timestamp.now(),
      });
    }
    // Escucha usuarios y espera la primera carga
    final first = Completer<void>();
    _usersSub = _db.collection('users').snapshots().listen((s) {
      _applyUsers(s);
      if (!first.isCompleted) first.complete();
    }, onError: (Object e) {
      _err(e);
      if (!first.isCompleted) first.complete();
    });
    await first.future;
    currentUser = _findUser(fu.uid);

    // Escucha invitaciones recibidas y enviadas
    final myEmail = (me.email.isNotEmpty ? me.email : (fu.email ?? '')).toLowerCase();
    if (myEmail.isNotEmpty) {
      _inSub = _db
          .collection('invitations')
          .where('toEmail', isEqualTo: myEmail)
          .snapshots()
          .listen((s) => _applyInvites(incoming, s), onError: _err);
    }
    _outSub = _db
        .collection('invitations')
        .where('fromId', isEqualTo: fu.uid)
        .snapshots()
        .listen((s) => _applyInvites(outgoing, s), onError: _err);

    // Reportes: el administrador ve todos; los demás solo los que enviaron
    final Query<Map<String, dynamic>> rq = me.role == UserRole.admin
        ? _db.collection('reports')
        : _db.collection('reports').where('reporterId', isEqualTo: fu.uid);
    _repSub = rq.snapshots().listen(_applyReports, onError: _err);

    // Escucha grupos
    Query<Map<String, dynamic>> q = _db.collection('groups');
    if (me.role != UserRole.admin) {
      q = q.where('memberIds', arrayContains: fu.uid);
    }
    _groupsSub = q.snapshots().listen(_applyGroups, onError: _err);
    PushService.instance.register(fu.uid).catchError(_err); // token para notificaciones
    notifyListeners();
  }

  void _stopAll() {
    _usersSub?.cancel();
    _groupsSub?.cancel();
    _inSub?.cancel();
    _outSub?.cancel();
    _repSub?.cancel();
    for (final l in _groupSubs.values) {
      for (final s in l) {
        s.cancel();
      }
    }
    _groupSubs.clear();
    users.clear();
    groups.clear();
    expenses.clear();
    payments.clear();
    incoming.clear();
    outgoing.clear();
    reports.clear();
    leaveRequests.clear();
  }

  void logout() {
    final uid = currentUser?.id;
    _stopAll();
    currentUser = null;
    notifications.clear();
    notifyListeners();
    () async {
      if (uid != null) {
        try {
          await PushService.instance.unregister(uid);
        } catch (e) {
          _err(e);
        }
      }
      await _auth.signOut();
    }();
  }

  // ------------------------------------------------------------------
  //  SINCRONIZACIÓN (Firestore -> listas en memoria, actualizando EN SITIO)
  // ------------------------------------------------------------------
  T _enum<T extends Enum>(List<T> values, dynamic name, T fallback) {
    for (final v in values) {
      if (v.name == name) return v;
    }
    return fallback;
  }

  DateTime _date(dynamic v) => v is Timestamp ? v.toDate() : DateTime.now();

  AppUser? _findUser(String id) {
    for (final u in users) {
      if (u.id == id) return u;
    }
    return null;
  }

  void _applyUsers(QuerySnapshot<Map<String, dynamic>> s) {
    final ids = <String>{};
    for (final d in s.docs) {
      ids.add(d.id);
      final m = d.data();
      final name = (m['name'] ?? '').toString();
      final email = (m['email'] ?? '').toString();
      final role = _enum(UserRole.values, m['role'], UserRole.member);
      final isGuest = m['guest'] == true;
      final isBlocked = m['status'] == 'blocked';
      final blockReason = (m['blockReason'] ?? '').toString();
      final notifOn = m['notificationsOn'] != false;
      final u = _findUser(d.id);
      if (u == null) {
        users.add(AppUser(id: d.id, name: name, email: email, role: role, guest: isGuest, blocked: isBlocked, blockReason: blockReason, notificationsOn: notifOn, createdAt: _date(m['createdAt'])));
      } else {
        u.name = name;
        u.email = email;
        u.role = role;
        u.guest = isGuest;
        u.blocked = isBlocked;
        u.blockReason = blockReason;
        u.notificationsOn = notifOn;
      }
    }
    users.removeWhere((u) => !ids.contains(u.id));
    currentUser = _findUser(currentUser?.id ?? _auth.currentUser?.uid ?? '') ?? currentUser;
    notifyListeners();
  }

  void _applyInvites(List<Invitation> target, QuerySnapshot<Map<String, dynamic>> s) {
    final list = s.docs.map((d) {
      final m = d.data();
      return Invitation(
        id: d.id,
        groupId: (m['groupId'] ?? '').toString(),
        groupName: (m['groupName'] ?? '').toString(),
        fromId: (m['fromId'] ?? '').toString(),
        fromName: (m['fromName'] ?? '').toString(),
        toEmail: (m['toEmail'] ?? '').toString(),
        status: _enum(InviteStatus.values, m['status'], InviteStatus.pending),
        createdAt: _date(m['createdAt']),
      );
    }).toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    target
      ..clear()
      ..addAll(list);
    notifyListeners();
  }

  void _applyGroups(QuerySnapshot<Map<String, dynamic>> s) {
    final ids = <String>{};
    for (final d in s.docs) {
      ids.add(d.id);
      final m = d.data();
      final members = (m['memberIds'] as List? ?? []).map((e) => e.toString()).toList();
      final name = (m['name'] ?? '').toString();
      final desc = (m['description'] ?? '').toString();
      final icon = (m['iconIndex'] as num?)?.toInt() ?? 0;
      final org = (m['organizerId'] ?? '').toString();
      final g = groupById(d.id);
      if (g == null) {
        groups.add(Group(id: d.id, name: name, description: desc, iconIndex: icon, organizerId: org, memberIds: members));
      } else {
        g.name = name;
        g.description = desc;
        g.iconIndex = icon;
        g.organizerId = org;
        g.memberIds
          ..clear()
          ..addAll(members);
      }
      _watchGroup(d.id);
    }
    final removed = groups.where((g) => !ids.contains(g.id)).toList();
    for (final g in removed) {
      groups.remove(g);
      final subs = _groupSubs.remove(g.id);
      if (subs != null) {
        for (final x in subs) {
          x.cancel();
        }
      }
      expenses.removeWhere((e) => e.groupId == g.id);
      payments.removeWhere((p) => p.groupId == g.id);
      leaveRequests.removeWhere((l) => l.groupId == g.id);
    }
    notifyListeners();
  }

  void _watchGroup(String gid) {
    if (_groupSubs.containsKey(gid)) return;
    final ref = _db.collection('groups').doc(gid);
    final g = groupById(gid);
    // El organizador ve todas las solicitudes del grupo; los demás solo la suya.
    final Query<Map<String, dynamic>> lq = (g != null && canManage(g))
        ? _db.collection('leaveRequests').where('groupId', isEqualTo: gid)
        : _db.collection('leaveRequests').where('groupId', isEqualTo: gid).where('userId', isEqualTo: me.id);
    _groupSubs[gid] = [
      ref.collection('expenses').snapshots().listen((s) => _applyExpenses(gid, s), onError: _err),
      ref.collection('payments').snapshots().listen((s) => _applyPayments(gid, s), onError: _err),
      lq.snapshots().listen((s) => _applyLeaves(gid, s), onError: _err),
    ];
  }

  void _applyExpenses(String gid, QuerySnapshot<Map<String, dynamic>> s) {
    final ids = <String>{};
    for (final d in s.docs) {
      ids.add(d.id);
      final m = d.data();
      final shares = (m['shares'] as Map? ?? {}).map((k, v) => MapEntry(k.toString(), (v as num).toDouble()));
      final method = _enum(SplitMethod.values, m['method'], SplitMethod.equal);
      final cat = _enum(ExpenseCategory.values, m['category'], ExpenseCategory.otros);
      Expense? e;
      for (final x in expenses) {
        if (x.id == d.id) {
          e = x;
          break;
        }
      }
      if (e == null) {
        expenses.add(Expense(
          id: d.id,
          groupId: gid,
          title: (m['title'] ?? '').toString(),
          amount: (m['amount'] as num?)?.toDouble() ?? 0,
          paidBy: (m['paidBy'] ?? '').toString(),
          method: method,
          category: cat,
          shares: shares,
          date: _date(m['date']),
        ));
      } else {
        e.title = (m['title'] ?? '').toString();
        e.amount = (m['amount'] as num?)?.toDouble() ?? 0;
        e.paidBy = (m['paidBy'] ?? '').toString();
        e.method = method;
        e.category = cat;
        e.shares = shares;
        e.date = _date(m['date']);
      }
    }
    expenses.removeWhere((e) => e.groupId == gid && !ids.contains(e.id));
    notifyListeners();
  }

  void _applyPayments(String gid, QuerySnapshot<Map<String, dynamic>> s) {
    payments.removeWhere((p) => p.groupId == gid);
    for (final d in s.docs) {
      final m = d.data();
      payments.add(Payment(
        id: d.id,
        groupId: gid,
        fromId: (m['fromId'] ?? '').toString(),
        toId: (m['toId'] ?? '').toString(),
        amount: (m['amount'] as num?)?.toDouble() ?? 0,
        date: _date(m['date']),
      ));
    }
    notifyListeners();
  }

  // ------------------------------------------------------------------
  //  UTILIDADES
  // ------------------------------------------------------------------
  Map<String, double> equalShares(double amount, List<String> ids) {
    if (ids.isEmpty) return {};
    final each = amount / ids.length;
    return {for (final id in ids) id: each};
  }

  Group? groupById(String id) {
    for (final g in groups) {
      if (g.id == id) return g;
    }
    return null;
  }

  AppUser userById(String id) =>
      _findUser(id) ?? AppUser(id: id, name: 'Desconocido', email: '');

  List<AppUser> membersOf(Group g) => [for (final id in g.memberIds) userById(id)];

  List<Group> groupsOf(AppUser u) {
    if (u.role == UserRole.admin) return List.of(groups);
    return groups.where((g) => g.memberIds.contains(u.id)).toList();
  }

  bool canManage(Group g) => me.role == UserRole.admin || g.organizerId == me.id;
  bool canCreateGroups() => me.role != UserRole.member;
  String roleInGroup(Group g, String userId) => g.organizerId == userId ? 'Organizador' : 'Miembro';

  void setRole(UserRole role) {
    if (role == UserRole.admin) return; // el admin se asigna desde la consola de Firebase
    me.role = role;
    _db.collection('users').doc(me.id).update({'role': role.name}).catchError(_err);
    notifyListeners();
  }

  void updateProfile(String name, String email) {
    me.name = name.trim();
    me.email = email.trim();
    _db.collection('users').doc(me.id).update({'name': me.name, 'email': me.email.toLowerCase()}).catchError(_err);
    _auth.currentUser?.updateDisplayName(me.name);
    notifyListeners();
  }

  // ------------------------------------------------------------------
  //  GRUPOS E INTEGRANTES
  // ------------------------------------------------------------------
  Group createGroup(String name, String description, int iconIndex) {
    final ref = _db.collection('groups').doc();
    final g = Group(
      id: ref.id,
      name: name.trim(),
      description: description.trim(),
      iconIndex: iconIndex,
      organizerId: me.id,
      memberIds: [me.id],
    );
    ref.set({
      'name': g.name,
      'description': g.description,
      'iconIndex': g.iconIndex,
      'organizerId': me.id,
      'memberIds': [me.id],
      'createdAt': Timestamp.now(),
    }).catchError(_err);
    _notify('Nuevo grupo creado: ${g.name}', NotifType.group);
    return g;
  }

  void deleteGroup(Group g) {
    final gref = _db.collection('groups').doc(g.id);
    final batch = _db.batch();
    for (final e in expenses.where((e) => e.groupId == g.id)) {
      batch.delete(gref.collection('expenses').doc(e.id));
    }
    for (final p in payments.where((p) => p.groupId == g.id)) {
      batch.delete(gref.collection('payments').doc(p.id));
    }
    batch.delete(gref);
    batch.commit().catchError(_err);
  }

  /// Invita por correo (la persona debe aceptar) o agrega un invitado sin cuenta
  /// si solo se escribe un nombre.
  ({bool ok, String message}) invite(Group g, String query) {
    final q = query.trim();
    if (q.isEmpty) return (ok: false, message: 'Escribe un correo o nombre');

    AppUser? found;
    for (final u in users) {
      if (u.email.toLowerCase() == q.toLowerCase() || u.name.toLowerCase() == q.toLowerCase()) {
        found = u;
        break;
      }
    }
    if (found != null && g.memberIds.contains(found.id)) {
      return (ok: false, message: '${found.name} ya está en el grupo');
    }
    // Invitado sin cuenta que ya existe: se agrega directo
    if (found != null && found.guest) {
      _addToGroup(g, found.id);
      return (ok: true, message: '${found.name} agregado al grupo');
    }

    String email = '';
    if (found != null) {
      email = found.email.toLowerCase();
    } else if (q.contains('@')) {
      email = q.toLowerCase();
    }

    // Solo nombre y no existe: crear invitado sin cuenta
    if (email.isEmpty) {
      final ref = _db.collection('users').doc();
      ref.set({
        'name': q,
        'email': '',
        'role': 'member',
        'guest': true,
        'createdAt': Timestamp.now(),
      }).catchError(_err);
      _addToGroup(g, ref.id);
      return (ok: true, message: '$q agregado como invitado (sin cuenta)');
    }

    if (email == me.email.toLowerCase()) {
      return (ok: false, message: 'No puedes invitarte a ti mismo');
    }
    final id = '${g.id}_$email';
    for (final i in outgoing) {
      if (i.id == id && i.status == InviteStatus.pending) {
        return (ok: false, message: 'Ya hay una invitación pendiente para ese correo');
      }
    }
    _db.collection('invitations').doc(id).set({
      'groupId': g.id,
      'groupName': g.name,
      'fromId': me.id,
      'fromName': me.name,
      'toEmail': email,
      'status': 'pending',
      'createdAt': Timestamp.now(),
    }).catchError(_err);
    return (ok: true, message: 'Invitación enviada a $email');
  }

  void _addToGroup(Group g, String userId) {
    _db.collection('groups').doc(g.id).update({
      'memberIds': FieldValue.arrayUnion([userId]),
    }).catchError(_err);
  }

  void acceptInvitation(Invitation inv) {
    final batch = _db.batch();
    batch.update(_db.collection('groups').doc(inv.groupId), {
      'memberIds': FieldValue.arrayUnion([me.id]),
    });
    batch.update(_db.collection('invitations').doc(inv.id), {'status': 'accepted'});
    batch.commit().catchError(_err);
  }

  void rejectInvitation(Invitation inv) {
    _db.collection('invitations').doc(inv.id).update({'status': 'rejected'}).catchError(_err);
  }

  void cancelInvitation(Invitation inv) {
    _db.collection('invitations').doc(inv.id).delete().catchError(_err);
  }

  String? removeMember(Group g, String userId) {
    if (g.organizerId == userId) return 'No puedes eliminar al organizador';
    _db.collection('groups').doc(g.id).update({
      'memberIds': FieldValue.arrayRemove([userId]),
    }).catchError(_err);
    return null;
  }

  void updateMember(Group g, AppUser u, String name, bool makeOrganizer) {
    if (name.trim() != u.name) {
      u.name = name.trim();
      _db.collection('users').doc(u.id).update({'name': u.name}).catchError(_err);
    }
    if (makeOrganizer && g.organizerId != u.id) {
      g.organizerId = u.id;
      _db.collection('groups').doc(g.id).update({'organizerId': u.id}).catchError(_err);
    }
    notifyListeners();
  }

  // ------------------------------------------------------------------
  //  GASTOS
  // ------------------------------------------------------------------
  List<Expense> expensesOf(String groupId) {
    final l = expenses.where((e) => e.groupId == groupId).toList();
    l.sort((a, b) => b.date.compareTo(a.date));
    return l;
  }

  Map<String, dynamic> _expMap({
    required String title,
    required double amount,
    required String paidBy,
    required SplitMethod method,
    required ExpenseCategory category,
    required Map<String, double> shares,
  }) =>
      {
        'title': title.trim(),
        'amount': amount,
        'paidBy': paidBy,
        'method': method.name,
        'category': category.name,
        'shares': shares,
      };

  void addExpense({
    required Group group,
    required String title,
    required double amount,
    required String paidBy,
    required SplitMethod method,
    required ExpenseCategory category,
    required Map<String, double> shares,
  }) {
    final map = _expMap(title: title, amount: amount, paidBy: paidBy, method: method, category: category, shares: shares)
      ..['date'] = Timestamp.now();
    _db.collection('groups').doc(group.id).collection('expenses').doc().set(map).catchError(_err);
    _notify('Nuevo gasto agregado: ${title.trim()}', NotifType.expense);
  }

  void updateExpense(
    Expense e, {
    required String title,
    required double amount,
    required String paidBy,
    required SplitMethod method,
    required ExpenseCategory category,
    required Map<String, double> shares,
  }) {
    final map = _expMap(title: title, amount: amount, paidBy: paidBy, method: method, category: category, shares: shares);
    _db.collection('groups').doc(e.groupId).collection('expenses').doc(e.id).update(map).catchError(_err);
  }

  void deleteExpense(Expense e) {
    _db.collection('groups').doc(e.groupId).collection('expenses').doc(e.id).delete().catchError(_err);
  }

  // ------------------------------------------------------------------
  //  BALANCE, DEUDAS Y PAGOS
  // ------------------------------------------------------------------
  List<Payment> paymentsOf(String groupId) {
    final l = payments.where((p) => p.groupId == groupId).toList();
    l.sort((a, b) => b.date.compareTo(a.date));
    return l;
  }

  Map<String, double> balances(Group g) {
    final map = <String, double>{for (final id in g.memberIds) id: 0.0};
    for (final e in expensesOf(g.id)) {
      map[e.paidBy] = (map[e.paidBy] ?? 0) + e.amount;
      e.shares.forEach((id, v) => map[id] = (map[id] ?? 0) - v);
    }
    for (final p in paymentsOf(g.id)) {
      map[p.fromId] = (map[p.fromId] ?? 0) + p.amount;
      map[p.toId] = (map[p.toId] ?? 0) - p.amount;
    }
    map.removeWhere((id, _) => !g.memberIds.contains(id));
    return map;
  }

  List<Debt> debts(Group g) {
    final b = balances(g);
    final creditors = <_Bal>[];
    final debtors = <_Bal>[];
    b.forEach((id, v) {
      if (v > 0.01) creditors.add(_Bal(id, v));
      if (v < -0.01) debtors.add(_Bal(id, -v));
    });
    creditors.sort((a, c) => c.v.compareTo(a.v));
    debtors.sort((a, c) => c.v.compareTo(a.v));
    final res = <Debt>[];
    int i = 0, j = 0;
    while (i < debtors.length && j < creditors.length) {
      final amt = math.min(debtors[i].v, creditors[j].v);
      res.add(Debt(fromId: debtors[i].id, toId: creditors[j].id, amount: amt));
      debtors[i].v -= amt;
      creditors[j].v -= amt;
      if (debtors[i].v < 0.01) i++;
      if (creditors[j].v < 0.01) j++;
    }
    return res;
  }

  void registerPayment(Group g, String fromId, String toId, double amount) {
    _db.collection('groups').doc(g.id).collection('payments').doc().set({
      'fromId': fromId,
      'toId': toId,
      'amount': amount,
      'date': Timestamp.now(),
    }).catchError(_err);
    _notify(
        'Pago registrado de ${userById(fromId).name.split(' ').first} a ${userById(toId).name.split(' ').first}',
        NotifType.payment);
  }

  ({double owe, double owed}) userTotals(String uid) {
    double owe = 0, owed = 0;
    for (final g in groups.where((g) => g.memberIds.contains(uid))) {
      final v = balances(g)[uid] ?? 0;
      if (v < 0) owe += -v;
      if (v > 0) owed += v;
    }
    return (owe: owe, owed: owed);
  }

  double paidByUser(Group g, String uid) =>
      expensesOf(g.id).where((e) => e.paidBy == uid).fold(0.0, (s, e) => s + e.amount);

  // ------------------------------------------------------------------
  //  ESTADÍSTICAS
  // ------------------------------------------------------------------
  List<Expense> _expensesFor(List<Group> gs) {
    final ids = gs.map((g) => g.id).toSet();
    return expenses.where((e) => ids.contains(e.groupId)).toList();
  }

  double totalSpent(List<Group> gs) => _expensesFor(gs).fold(0.0, (s, e) => s + e.amount);

  Map<ExpenseCategory, double> byCategory(List<Group> gs) {
    final m = <ExpenseCategory, double>{};
    for (final e in _expensesFor(gs)) {
      m[e.category] = (m[e.category] ?? 0) + e.amount;
    }
    return m;
  }

  List<MapEntry<String, double>> monthly(List<Group> gs, {int months = 6}) {
    final now = DateTime.now();
    final list = _expensesFor(gs);
    final res = <MapEntry<String, double>>[];
    const names = ['Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun', 'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'];
    for (int i = months - 1; i >= 0; i--) {
      final d = DateTime(now.year, now.month - i, 1);
      final total = list
          .where((e) => e.date.year == d.year && e.date.month == d.month)
          .fold(0.0, (s, e) => s + e.amount);
      res.add(MapEntry(names[d.month - 1], total));
    }
    return res;
  }

  // ------------------------------------------------------------------
  //  NOTIFICACIONES (locales), AJUSTES Y ADMIN
  // ------------------------------------------------------------------
  void _notify(String title, NotifType type) {
    if (!notificationsOn) return;
    notifications.insert(0, AppNotification(id: 'n${_seq++}', title: title, type: type, date: DateTime.now()));
    notifyListeners();
  }

  void clearNotifications() {
    notifications.clear();
    notifyListeners();
  }

  /// Activa o desactiva los avisos de esta cuenta (celular y actividad en la app).
  /// Se guarda en el perfil, así que se conserva al cerrar la app y el notificador la respeta.
  Future<String?> setNotificationsOn(bool v) async {
    final prev = me.notificationsOn;
    me.notificationsOn = v;
    notifyListeners();
    try {
      await _db.collection('users').doc(me.id).update({'notificationsOn': v});
      return null;
    } catch (e) {
      me.notificationsOn = prev;
      notifyListeners();
      _err(e);
      return 'No se pudo guardar el ajuste';
    }
  }

  void setDark(bool v) {
    themeMode = v ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  void changeUserRole(AppUser u, UserRole role) {
    u.role = role;
    _db.collection('users').doc(u.id).update({'role': role.name}).catchError(_err);
    notifyListeners();
  }

  // ------------------------------------------------------------------
  //  EDITAR GRUPO, BLOQUEOS, REPORTES Y SOLICITUDES DE SALIDA
  // ------------------------------------------------------------------
  void _applyReports(QuerySnapshot<Map<String, dynamic>> s) {
    final list = s.docs.map((d) {
      final m = d.data();
      return UserReport(
        id: d.id,
        groupId: (m['groupId'] ?? '').toString(),
        groupName: (m['groupName'] ?? '').toString(),
        reportedId: (m['reportedId'] ?? '').toString(),
        reportedName: (m['reportedName'] ?? '').toString(),
        reporterId: (m['reporterId'] ?? '').toString(),
        reporterName: (m['reporterName'] ?? '').toString(),
        category: (m['category'] ?? '').toString(),
        detail: (m['detail'] ?? '').toString(),
        status: _enum(ReportStatus.values, m['status'], ReportStatus.open),
        resolution: (m['resolution'] ?? '').toString(),
        createdAt: _date(m['createdAt']),
      );
    }).toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    reports
      ..clear()
      ..addAll(list);
    notifyListeners();
  }

  void _applyLeaves(String gid, QuerySnapshot<Map<String, dynamic>> s) {
    leaveRequests.removeWhere((l) => l.groupId == gid);
    for (final d in s.docs) {
      final m = d.data();
      leaveRequests.add(LeaveRequest(
        id: d.id,
        groupId: gid,
        groupName: (m['groupName'] ?? '').toString(),
        userId: (m['userId'] ?? '').toString(),
        userName: (m['userName'] ?? '').toString(),
        reason: (m['reason'] ?? '').toString(),
        status: _enum(LeaveStatus.values, m['status'], LeaveStatus.pending),
        createdAt: _date(m['createdAt']),
      ));
    }
    notifyListeners();
  }

  /// El organizador (o el admin) edita nombre, descripción e ícono.
  void updateGroup(Group g, String name, String description, int iconIndex) {
    g.name = name.trim();
    g.description = description.trim();
    g.iconIndex = iconIndex;
    _db.collection('groups').doc(g.id).update({
      'name': g.name,
      'description': g.description,
      'iconIndex': iconIndex,
    }).catchError(_err);
    notifyListeners();
  }

  /// Bloquea una cuenta (solo el administrador de la app).
  /// Devuelve un mensaje de error si no se pudo guardar.
  Future<String?> blockUser(AppUser u, String reason) async {
    if (u.id == me.id) return 'No puedes bloquear tu propia cuenta';
    final prevBlocked = u.blocked;
    final prevReason = u.blockReason;
    u.blocked = true;
    u.blockReason = reason.trim();
    notifyListeners();
    try {
      await _db.collection('users').doc(u.id).update({
        'status': 'blocked',
        'blockReason': u.blockReason,
        'blockedAt': Timestamp.now(),
      });
      return null;
    } catch (e) {
      u.blocked = prevBlocked;
      u.blockReason = prevReason;
      notifyListeners();
      _err(e);
      return 'No se pudo bloquear: $e';
    }
  }

  Future<String?> unblockUser(AppUser u) async {
    final prevReason = u.blockReason;
    u.blocked = false;
    u.blockReason = '';
    notifyListeners();
    try {
      await _db.collection('users').doc(u.id).update({
        'status': 'active',
        'blockReason': '',
        'blockedAt': FieldValue.delete(),
      });
      return null;
    } catch (e) {
      u.blocked = true;
      u.blockReason = prevReason;
      notifyListeners();
      _err(e);
      return 'No se pudo desbloquear: $e';
    }
  }

  /// El organizador reporta a un integrante; le llega al administrador de la app.
  String? reportUser(Group g, AppUser target, String category, String detail) {
    if (detail.trim().isEmpty) return 'Describe el motivo del reporte';
    _db.collection('reports').doc().set({
      'groupId': g.id,
      'groupName': g.name,
      'reportedId': target.id,
      'reportedName': target.name,
      'reporterId': me.id,
      'reporterName': me.name,
      'category': category,
      'detail': detail.trim(),
      'status': 'open',
      'resolution': '',
      'createdAt': Timestamp.now(),
    }).catchError(_err);
    return null;
  }

  /// El administrador atiende un reporte: puede sancionar (bloquear), resolver o descartar.
  void resolveReport(UserReport r, {required bool dismiss, String resolution = '', bool block = false}) {
    if (block) {
      final u = _findUser(r.reportedId);
      if (u != null) blockUser(u, resolution.trim().isEmpty ? 'Sanción por reporte' : resolution);
    }
    _db.collection('reports').doc(r.id).update({
      'status': dismiss ? 'dismissed' : 'resolved',
      'resolution': resolution.trim(),
      'resolvedBy': me.id,
      'resolvedAt': Timestamp.now(),
    }).catchError(_err);
  }

  List<LeaveRequest> leaveRequestsFor(Group g) {
    final l = leaveRequests.where((x) => x.groupId == g.id).toList();
    l.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return l;
  }

  LeaveRequest? myLeaveRequest(Group g) {
    for (final l in leaveRequests) {
      if (l.groupId == g.id && l.userId == me.id) return l;
    }
    return null;
  }

  String? requestLeave(Group g, String reason) {
    if (g.organizerId == me.id) {
      return 'El organizador no puede salirse: nombra a otro organizador o elimina el grupo';
    }
    final mine = myLeaveRequest(g);
    if (mine != null && mine.status == LeaveStatus.pending) return 'Ya enviaste una solicitud';
    _db.collection('leaveRequests').doc('${g.id}_${me.id}').set({
      'groupId': g.id,
      'groupName': g.name,
      'userId': me.id,
      'userName': me.name,
      'reason': reason.trim(),
      'status': 'pending',
      'createdAt': Timestamp.now(),
    }).catchError(_err);
    return null;
  }

  void approveLeave(LeaveRequest r) {
    final batch = _db.batch();
    batch.update(_db.collection('groups').doc(r.groupId), {
      'memberIds': FieldValue.arrayRemove([r.userId]),
    });
    batch.update(_db.collection('leaveRequests').doc(r.id), {'status': 'approved'});
    batch.commit().catchError(_err);
  }

  void rejectLeave(LeaveRequest r) {
    _db.collection('leaveRequests').doc(r.id).update({'status': 'rejected'}).catchError(_err);
  }

  /// Elimina la cuenta por completo. La app quita el perfil al instante y deja una
  /// solicitud en `userDeletions`; el notificador (Node.js) borra la cuenta de acceso,
  /// sus gastos, pagos, invitaciones y tokens. Mientras tanto la cuenta ya no puede entrar.
  String? deleteUser(AppUser u) {
    if (u.id == me.id) return 'No puedes eliminar tu propia cuenta';
    final batch = _db.batch();
    batch.set(_db.collection('userDeletions').doc(u.id), {
      'email': u.email.toLowerCase(),
      'name': u.name,
      'status': 'pending',
      'requestedBy': me.id,
      'createdAt': Timestamp.now(),
    });
    for (final g in groups.where((g) => g.memberIds.contains(u.id))) {
      batch.update(_db.collection('groups').doc(g.id), {
        'memberIds': FieldValue.arrayRemove([u.id]),
      });
    }
    batch.delete(_db.collection('users').doc(u.id));
    batch.commit().catchError(_err);
    return null;
  }
}

class _AccountDeleted implements Exception {}

class _AccountBlocked implements Exception {
  final String reason;
  _AccountBlocked(this.reason);
  String get message => reason.isEmpty
      ? 'Tu cuenta está bloqueada. Contacta al administrador.'
      : 'Tu cuenta está bloqueada: $reason';
}

class _Bal {
  final String id;
  double v;
  _Bal(this.id, this.v);
}
