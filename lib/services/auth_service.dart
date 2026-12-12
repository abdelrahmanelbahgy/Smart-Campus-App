import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService extends ChangeNotifier {
  final SharedPreferences preferences;
  final bool demo;
  StreamSubscription<User?>? _subscription;
  bool _registering = false;
  String? uid;

  AuthService(this.preferences, {required this.demo}) {
    if (demo) {
      uid = preferences.getBool('demo_signed_in') == true
          ? 'demo-student'
          : null;
    } else {
      uid = FirebaseAuth.instance.currentUser?.uid;
      _subscription = FirebaseAuth.instance.authStateChanges().listen((user) {
        if (_registering) return;
        uid = user?.uid;
        notifyListeners();
      });
    }
  }

  Future<void> enterDemo() async {
    if (!demo) return;
    await preferences.setBool('demo_signed_in', true);
    uid = 'demo-student';
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    if (demo) {
      throw Exception(
        'Use Open demo, or configure Firebase for real accounts.',
      );
    }
    await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<void> register(String name, String email, String password) async {
    if (demo) {
      throw Exception('Account creation is available after Firebase setup.');
    }
    _registering = true;
    try {
      final result = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = result.user!;
      try {
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
          'name': name,
          'email': email,
          'photoUrl': '',
          'createdAt': FieldValue.serverTimestamp(),
        });
        await user.updateDisplayName(name);
      } catch (_) {
        // Avoid leaving a new account without its required profile document.
        await user.delete();
        rethrow;
      }
    } finally {
      _registering = false;
      uid = FirebaseAuth.instance.currentUser?.uid;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    if (demo) {
      await preferences.setBool('demo_signed_in', false);
      uid = null;
      notifyListeners();
    } else {
      await FirebaseAuth.instance.signOut();
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
