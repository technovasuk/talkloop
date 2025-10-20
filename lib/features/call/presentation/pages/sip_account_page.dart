import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../../core/permissions/permission_handler.dart';
import '../../infrastructure/siprix_adapter.dart';

class SipAccountPage extends ConsumerStatefulWidget {
  const SipAccountPage({super.key});

  @override
  ConsumerState<SipAccountPage> createState() => _SipAccountPageState();
}

class _SipAccountPageState extends ConsumerState<SipAccountPage> {
  final _formKey = GlobalKey<FormState>();
  final _serverController = TextEditingController();
  final _extensionController = TextEditingController();
  final _passwordController = TextEditingController();
  final _storage = const FlutterSecureStorage();
  bool _isLoading = false;
  String _selectedTransport = 'TLS';

  @override
  void initState() {
    super.initState();
    _loadStoredCredentials();
  }

  Future<void> _loadStoredCredentials() async {
    if (mounted) {
      setState(() {
        // Always pre-fill with your server details
        _serverController.text = 'dialer.99technologies.com';
        _extensionController.text = '5001';
        _passwordController.text = '6ec59ad4dd701717de18363e10f3fd74';
        _selectedTransport = 'TLS';
      });
    }
  }

  Future<void> _saveAccount() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      // Store credentials securely
      await _storage.write(key: 'sip_server', value: _serverController.text);
      await _storage.write(
        key: 'sip_extension',
        value: _extensionController.text,
      );
      await _storage.write(
        key: 'sip_password',
        value: _passwordController.text,
      );
      await _storage.write(key: 'sip_transport', value: _selectedTransport);

      // Add account to Siprix
      await addSipAccount(
        ref,
        server: _serverController.text,
        extension: _extensionController.text,
        password: _passwordController.text,
        transport: _selectedTransport,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('SIP account added successfully!')),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to add SIP account: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

    Future<void> _quickSetup() async {
      setState(() => _isLoading = true);

      try {
        // Request VoIP permissions first
        final permissionsGranted =
            await PermissionHandler.requestVoIPPermissions();

        if (!permissionsGranted) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Please grant microphone and phone permissions to use VoIP calling.',
                ),
                backgroundColor: Colors.orange,
              ),
            );
          }
          return;
        }

        // Store credentials securely
        await _storage.write(
          key: 'sip_server',
          value: 'dialer.99technologies.com',
        );
        await _storage.write(key: 'sip_extension', value: '5001');
        await _storage.write(
          key: 'sip_password',
          value: '6ec59ad4dd701717de18363e10f3fd74',
        );
        await _storage.write(key: 'sip_transport', value: 'TLS');

        // Add account to Siprix
        await addSipAccount(
          ref,
          server: 'dialer.99technologies.com',
          extension: '5001',
          password: '6ec59ad4dd701717de18363e10f3fd74',
          transport: 'TLS',
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'SIP account configured successfully! You can now make calls.',
              ),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.of(context).pop();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to configure SIP account: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SIP Account'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header with instructions
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.blue.shade700),
                        const SizedBox(width: 8),
                        Text(
                          'Quick Setup Available',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Your SIP server details are pre-configured. Click "Quick Setup" to automatically configure everything and start making calls immediately!',
                      style: TextStyle(color: Colors.blue.shade600),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _serverController,
                decoration: const InputDecoration(
                  labelText: 'SIP Server',
                  hintText: 'sip.example.com',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter SIP server';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _extensionController,
                decoration: const InputDecoration(
                  labelText: 'Extension',
                  hintText: '1001',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter extension';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _passwordController,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(),
                ),
                obscureText: true,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter password';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedTransport,
                decoration: const InputDecoration(
                  labelText: 'Transport',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'TLS', child: Text('TLS (Secure)')),
                  DropdownMenuItem(value: 'UDP', child: Text('UDP')),
                  DropdownMenuItem(value: 'TCP', child: Text('TCP')),
                ],
                onChanged: (value) {
                  setState(() {
                    _selectedTransport = value!;
                  });
                },
              ),
              const SizedBox(height: 16),
              // Quick Setup Button
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF4CAF50), Color(0xFF45A049)],
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _quickSetup,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child:
                      _isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                            '🚀 Quick Setup (Recommended)',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                ),
              ),
              const SizedBox(height: 16),
              // Divider
              const Row(
                children: [
                  Expanded(child: Divider()),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16),
                    child: Text('OR', style: TextStyle(color: Colors.grey)),
                  ),
                  Expanded(child: Divider()),
                ],
              ),
              const SizedBox(height: 16),
              // Manual Save Button
              ElevatedButton(
                onPressed: _isLoading ? null : _saveAccount,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child:
                    _isLoading
                        ? const CircularProgressIndicator()
                        : const Text('Save SIP Account'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _serverController.dispose();
    _extensionController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}
