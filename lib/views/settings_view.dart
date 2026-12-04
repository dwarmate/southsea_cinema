import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:southsea_cinema/widgets/nav_drawer.dart';
import 'package:southsea_cinema/widgets/primary_button.dart';

const prefName = 'cinema.profile.name';
const prefEmail = 'cinema.profile.email';
const prefNewsletter = 'cinema.profile.newsletter';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _preferences = SharedPreferencesAsync();

  String _savedName = '';
  String _savedEmail = '';
  bool _newsletter = false;
  bool _loadingProfile = true;
  bool _savingProfile = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final name = await _preferences.getString(prefName) ?? '';
      final email = await _preferences.getString(prefEmail) ?? '';
      final newsletter = await _preferences.getBool(prefNewsletter) ?? false;

      if (!mounted) return;

      _nameController.text = name;
      _emailController.text = email;
      setState(() {
        _newsletter = newsletter;
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not load your profile')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _loadingProfile = false;
        });
      }
    }
  }

  Future<void> _saveProfile() async {
    if (_savingProfile || !_formKey.currentState!.validate()) return;

    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final newsletter = _newsletter;

    setState(() {
      _savingProfile = true;
    });

    try {
      await _preferences.setString(prefName, name);
      await _preferences.setString(prefEmail, email);
      await _preferences.setBool(prefNewsletter, newsletter);

      if (!mounted) return;
      setState(() {
        _savedName = name;
        _savedEmail = email;
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save your profile')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _savingProfile = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Settings')),
      drawer: const NavDrawer(),
      body: _loadingProfile
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  TextFormField(
                    controller: _nameController,
                    readOnly: _savingProfile,
                    decoration: const InputDecoration(labelText: 'Full name'),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Enter your name';
                      }
                      return null;
                    },
                  ),
                  TextFormField(
                    controller: _emailController,
                    readOnly: _savingProfile,
                    decoration: const InputDecoration(
                      labelText: 'Email address',
                    ),
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      final email = value?.trim() ?? '';
                      if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                          .hasMatch(email)) {
                        return 'Enter a valid email address';
                      }
                      return null;
                    },
                  ),
                  SwitchListTile(
                    title: const Text('Receive email news'),
                    value: _newsletter,
                    onChanged: _savingProfile
                        ? null
                        : (value) {
                            setState(() {
                              _newsletter = value;
                            });
                          },
                  ),
                  const SizedBox(height: 16),
                  PrimaryButton(
                    label: 'Save profile',
                    onPressed: _savingProfile ? null : _saveProfile,
                  ),
                  if (_savedName.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text('Saved profile: $_savedName ($_savedEmail)'),
                  ],
                ],
              ),
            ),
    );
  }
}
