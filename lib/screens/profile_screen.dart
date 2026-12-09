import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _name = 'Guest Student';
  String _matric = '';
  String _email = '';
  String _contact = '';
  String _kulliyyah = '';

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      if (!mounted) return;

      setState(() {
        _name = prefs.getString('profile_name') ?? 'Guest Student';
        _matric = prefs.getString('profile_matric') ?? '';
        _email = prefs.getString('profile_email') ?? '';
        _contact = prefs.getString('profile_contact') ?? '';
        _kulliyyah = prefs.getString('profile_kulliyyah') ?? '';
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Failed to load profile')));
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<bool> _saveProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final results = await Future.wait([
        prefs.setString('profile_name', _name),
        prefs.setString('profile_matric', _matric),
        prefs.setString('profile_email', _email),
        prefs.setString('profile_contact', _contact),
        prefs.setString('profile_kulliyyah', _kulliyyah),
      ]);

      return results.every((success) => success);
    } catch (e) {
      return false;
    }
  }

  Future<void> _editProfile() async {
    final formKey = GlobalKey<FormState>();

    String name = _name;
    String matric = _matric;
    String email = _email;
    String contact = _contact;
    String kulliyyah = _kulliyyah;

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edit Profile'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    initialValue: name,
                    decoration: const InputDecoration(
                      labelText: 'Full Name',
                      prefixIcon: Icon(Icons.person_outline),
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) => name = value,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter your name';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  TextFormField(
                    initialValue: matric,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Matric Number',
                      prefixIcon: Icon(Icons.badge_outlined),
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) => matric = value,
                    validator: (value) {
                      if (value != null &&
                          value.trim().isNotEmpty &&
                          !RegExp(r'^\d{7}$').hasMatch(value.trim())) {
                        return 'Enter a valid 7-digit matric number';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  TextFormField(
                    initialValue: email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.email_outlined),
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) => email = value,
                    validator: (value) {
                      if (value != null &&
                          value.trim().isNotEmpty &&
                          !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                              .hasMatch(value.trim())) {
                        return 'Enter a valid email address';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  TextFormField(
                    initialValue: contact,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Contact Number',
                      prefixIcon: Icon(Icons.phone_outlined),
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) => contact = value,
                    validator: (value) {
                      if (value != null &&
                          value.trim().isNotEmpty &&
                          !RegExp(r'^\+?\d{7,15}$').hasMatch(value.trim())) {
                        return 'Enter a valid contact number';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  TextFormField(
                    initialValue: kulliyyah,
                    decoration: const InputDecoration(
                      labelText: 'Kulliyyah',
                      prefixIcon: Icon(Icons.school_outlined),
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) => kulliyyah = value,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    if (!mounted || saved != true) return;

    setState(() {
      _name = name.trim();
      _matric = matric.trim();
      _email = email.trim();
      _contact = contact.trim();
      _kulliyyah = kulliyyah.trim();
    });

    final success = await _saveProfile();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success ? 'Profile updated successfully' : 'Failed to save profile',
        ),
      ),
    );
  }

  Widget _buildProfileField(IconData icon, String label, String value) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(label, style: const TextStyle(fontSize: 13)),
      subtitle: Text(
        value.isEmpty ? 'Not set' : value,
        style: TextStyle(
          fontSize: 16,
          color: Theme.of(context).colorScheme.onSurface,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Profile',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Profile header
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 44,
                      backgroundColor: colors.primaryContainer,
                      child: Icon(
                        Icons.person_outline,
                        size: 48,
                        color: colors.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _name,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'IIUM Student',
                      style: TextStyle(color: colors.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Personal information
            const Text(
              'Personal Information',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            Card(
              child: Column(
                children: [
                  _buildProfileField(Icons.person_outline, 'Full Name', _name),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  _buildProfileField(
                    Icons.badge_outlined,
                    'Matric Number',
                    _matric,
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  _buildProfileField(Icons.email_outlined, 'Email', _email),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  _buildProfileField(
                    Icons.phone_outlined,
                    'Contact Number',
                    _contact,
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  _buildProfileField(
                    Icons.school_outlined,
                    'Kulliyyah',
                    _kulliyyah,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Edit profile button
            FilledButton.icon(
              onPressed: _editProfile,
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Edit Profile'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),

            const SizedBox(height: 16),

            Text(
              'FindBack · IIUM Campus Lost & Found',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
