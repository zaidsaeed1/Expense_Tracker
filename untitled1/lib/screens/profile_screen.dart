import 'dart:io';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _name = 'Bareeha';
  String _email = 'bareeha@example.com';
  int _avatarIndex = 0; // 0,1,2 -> different colors/images
  double? _monthlyBudget;
  String? _imagePath; // profile image path

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _name = prefs.getString('profile_name') ?? 'Bareeha';
      _email = prefs.getString('profile_email') ?? 'bareeha@example.com';
      _avatarIndex = prefs.getInt('profile_avatar_index') ?? 0;
      _imagePath = prefs.getString('profile_image_path');
      final budgetString = prefs.getString('profile_budget');
      if (budgetString != null) {
        _monthlyBudget = double.tryParse(budgetString);
      }
    });
  }

  Future<void> _saveProfile() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile_name', _name);
    await prefs.setString('profile_email', _email);
    await prefs.setInt('profile_avatar_index', _avatarIndex);
    if (_monthlyBudget != null) {
      await prefs.setString('profile_budget', _monthlyBudget!.toString());
    }
    if (_imagePath != null) {
      await prefs.setString('profile_image_path', _imagePath!);
    }
  }

  Color _avatarColor() {
    switch (_avatarIndex) {
      case 1:
        return Colors.pinkAccent;
      case 2:
        return Colors.teal;
      default:
        return Colors.deepPurple;
    }
  }

  Future<void> _editNameEmail() async {
    _nameController.text = _name;
    _emailController.text = _email;

    await showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Edit Profile'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                setState(() {
                  _name = _nameController.text.trim().isEmpty
                      ? _name
                      : _nameController.text.trim();
                  _email = _emailController.text.trim().isEmpty
                      ? _email
                      : _emailController.text.trim();
                });
                await _saveProfile();
                Navigator.of(ctx).pop();
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  // pick image from gallery
  Future<void> _pickImage() async {
    final XFile? picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 75,
    );

    if (picked != null) {
      setState(() {
        _imagePath = picked.path;
      });
      await _saveProfile();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Profile picture updated')));
    }
  }

  Future<void> _chooseAvatar() async {
    await showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Profile picture",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  // upload from gallery
                  GestureDetector(
                    onTap: () {
                      Navigator.of(ctx).pop();
                      _pickImage();
                    },
                    child: Column(
                      children: const [
                        CircleAvatar(
                          radius: 30,
                          child: Icon(Icons.photo, size: 30),
                        ),
                        SizedBox(height: 8),
                        Text("Gallery"),
                      ],
                    ),
                  ),
                  // simple color avatars (fallback)
                  _avatarOption(0),
                  _avatarOption(1),
                  _avatarOption(2),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _avatarOption(int index) {
    return GestureDetector(
      onTap: () async {
        setState(() {
          _avatarIndex = index;
          _imagePath = null; // clear custom image when choosing color avatar
        });
        Navigator.of(context).pop();
        await _saveProfile();
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Avatar updated')));
      },
      child: CircleAvatar(
        radius: 35,
        backgroundColor: index == 0
            ? Colors.deepPurple
            : index == 1
            ? Colors.pinkAccent
            : Colors.teal,
        child: const Icon(Icons.person, size: 40, color: Colors.white),
      ),
    );
  }

  Future<void> _setBudget() async {
    final controller = TextEditingController(
      text: _monthlyBudget?.toStringAsFixed(0) ?? '',
    );

    await showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Set Monthly Budget'),
          content: TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Budget (Rs)'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                final value = double.tryParse(controller.text.trim());
                setState(() {
                  _monthlyBudget = value;
                });
                await _saveProfile();
                Navigator.of(ctx).pop();
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _saveAndNotify() async {
    await _saveProfile();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Profile saved')));
  }

  void _logout() {
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.deepPurple.shade50,
      appBar: AppBar(
        title: const Text(
          "Profile Screen",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.deepPurple,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            GestureDetector(
              onTap: _chooseAvatar,
              child: CircleAvatar(
                radius: 55,
                backgroundColor: _avatarColor(),
                backgroundImage: _imagePath != null
                    ? FileImage(File(_imagePath!))
                    : null,
                child: _imagePath == null
                    ? const Icon(Icons.person, size: 60, color: Colors.white)
                    : null,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              _name,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              _email,
              style: TextStyle(fontSize: 15, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 35),
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 3,
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.person, color: Colors.deepPurple),
                    title: const Text("Edit Profile"),
                    subtitle: const Text("Update name and email"),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: _editNameEmail,
                  ),
                  const Divider(height: 0),
                  ListTile(
                    leading: const Icon(
                      Icons.account_balance_wallet,
                      color: Colors.deepPurple,
                    ),
                    title: const Text("Set Monthly Budget"),
                    subtitle: Text(
                      _monthlyBudget == null
                          ? "No budget set"
                          : "Current: Rs ${_monthlyBudget!.toStringAsFixed(0)}",
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: _setBudget,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Save Changes button (explicit)
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.save),
                label: const Text(
                  "Save Changes",
                  style: TextStyle(color: Colors.white),
                ),
                onPressed: _saveAndNotify,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            // Logout button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.logout, color: Colors.deepPurple),
                label: const Text(
                  "Logout",
                  style: TextStyle(color: Colors.deepPurple),
                ),
                onPressed: _logout,
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.deepPurple),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
