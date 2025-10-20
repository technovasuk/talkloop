import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../application/auth_notifier.dart';

class AuthTestPage extends ConsumerWidget {
  const AuthTestPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authNotifierProvider);
    final authNotifier = ref.read(authNotifierProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Auth Test Page'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Auth Status Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Authentication Status',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('Is Loading: ${authState.isLoading}'),
                    Text('Is Authenticated: ${authState.isAuthenticated}'),
                    if (authState.error != null)
                      Text(
                        'Error: ${authState.error}',
                        style: const TextStyle(color: Colors.red),
                      ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // User Info Card
            if (authState.authData != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'User Information',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text('Name: ${authState.authData!.user.name}'),
                      Text('Email: ${authState.authData!.user.email}'),
                      Text('Extension ID: ${authState.authData!.extensionId}'),
                      Text('SIP Server: ${authState.authData!.sipServer.serverUrl}'),
                      Text('Server Location: ${authState.authData!.sipServer.location}'),
                    ],
                  ),
                ),
              ),
            
            const SizedBox(height: 16),
            
            // Test Buttons
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Test Actions',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Test Sign In Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: authState.isLoading
                            ? null
                            : () => _testSignIn(authNotifier),
                        child: const Text('Test Sign In'),
                      ),
                    ),
                    
                    const SizedBox(height: 8),
                    
                    // Test Auto Sign In Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: authState.isLoading
                            ? null
                            : () => _testAutoSignIn(authNotifier),
                        child: const Text('Test Auto Sign In'),
                      ),
                    ),
                    
                    const SizedBox(height: 8),
                    
                    // Sign Out Button
                    if (authState.isAuthenticated)
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: authState.isLoading
                              ? null
                              : () => _testSignOut(authNotifier),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Sign Out'),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _testSignIn(AuthNotifier authNotifier) async {
    try {
      await authNotifier.signIn('test@example.com', 'password123');
    } catch (e) {
      // Error will be shown in the UI
    }
  }

  Future<void> _testAutoSignIn(AuthNotifier authNotifier) async {
    try {
      await authNotifier.initialize();
    } catch (e) {
      // Error will be shown in the UI
    }
  }

  Future<void> _testSignOut(AuthNotifier authNotifier) async {
    try {
      await authNotifier.signOut();
    } catch (e) {
      // Error will be shown in the UI
    }
  }
}
