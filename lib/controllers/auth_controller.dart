import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

class AuthController extends GetxController {
  final _auth = FirebaseAuth.instance;
  final isLoading = false.obs;

  Future<void> login(String email, String password) => _run(
        () => _auth.signInWithEmailAndPassword(
          email: email,
          password: password,
        ),
      );

  Future<void> register(String email, String password) => _run(
        () => _auth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        ),
      );

  Future<void> logout() => _auth.signOut();

  // Runs a login or register call, shows a message if it fails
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
      case 'network-request-failed':
        return 'No internet connection.';
      default:
        return 'Something went wrong. Please try again.';
    }
  }
}