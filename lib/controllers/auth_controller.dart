import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

class AuthController extends GetxController {
  final _auth = FirebaseAuth.instance;
  final isLoading = false.obs;

  // The logged-in user's name, shown in the app bar
  final userName = ''.obs;

  // True while an account is being created, so the app does not open
  // the bug list before we sign the new user out
  final isRegistering = false.obs;

  StreamSubscription<User?>? _authSub;

  @override
  void onInit() {
    super.onInit();
    _authSub = _auth.authStateChanges().listen(_loadName);
  }

  @override
  void onClose() {
    _authSub?.cancel();
    super.onClose();
  }

  // Reads the name saved at registration. Falls back to the email.
  Future<void> _loadName(User? user) async {
    if (user == null) {
      userName.value = '';
      return;
    }

    userName.value = user.email ?? '';
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      final name = doc.data()?['name'];

      // Ignore the result if someone else logged in while we waited
      if (_auth.currentUser?.uid != user.uid) return;
      if (name is String && name.trim().isNotEmpty) {
        userName.value = name.trim();
      }
    } on FirebaseException {
      // Keep showing the email
    }
  }

  Future<void> login(String email, String password) => _run(
        () => _auth.signInWithEmailAndPassword(
          email: email,
          password: password,
        ),
      );

  // Creates the account, saves the extra details, then signs out so the
  // user goes back to the login screen. Returns true if the account was created.
  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required int age,
    required String gender,
    required String phone,
  }) async {
    isLoading.value = true;
    isRegistering.value = true;
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      try {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(credential.user!.uid)
            .set({
          'name': name,
          'email': email,
          'age': age,
          'gender': gender,
          'phone': phone,
          'createdAt': DateTime.now().millisecondsSinceEpoch,
        });
      } on FirebaseException {
        Get.snackbar(
          'Profile not saved',
          'Your account was created, but your details could not be saved.',
        );
      }

      await _auth.signOut();
      return true;
    } on FirebaseAuthException catch (e) {
      Get.snackbar('Error', _message(e.code));
      return false;
    } finally {
      isRegistering.value = false;
      isLoading.value = false;
    }
  }

  Future<void> logout() => _auth.signOut();

  // Returns true if the reset email was sent
  Future<bool> resetPassword(String email) async {
    isLoading.value = true;
    try {
      await _auth.sendPasswordResetEmail(email: email);
      return true;
    } on FirebaseAuthException catch (e) {
      Get.snackbar('Error', _message(e.code));
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Runs a login call, shows a message if it fails
  Future<void> _run(Future<dynamic> Function() action) async {
    isLoading.value = true;
    try {
      await action();
    } on FirebaseAuthException catch (e) {
      Get.snackbar('Error', _message(e.code));
    } finally {
      isLoading.value = false;
    }
  }

  String _message(String code) {
    switch (code) {
      case 'invalid-email':
        return 'That email address is not valid.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Wrong email or password.';
      case 'email-already-in-use':
        return 'An account with this email already exists.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'network-request-failed':
        return 'No internet connection.';
      default:
        return 'Something went wrong. Please try again.';
    }
  }
}