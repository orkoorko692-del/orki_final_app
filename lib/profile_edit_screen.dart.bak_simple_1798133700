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
      final data = await Supabase.instance.client
          .from('users')
          .select()
          .eq('id', userId!)
          .maybeSingle();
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
      setState(() {
        _image = File(pickedFile.path);
      });
    }
  }

  Future<void> _saveProfile() async {
    setState(() => _isLoading = true);
    try {
      final userId = await LocalService.getData('user_id');
      if (userId == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('আগে লগইন করুন')),
          );
          setState(() => _isLoading = false);
        }
        return;
      }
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

      await Supabase.instance.client.from('users').update(updateData).eq('id', userId!);
      await LocalService.saveData('user_name', _nameController.text.trim());
      await LocalService.saveData('user_avatar', avatarUrl ?? (await LocalService.getData('user_avatar') ?? ''));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ প্রোফাইল আপডেট হয়েছে!')),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A0033),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1A0033), Color(0xFF2A0845), Color(0xFF1A0033)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // AppBar
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Expanded(
                      child: Text('Edit Profile',
                          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel', style: TextStyle(color: Colors.white54, fontSize: 13)),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Avatar
                      Center(
                        child: GestureDetector(
                          onTap: _pickImage,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Container(
                                width: 110, height: 110,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: const Color(0xFFE040FB), width: 2.5),
                                  boxShadow: [
                                    BoxShadow(color: const Color(0xFFE040FB).withOpacity(0.4), blurRadius: 14, spreadRadius: 2),
                                  ],
                                  image: _image != null
                                      ? DecorationImage(image: FileImage(_image!), fit: BoxFit.cover)
                                      : null,
                                ),
                                child: _image == null
                                    ? const Icon(Icons.person, size: 54, color: Colors.white24)
                                    : null,
                              ),
                              Positioned(
                                bottom: 0, right: 0,
                                child: Container(
                                  width: 34, height: 34,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: const LinearGradient(colors: [Color(0xFF7B1FA2), Color(0xFFE040FB)]),
                                    border: Border.all(color: const Color(0xFF1A0033), width: 2),
                                  ),
                                  child: const Icon(Icons.camera_alt, color: Colors.white, size: 16),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Center(
                        child: Text('Tap to change photo',
                            style: TextStyle(color: Colors.white38, fontSize: 12)),
                      ),
                      const SizedBox(height: 22),

                      // Username
                      _label('Username'),
                      _field(_nameController, 'Your name'),
                      const SizedBox(height: 16),

                      // DOB
                      _label('Date of Birth (YYYY-MM-DD)'),
                      _field(_dobController, 'YYYY-MM-DD'),
                      const SizedBox(height: 16),

                      // Gender
                      _label('Gender'),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(child: _genderChip('Male')),
                          const SizedBox(width: 10),
                          Expanded(child: _genderChip('Female')),
                          const SizedBox(width: 10),
                          Expanded(child: _genderChip('Other')),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Country
                      _label('Country'),
                      _field(_countryController, 'Country'),
                      const SizedBox(height: 16),

                      // Province
                      _label('Province'),
                      _field(_provinceController, 'Enter your province / state'),
                      const SizedBox(height: 16),

                      // Bio
                      _label("Bio (What's up)"),
                      _field(_bioController, "Hey there! What's on your mind?", maxLines: 3),
                      const SizedBox(height: 26),

                      // Save Changes
                      GestureDetector(
                        onTap: _isLoading ? null : _saveProfile,
                        child: Container(
                          height: 52,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(26),
                            gradient: const LinearGradient(colors: [Color(0xFF7B1FA2), Color(0xFFE040FB)]),
                            boxShadow: [
                              BoxShadow(color: const Color(0xFFE040FB).withOpacity(0.4), blurRadius: 14, spreadRadius: 1),
                            ],
                          ),
                          alignment: Alignment.center,
                          child: _isLoading
                              ? const SizedBox(width: 22, height: 22,
                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                              : const Text('Save Changes',
                                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6, left: 4),
      child: Text(text,
          style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }

  Widget _field(TextEditingController controller, String hint, {int maxLines = 1}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE040FB).withOpacity(0.25), width: 1),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        style: const TextStyle(color: Colors.white, fontSize: 15),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.white38),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        ),
      ),
    );
  }

  Widget _genderChip(String value) {
    final selected = _gender == value;
    return GestureDetector(
      onTap: () => setState(() => _gender = value),
      child: Container(
        height: 42,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(21),
          gradient: selected
              ? const LinearGradient(colors: [Color(0xFF7B1FA2), Color(0xFFE040FB)])
              : null,
          color: selected ? null : Colors.white.withOpacity(0.06),
          border: Border.all(
            color: selected ? Colors.transparent : const Color(0xFFE040FB).withOpacity(0.25),
            width: 1,
          ),
        ),
        child: Text(
          value,
          style: TextStyle(
            color: selected ? Colors.white : Colors.white70,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
