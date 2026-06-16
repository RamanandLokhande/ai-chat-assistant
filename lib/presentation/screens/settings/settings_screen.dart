import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../blocs/settings/settings_bloc.dart';
import '../../blocs/settings/settings_event.dart';
import '../../blocs/settings/settings_state.dart';
import '../../blocs/theme/theme_bloc.dart';
import '../../blocs/theme/theme_event.dart';
import '../../blocs/theme/theme_state.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() =>
      _SettingsScreenState();
}

class _SettingsScreenState
    extends State<SettingsScreen> {
  final _providerController =
      TextEditingController();
  final _baseUrlController =
      TextEditingController();
  final _apiKeyController =
      TextEditingController();
  final _modelController =
      TextEditingController();

  bool _obscureApiKey = true;

  @override
  void dispose() {
    _providerController.dispose();
    _baseUrlController.dispose();
    _apiKeyController.dispose();
    _modelController.dispose();
    super.dispose();
  }

  void _populateControllers(
    SettingsLoaded settings,
  ) {
    _providerController.text =
        settings.providerName;
    _baseUrlController.text = settings.baseUrl;
    _apiKeyController.text = settings.apiKey;
    _modelController.text = settings.model;
  }

  void _saveSettings() {
    final providerName =
        _providerController.text.trim();
    final baseUrl =
        _baseUrlController.text.trim();
    final apiKey =
        _apiKeyController.text.trim();
    final model = _modelController.text.trim();

    if (baseUrl.isEmpty || model.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Base URL and Model are required.',
          ),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    context.read<SettingsBloc>().add(
          SaveSettings(
            providerName: providerName,
            baseUrl: baseUrl,
            apiKey: apiKey,
            model: model,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Settings'),
      ),
      body: BlocConsumer<SettingsBloc,
          SettingsState>(
        listener: (context, state) {
          if (state is SettingsLoaded) {
            _populateControllers(state);
          }

          if (state is SettingsError) {
            ScaffoldMessenger.of(context)
                .showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
                behavior:
                    SnackBarBehavior.floating,
              ),
            );
          }
        },
        builder: (context, state) {
          final isSaving =
              state is SettingsLoading;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.stretch,
              children: [
                // Dark mode toggle
                _buildDarkModeCard(),

                const SizedBox(height: 24),

                Text(
                  'AI Provider Configuration',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(
                        fontWeight:
                            FontWeight.w600,
                      ),
                ),

                const SizedBox(height: 16),

                TextField(
                  controller:
                      _providerController,
                  decoration:
                      const InputDecoration(
                    labelText: 'Provider Name',
                    hintText:
                        'e.g. OpenRouter, OpenAI',
                    prefixIcon:
                        Icon(Icons.hub_outlined),
                  ),
                ),

                const SizedBox(height: 16),

                TextField(
                  controller: _baseUrlController,
                  decoration:
                      const InputDecoration(
                    labelText: 'Base URL',
                    hintText:
                        'https://openrouter.ai/api/v1',
                    prefixIcon:
                        Icon(Icons.link),
                  ),
                  keyboardType: TextInputType.url,
                ),

                const SizedBox(height: 16),

                TextField(
                  controller: _apiKeyController,
                  obscureText: _obscureApiKey,
                  decoration: InputDecoration(
                    labelText: 'API Key',
                    hintText: 'sk-...',
                    prefixIcon: const Icon(
                      Icons.vpn_key_outlined,
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureApiKey
                            ? Icons
                                .visibility_off_outlined
                            : Icons
                                .visibility_outlined,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscureApiKey =
                              !_obscureApiKey;
                        });
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                TextField(
                  controller: _modelController,
                  decoration:
                      const InputDecoration(
                    labelText: 'Model Name',
                    hintText:
                        'e.g. openai/gpt-4o-mini',
                    prefixIcon: Icon(
                      Icons.smart_toy_outlined,
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                FilledButton.icon(
                  onPressed: isSaving
                      ? null
                      : _saveSettings,
                  icon: isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child:
                              CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.save),
                  label: Text(
                    isSaving
                        ? 'Saving...'
                        : 'Save Settings',
                  ),
                ),

                const SizedBox(height: 16),

                if (state is SettingsLoaded)
                  Container(
                    padding:
                        const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Theme.of(context)
                          .colorScheme
                          .primaryContainer,
                      borderRadius:
                          BorderRadius.circular(
                        10,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.check_circle,
                          color: Theme.of(context)
                              .colorScheme
                              .primary,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Settings loaded',
                          style: TextStyle(
                            color:
                                Theme.of(context)
                                    .colorScheme
                                    .onPrimaryContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDarkModeCard() {
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        return Card(
          child: ListTile(
            leading: Icon(
              themeState.isDarkMode
                  ? Icons.dark_mode
                  : Icons.light_mode,
            ),
            title: const Text('Dark Mode'),
            subtitle: Text(
              themeState.isDarkMode
                  ? 'Dark theme active'
                  : 'Light theme active',
            ),
            trailing: Switch(
              value: themeState.isDarkMode,
              onChanged: (_) {
                context.read<ThemeBloc>().add(
                      ToggleTheme(),
                    );
              },
            ),
          ),
        );
      },
    );
  }
}