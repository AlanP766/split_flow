import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

/// Notificaciones push (solo Android).
/// Guarda el token FCM del celular en  fcmTokens/{uid}  para que el servidor
/// (Cloud Functions) sepa a dónde enviar los avisos.
class PushService {
  PushService._();
  static final PushService instance = PushService._();

  StreamSubscription<String>? _refreshSub;
  String? _lastToken;

  bool get _supported => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<void> register(String uid) async {
    if (!_supported) return;
    final fm = FirebaseMessaging.instance;
    await fm.requestPermission(); // Android 13+: muestra el permiso
    final token = await fm.getToken();
    if (token != null) {
      _lastToken = token;
      await _save(uid, token);
    }
    await _refreshSub?.cancel();
    _refreshSub = fm.onTokenRefresh.listen((t) {
      _lastToken = t;
      _save(uid, t);
    });
  }

  Future<void> _save(String uid, String token) =>
      FirebaseFirestore.instance.collection('fcmTokens').doc(uid).set({
        'tokens': FieldValue.arrayUnion([token]),
      }, SetOptions(merge: true));

  /// Al cerrar sesión, este celular deja de recibir avisos de esa cuenta.
  Future<void> unregister(String uid) async {
    if (!_supported) return;
    await _refreshSub?.cancel();
    _refreshSub = null;
    final token = _lastToken ?? await FirebaseMessaging.instance.getToken();
    if (token != null) {
      await FirebaseFirestore.instance.collection('fcmTokens').doc(uid).set({
        'tokens': FieldValue.arrayRemove([token]),
      }, SetOptions(merge: true));
    }
  }
}
