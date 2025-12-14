import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

import 'core/models.dart';
import 'core/repo.dart';

class ProfilePage extends StatefulWidget {
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  Widget build(BuildContext context) {
    final user = AppRepo.I.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('My Profile')),
      body: user == null
          ? const Center(child: Text('No user logged in'))
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: user.avatar == null
                        ? CircleAvatar(
                            radius: 50,
                            backgroundColor: Colors.red.shade100,
                            child: const Icon(Icons.person, size: 60, color: Colors.red),
                          )
                        : CircleAvatar(
                            radius: 50,
                            backgroundImage: MemoryImage(user.avatar!),
                          ),
                  ),
                  const SizedBox(height: 20),
                  Center(
                    child: Text(
                      user.name,
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Card(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: ListTile(
                      leading: const Icon(Icons.phone),
                      title: const Text('Phone'),
                      subtitle: Text(user.phone),
                    ),
                  ),
                  Card(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: ListTile(
                      leading: const Icon(Icons.location_city),
                      title: const Text('City'),
                      subtitle: Text(user.city),
                    ),
                  ),
                  Card(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: ListTile(
                      leading: const Icon(Icons.bloodtype),
                      title: const Text('Blood Group'),
                      subtitle: Text(bgToText(user.bloodGroup)),
                    ),
                  ),
                  const SizedBox(height: 30),
                  Center(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.edit),
                      label: const Text('Edit Profile'),
                      onPressed: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => EditProfilePage()),
                        );
                        if (!mounted) return;
                        setState(() {}); // refresh after editing
                      },
                    ),
                  )
                ],
              ),
            ),
    );
  }
}

class EditProfilePage extends StatefulWidget {
  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  bool _isValidIndianMobile(String v) => RegExp(r'^[6-9]\d{9}$').hasMatch(v.trim());

  late TextEditingController nameCtrl;
  late TextEditingController phoneCtrl;
  late TextEditingController cityCtrl;
  BloodGroup? selectedBg;

  Uint8List? _pickedAvatar; // newly picked image (optional)

  @override
  void initState() {
    super.initState();
    final user = AppRepo.I.currentUser!;
    nameCtrl = TextEditingController(text: user.name);
    phoneCtrl = TextEditingController(text: user.phone);
    cityCtrl = TextEditingController(text: user.city);
    selectedBg = user.bloodGroup;
    _pickedAvatar = user.avatar; // start with current avatar
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    phoneCtrl.dispose();
    cityCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true, // IMPORTANT for web: gives bytes
    );
    if (result != null && result.files.isNotEmpty) {
      setState(() {
        _pickedAvatar = result.files.single.bytes;
      });
    }
  }

  void _saveProfile() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final u = AppRepo.I.currentUser!;
    final updated = UserProfile(
      id: u.id,
      name: nameCtrl.text.trim(),
      phone: phoneCtrl.text.trim(),
      city: cityCtrl.text.trim(),
      bloodGroup: selectedBg ?? u.bloodGroup,
      avatar: _pickedAvatar, // keep picked (or previous)
    );

    AppRepo.I.updateCurrentUser(updated);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile updated')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            children: [
              // Avatar preview
              Center(
                child: _pickedAvatar == null
                    ? CircleAvatar(
                        radius: 50,
                        backgroundColor: Colors.red.shade100,
                        child: const Icon(Icons.person, size: 60, color: Colors.red),
                      )
                    : CircleAvatar(
                        radius: 50,
                        backgroundImage: MemoryImage(_pickedAvatar!),
                      ),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: _pickImage,
                icon: const Icon(Icons.image),
                label: const Text('Choose Photo'),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Name',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Name is required' : null,
              ),
              const SizedBox(height: 10),

              TextFormField(
                controller: phoneCtrl,
                decoration: const InputDecoration(
                  labelText: 'Phone',
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Phone is required';
                  if (!_isValidIndianMobile(v)) return 'Enter 10-digit mobile starting 6-9';
                  return null;
                },
              ),
              const SizedBox(height: 10),

              TextFormField(
                controller: cityCtrl,
                decoration: const InputDecoration(
                  labelText: 'City',
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'City is required' : null,
              ),
              const SizedBox(height: 10),

              DropdownButtonFormField<BloodGroup>(
                decoration: const InputDecoration(
                  labelText: 'Blood Group',
                  border: OutlineInputBorder(),
                ),
                value: selectedBg,
                items: BloodGroup.values
                    .map((bg) => DropdownMenuItem(
                          value: bg,
                          child: Text(bgToText(bg)),
                        ))
                    .toList(),
                onChanged: (v) => setState(() => selectedBg = v),
              ),
              const SizedBox(height: 20),

              ElevatedButton.icon(
                onPressed: _saveProfile,
                icon: const Icon(Icons.save),
                label: const Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
