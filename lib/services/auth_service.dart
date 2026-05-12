import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    serverClientId: '789967313849-bhkr73qqcqvtp4j9a12l1p54nfe026cr.apps.googleusercontent.com',
  );
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // For offline demo
  bool isOffline = false;

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<UserCredential?> registerWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    if (isOffline) {
      await Future.delayed(const Duration(seconds: 1)); // Simulate delay
      return null; // In mock mode we just return success without real credential
    }

    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await cred.user?.updateDisplayName(name);

    await _db.collection('users').doc(cred.user!.uid).set({
      'name': name,
      'email': email,
      'createdAt': FieldValue.serverTimestamp(),
      'walletBalance': 0.0,
    });

    return cred;
  }

  Future<UserCredential?> signInWithEmail({
    required String email,
    required String password,
  }) async {
    if (isOffline) {
      await Future.delayed(const Duration(seconds: 1));
      return null; 
    }
    return _auth.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<UserCredential?> signInWithGoogle() async {
    if (isOffline) {
      await Future.delayed(const Duration(seconds: 1));
      return null;
    }

    try {
      print('DEBUG: Starting Google Sign In...');
      final googleUser = await _googleSignIn.signIn();
      
      if (googleUser == null) {
        print('DEBUG: Google Sign In cancelled by user');
        return null;
      }

      print('DEBUG: Google User: ${googleUser.email}');
      final googleAuth = await googleUser.authentication;
      
      print('DEBUG: Obtaining Firebase credential...');
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      print('DEBUG: Signing into Firebase...');
      final cred = await _auth.signInWithCredential(credential);
      
      if (cred.user != null) {
        print('DEBUG: Firebase Sign In success: ${cred.user!.uid}');
        final doc = await _db.collection('users').doc(cred.user!.uid).get();
        if (!doc.exists) {
          print('DEBUG: Creating new user document...');
          await _db.collection('users').doc(cred.user!.uid).set({
            'name': cred.user!.displayName ?? '',
            'email': cred.user!.email ?? '',
            'createdAt': FieldValue.serverTimestamp(),
            'walletBalance': 0.0,
          });
        }
      }

      return cred;
    } catch (e) {
      print('DEBUG: Google Sign In Error: $e');
      rethrow;
    }
  }

  Future<void> signOut() async {
    if (!isOffline) {
      await _googleSignIn.signOut();
      await _auth.signOut();
    }
  }
}
