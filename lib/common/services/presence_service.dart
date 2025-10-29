import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

/// Service to manage user presence (online/offline status) in Firestore
///
/// This service handles:
/// - Setting user online when app is active
/// - Setting user offline when app is closed
/// - Updating lastSeen timestamp
/// - Periodic heartbeat to maintain online status
class PresenceService {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  Timer? _heartbeatTimer;
  static const Duration _heartbeatInterval = Duration(minutes: 1);

  PresenceService._internal(this._firestore, this._auth);

  static final PresenceService instance = PresenceService._internal(
    FirebaseFirestore.instance,
    FirebaseAuth.instance,
  );

  factory PresenceService() => instance;

  /// Set user as online in Firestore
  Future<void> setUserOnline() async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      await _firestore.collection('users').doc(user.uid).update({
        'online': true,
        'lastSeen': FieldValue.serverTimestamp(),
      });

      // Start heartbeat to keep user online
      _startHeartbeat();

      debugPrint('✅ User set to online');
    } catch (e) {
      debugPrint('❌ Error setting user online: $e');
    }
  }

  /// Set user as offline in Firestore
  Future<void> setUserOffline() async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      // Stop heartbeat
      _stopHeartbeat();

      await _firestore.collection('users').doc(user.uid).update({
        'online': false,
        'lastSeen': FieldValue.serverTimestamp(),
      });

      debugPrint('✅ User set to offline');
    } catch (e) {
      debugPrint('❌ Error setting user offline: $e');
    }
  }

  /// Start periodic heartbeat to keep user marked as online
  void _startHeartbeat() {
    _stopHeartbeat(); // Stop any existing timer

    _heartbeatTimer = Timer.periodic(_heartbeatInterval, (timer) async {
      final user = _auth.currentUser;
      if (user == null) {
        timer.cancel();
        return;
      }

      try {
        await _firestore.collection('users').doc(user.uid).update({
          'lastSeen': FieldValue.serverTimestamp(),
        });
        debugPrint('💓 Heartbeat sent');
      } catch (e) {
        debugPrint('❌ Error sending heartbeat: $e');
      }
    });
  }

  /// Stop the heartbeat timer
  void _stopHeartbeat() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
  }

  /// Update last seen timestamp without changing online status
  Future<void> updateLastSeen() async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      await _firestore.collection('users').doc(user.uid).update({
        'lastSeen': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('❌ Error updating last seen: $e');
    }
  }

  /// Clean up resources
  void dispose() {
    _stopHeartbeat();
  }
}
