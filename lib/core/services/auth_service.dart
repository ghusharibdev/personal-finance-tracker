import 'package:cloud_firestore/cloud_firestore.dart' as firestore;
import 'package:firebase_auth/firebase_auth.dart';
import '../models/app_models.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final firestore.FirebaseFirestore _firestore =
      firestore.FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<UserCredential> signUpWithEmail({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      await userCredential.user!.updateDisplayName(name);

      final userProfile = UserProfile(
        uid: userCredential.user!.uid,
        email: email,
        displayName: name,
        createdAt: DateTime.now(),
        lastLogin: DateTime.now(),
        monthlyBudget: 0.0,
        financialGoals: [],
      );

      await _firestore
          .collection('users')
          .doc(userCredential.user!.uid)
          .set(userProfile.toMap());

      return userCredential;
    } catch (e) {
      throw _handleAuthError(e.toString());
    }
  }

  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final userDoc = await _firestore
          .collection('users')
          .doc(userCredential.user!.uid)
          .get();

      if (!userDoc.exists) {
        final userProfile = UserProfile(
          uid: userCredential.user!.uid,
          email: email,
          displayName: userCredential.user!.displayName ?? 'User',
          photoURL: userCredential.user!.photoURL,
          createdAt: DateTime.now(),
          lastLogin: DateTime.now(),
          monthlyBudget: 0.0,
          financialGoals: [],
        );

        await _firestore
            .collection('users')
            .doc(userCredential.user!.uid)
            .set(userProfile.toMap());
      } else {
        await _firestore
            .collection('users')
            .doc(userCredential.user!.uid)
            .update({
          'lastLogin': firestore.Timestamp.fromDate(DateTime.now()),
        });
      }

      return userCredential;
    } catch (e) {
      throw _handleAuthError(e.toString());
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  Future<UserProfile?> getUserProfile(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        return UserProfile.fromFirestore(doc);
      }

      final user = _auth.currentUser;
      if (user != null) {
        final userProfile = UserProfile(
          uid: uid,
          email: user.email ?? '',
          displayName: user.displayName ?? 'User',
          photoURL: user.photoURL,
          createdAt: DateTime.now(),
          lastLogin: DateTime.now(),
          monthlyBudget: 0.0,
          financialGoals: [],
        );

        await _firestore.collection('users').doc(uid).set(userProfile.toMap());
        return userProfile;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  String _handleAuthError(String error) {
    if (error.contains('invalid-email'))
      return 'Please enter a valid email address';
    if (error.contains('user-disabled'))
      return 'This account has been disabled';
    if (error.contains('user-not-found'))
      return 'No account found with this email';
    if (error.contains('wrong-password')) return 'Incorrect password';
    if (error.contains('email-already-in-use'))
      return 'An account already exists with this email';
    if (error.contains('weak-password')) return 'Password is too weak';
    if (error.contains('network-request-failed'))
      return 'Network error. Please check your connection';
    return 'An error occurred. Please try again';
  }
}
