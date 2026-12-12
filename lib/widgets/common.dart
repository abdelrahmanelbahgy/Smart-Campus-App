import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

String friendlyError(Object error) {
  if (error is FirebaseAuthException) {
    return switch (error.code) {
      'invalid-credential' ||
      'wrong-password' ||
      'user-not-found' => 'Email or password is incorrect.',
      'email-already-in-use' => 'This email is already registered.',
      'invalid-email' => 'Enter a valid email address.',
      'weak-password' => 'Choose a stronger password.',
      'network-request-failed' =>
        'No connection. Check your internet and retry.',
      'too-many-requests' => 'Too many attempts. Please try again later.',
      'operation-not-allowed' =>
        'Enable Email/Password in Firebase Authentication.',
      _ => 'Could not complete the account request. Please retry.',
    };
  }
  if (error is FirebaseException) {
    if (error.code == 'permission-denied') {
      return 'Access denied. Check your Firebase database rules.';
    }
    if (error.code == 'unavailable') {
      return 'Service unavailable. Check your connection and retry.';
    }
    return 'Database request failed. Check the connection and Firebase setup.';
  }
  return error.toString().replaceFirst('Exception: ', '');
}

void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

String? requiredText(String? value) =>
    value == null || value.trim().isEmpty ? 'This field is required.' : null;

class ErrorPanel extends StatelessWidget {
  final Object error;
  final VoidCallback retry;
  const ErrorPanel({super.key, required this.error, required this.retry});
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.cloud_off_outlined, size: 40),
          const SizedBox(height: 12),
          Text(friendlyError(error), textAlign: TextAlign.center),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: retry,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      ),
    ),
  );
}

class DemoNotice extends StatelessWidget {
  const DemoNotice({super.key});
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    color: Theme.of(context).colorScheme.secondaryContainer,
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    child: const Text(
      'DEMO MODE - Sample account and announcements',
      textAlign: TextAlign.center,
    ),
  );
}
