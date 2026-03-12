import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  /// LOGIN
  Future<User?> login(String email, String password) async {
    final result = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    await setOnline();
    return result.user;
  }

  /// REGISTER
  Future<User?> register(String email, String password, String nickname) async {
    final result = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    await _firestore.collection('users').doc(result.user!.uid).set({
      'email': email,
      'nickname': nickname,
      'isOnline': true,
      'lastActive': FieldValue.serverTimestamp(),
    });

    return result.user;
  }

  /// LOGOUT
  Future<void> logout() async {
    await setOffline();
    await _auth.signOut();
  }

  /// 🔹 APP ACTIVE
  Future<void> setOnline() async {
    final user = _auth.currentUser;
    if (user == null) return;

    await _firestore.collection('users').doc(user.uid).update({
      'isOnline': true,
      'lastActive': FieldValue.serverTimestamp(),
    });
  }

  /// 🔹 APP BACKGROUND / CLOSE
  Future<void> setOffline() async {
    final user = _auth.currentUser;
    if (user == null) return;

    await _firestore.collection('users').doc(user.uid).update({
      'isOnline': false,
      'lastActive': FieldValue.serverTimestamp(),
    });
  }
}
