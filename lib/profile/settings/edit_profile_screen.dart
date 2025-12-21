import 'package:flutter/material.dart';
import '../data/profile_data.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController =
        TextEditingController(text: ProfileData.currentUser.name);
  }

  void _saveProfile() {
    if (_formKey.currentState!.validate()) {
      ProfileData.currentUser.name = _nameController.text;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully')),
      );

      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ProfileData.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              /// Profile picture placeholder
              CircleAvatar(
                radius: 40,
                backgroundColor: Colors.grey.shade300,
                child: const Icon(Icons.person, size: 40),
              ),
              TextButton(
                onPressed: () {
                  // Future: image picker
                },
                child: const Text('Change Profile Picture'),
              ),

              const SizedBox(height: 24),

              /// Editable name
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Display Name',
                ),
                validator: (value) =>
                value!.isEmpty ? 'Name cannot be empty' : null,
              ),

              const SizedBox(height: 16),

              /// Read-only email
              TextFormField(
                initialValue: user.email,
                decoration: const InputDecoration(
                  labelText: 'Email',
                ),
                enabled: false,
              ),

              const SizedBox(height: 16),

              /// Read-only role
              TextFormField(
                initialValue: user.role,
                decoration: const InputDecoration(
                  labelText: 'Role',
                ),
                enabled: false,
              ),

              const SizedBox(height: 32),

              /// Save button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveProfile,
                  child: const Text('Save Changes'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
