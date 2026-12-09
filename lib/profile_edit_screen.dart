import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:io';
import 'local_service.dart';

class ProfileEditScreen extends StatefulWidget {
  const ProfileEditScreen({Key? key}) : super(key: key);

  @override
  State<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends State<ProfileEditScreen> {
  final _nameController = TextEditingController();
  final _countryController = TextEditingController();
  final _provinceController = TextEditingController();
  final _bioController = TextEditingController();
  final _dobController = TextEditingController();
  String _gender = 'Male';
  File? _image;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() async {
    final userId = await LocalService.getData('user_id');
    if (userId != null) {
      final data = await Supabase.instance.client.from('users').select().eq('id', userId).maybeSingle();
      if (data != null) {
        setState(() {
          _nameController.text = data['name'] ?? '';
          _countryController.text = data['country'] ?? '';
          _provinceController.text = data['province'] ?? '';
          _bioController.text = data['bio'] ?? '';
          _dobController.text = data['dob'] ?? '';
          _gender = data['gender'] ?? 'Male';
        });
      }
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 50);
    if (pickedFile != null) {
      setState(() { _image = File(pickedFile.path); });
    }
  }

  Future<void> _saveProfile() async {
    setState(() => _isLoading = true);
    try {
      final userId = await LocalService.getData('user_id');
      if (userId == null) throw Exception("User not logged in");

      String? avatarUrl;
      if (_image != null) {
        final fileName = '${userId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
        await Supabase.instance.client.storage.from('avatars').upload(fileName, _image!);
        avatarUrl = Supabase.instance.client.storage.from('avatars').getPublicUrl(fileName);
      }

      final updateData = {
        'name': _nameController.text.trim(),
        'country': _countryController.text.trim(),
        'province': _provinceController.text.trim(),
        'bio': _bioController.text.trim(),
        'dob': _dobController.text.trim(),
        'gender': _gender,
      };
      if (avatarUrl != null) updateData['avatar_url'] = avatarUrl;

      await Supabase.instance.client.from('users').update(updateData).eq('id', userId);

      await LocalService.saveData('user_name', _nameController.text.trim());
      await LocalService.saveData('user_avatar', avatarUrl ?? (await LocalService.getData('user_avatar') ?? ''));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✅ প্রোফাইল আপডেট হয়েছে!')));
        Navigator.pop(context, true);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile', style: TextStyle(color: Colors.black)), backgroundColor: Colors.white, iconTheme: const IconThemeData(color: Colors.black)),
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            GestureDetector(
              onTap: _pickImage,
              child: CircleAvatar(
                radius: 50,
                backgroundColor: Colors.grey[300],
                backgroundImage: _image != null ? FileImage(_image!) : null,
                child: _image == null ? const Icon(Icons.camera_alt, size: 40, color: Colors.black54) : null,
              ),
            ),
            const SizedBox(height: 20),
            _buildTextField('Username', _nameController),
            _buildTextField('Date of Birth (YYYY-MM-DD)', _dobController),
            DropdownButtonFormField<String>(
              value: _gender,
              decoration: const InputDecoration(labelText: 'Gender', border: UnderlineInputBorder()),
              items: ['Male', 'Female', 'Other'].map((String value) {
                return DropdownMenuItem<String>(value: value, child: Text(value));
              }).toList(),
              onChanged: (newValue) { setState(() { _gender = newValue!; }); },
            ),
            const SizedBox(height: 10),
            _buildTextField('Country', _countryController),
            _buildTextField('Province', _provinceController),
            _buildTextField('What\'s up (Bio)', _bioController),
            const SizedBox(height: 30),
            _isLoading 
              ? const CircularProgressIndicator()
              : ElevatedButton(
                  onPressed: _saveProfile,
                  style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50), backgroundColor: Colors.blue),
                  child: const Text('Save', style: TextStyle(color: Colors.black87)),
                ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(labelText: label, border: const UnderlineInputBorder()),
      ),
    );
  }
}
