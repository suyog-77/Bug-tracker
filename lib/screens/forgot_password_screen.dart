import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key, this.email = ''});

  final String email;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  // Leave empty for demo mode. Put the real endpoint here when you have it.
  static const String resetUrl = '';

  late final TextEditingController emailController;
  bool isLoading = false;
  bool sent = false;

  @override
  void initState() {
    super.initState();
    emailController = TextEditingController(text: widget.email);
  }

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  Future<void> send() async {
    if (isLoading) return;

    final email = emailController.text.trim();
    if (!GetUtils.isEmail(email)) {
      Get.snackbar('Invalid email', 'Enter a valid email address');
      return;
    }

    setState(() => isLoading = true);
    try {
      if (resetUrl.isEmpty) {
        await Future.delayed(const Duration(seconds: 1));
      } else {
        await Dio().post(resetUrl, data: {'email': email});
      }
      if (mounted) setState(() => sent = true);
    } catch (e) {
      debugPrint('Reset password error: $e');
      Get.snackbar('Error', 'Could not send the reset link. Please try again.');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Forgot password')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: sent ? _sentView() : _formView(),
          ),
        ),
      ),
    );
  }

  Widget _formView() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.lock_reset, size: 64),
        const SizedBox(height: 16),
        const Text(
          'Enter your registered email to reset your password.',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        TextField(
          controller: emailController,
          keyboardType: TextInputType.emailAddress,
          onSubmitted: (_) => send(),
          decoration: const InputDecoration(
            labelText: 'Email',
            border: OutlineInputBorder(),  
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: isLoading ? null : send,
            child: Text(isLoading ? 'Sending...' : 'Send reset link'),
          ),
        ),
      ],
    );
  }

  Widget _sentView() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.mark_email_read, size: 64, color: Colors.green),
        const SizedBox(height: 16),
        Text(
          resetUrl.isEmpty
              ? 'Demo mode: no email was sent.'
              : 'If an account exists for ${emailController.text.trim()}, a reset link is on its way.',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: () => Get.back(),
          child: const Text('Back to login'),
        ),
      ],
    );
  }
}