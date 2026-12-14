import 'package:flutter/material.dart';

class FirebaseSetupScreen extends StatelessWidget {
  const FirebaseSetupScreen({super.key, required this.error});

  final Object error;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Finish Firebase setup')),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.cloud_off_outlined, size: 48),
                      const SizedBox(height: 16),
                      Text(
                        'Connect your Firebase project',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'No Firebase credentials are included. Create your '
                        'Firebase project, enable Authentication, Firestore, '
                        'and Storage, then run `flutterfire configure` from '
                        'the project root. The command replaces the local '
                        'placeholder with your real app options.',
                      ),
                      const SizedBox(height: 16),
                      SelectableText(
                        'Current initialization error: $error',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 16),
                      const SelectableText(
                        'After configuration, restart the app. See '
                        'FIREBASE_SETUP.md for the exact steps and security '
                        'rules.',
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}
