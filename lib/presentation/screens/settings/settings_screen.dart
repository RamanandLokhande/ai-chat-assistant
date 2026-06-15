import 'package:flutter/material.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() =>
      _SettingsScreenState();
}

class _SettingsScreenState
    extends State<SettingsScreen> {

  final providerController =
      TextEditingController();

  final baseUrlController =
      TextEditingController();

  final apiKeyController =
      TextEditingController();

  final modelController =
      TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'AI Settings',
        ),
      ),
      body: Padding(
        padding:
            const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            children: [

              TextField(
                controller:
                    providerController,
                decoration:
                    const InputDecoration(
                  labelText:
                      'Provider Name',
                ),
              ),

              const SizedBox(height: 16),

              TextField(
                controller:
                    baseUrlController,
                decoration:
                    const InputDecoration(
                  labelText:
                      'Base URL',
                ),
              ),

              const SizedBox(height: 16),

              TextField(
                controller:
                    apiKeyController,
                decoration:
                    const InputDecoration(
                  labelText:
                      'API Key',
                ),
              ),

              const SizedBox(height: 16),

              TextField(
                controller:
                    modelController,
                decoration:
                    const InputDecoration(
                  labelText:
                      'Model Name',
                ),
              ),

              const SizedBox(height: 24),

              ElevatedButton(
               onPressed: () {

  ScaffoldMessenger.of(
    context,
  ).showSnackBar(
    const SnackBar(
      content: Text(
        'Settings Saved',
      ),
    ),
  );
},
                child: const Text(
                  'Save Settings',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}