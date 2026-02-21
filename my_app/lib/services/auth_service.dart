import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<User?> signUp(String email, String password) async {
    final result = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    return result.user;
  }

  Future<User?> signIn(String email, String password) async {
    final result = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return result.user;
  }

  Future<void> signInWithGoogle() async {
    UserCredential result;

    if (kIsWeb) {
      // On Web: use popup to show Google account picker
      GoogleAuthProvider googleProvider = GoogleAuthProvider();
      googleProvider.addScope('email');
      googleProvider.addScope('profile');
      googleProvider.setCustomParameters({'prompt': 'select_account'});
      result = await _auth.signInWithPopup(googleProvider);
    } else {
      // On Mobile: use google_sign_in package
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return;

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );  

      result = await _auth.signInWithCredential(credential);
    }

    User? user = result.user;

    if (user != null) {
      final db = FirebaseFirestore.instance;
      final doc = await db.collection("users").doc(user.uid).get();

      if (!doc.exists) {
        await db.collection("users").doc(user.uid).set({
          "uid": user.uid,
          "username": user.displayName ?? "User",
          "email": user.email,
          "photoUrl": user.photoURL,
          "reputation": 0,
          "createdAt": Timestamp.now(),
        });
      }
    }
  }

  Future<void> signOut() async {
    if (!kIsWeb) {
      await _googleSignIn.signOut();
    }
    await _auth.signOut();
  }
}