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
      backgroundColor: Colors.white,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final h = constraints.maxHeight;

          Widget tapArea({required double top, required double height, required Widget child, VoidCallback? onTap}) {
            return Positioned(
              left: 0, right: 0,
              top: h * top,
              height: h * height,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onTap,
                child: child,
              ),
            );
          }

          return Stack(
            children: [
              // ব্যাকগ্রাউন্ড ছবি
              Positioned.fill(
                child: Image.asset('assets/edit_profile_bg.jpg', fit: BoxFit.cover),
              ),

              // Top Bar — ← (back) ও Cancel
              Positioned(
                top: 0, left: 0, right: 0,
                height: h * 0.06,
                child: SafeArea(
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.black),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const Expanded(
                        child: Text('Edit Profile',
                            style: TextStyle(color: Colors.black, fontSize: 20, fontWeight: FontWeight.bold)),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('✓ Cancel', style: TextStyle(color: Colors.grey, fontSize: 14)),
                      ),
                    ],
                  ),
                ),
              ),

              // Avatar (গোল) — ট্যাপে _pickImage
              Positioned(
                top: h * 0.07,
                left: 0, right: 0,
                height: h * 0.19,
                child: Center(
                  child: GestureDetector(
                    onTap: _pickImage,
                    child: Container(
                      width: w * 0.42, height: w * 0.42,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFF7B1FA2), width: 3),
                        image: _image != null
                            ? DecorationImage(image: FileImage(_image!), fit: BoxFit.cover)
                            : null,
                      ),
                      child: _image == null
                          ? const Icon(Icons.person, size: 60, color: Colors.grey)
                          : null,
                    ),
                  ),
                ),
              ),

              // "Change Avatar" ট্যাপ
              tapArea(
                top: 0.26, height: 0.05,
                onTap: _pickImage,
                child: const SizedBox(),
              ),

              // Username ফিল্ড
              tapArea(
                top: 0.33, height: 0.07,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: w * 0.08),
                  child: TextField(
                    controller: _nameController,
                    style: const TextStyle(color: Colors.black, fontSize: 15),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Username',
                      hintStyle: TextStyle(color: Colors.grey),
                      contentPadding: EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
              ),

              // DOB ফিল্ড
              tapArea(
                top: 0.42, height: 0.07,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: w * 0.08),
                  child: TextField(
                    controller: _dobController,
                    style: const TextStyle(color: Colors.black, fontSize: 15),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      hintText: 'YYYY-MM-DD',
                      hintStyle: TextStyle(color: Colors.grey),
                      contentPadding: EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
              ),

              // Gender — ৩টি ট্যাপ এরিয়া (Male/Female/Other)
              Positioned(
                top: h * 0.51, height: h * 0.07,
                left: w * 0.06, right: w * 0.06,
                child: Row(
                  children: [
                    Expanded(child: GestureDetector(
                      onTap: () => setState(() => _gender = 'Male'),
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _gender == 'Male' ? const Color(0xFF7B1FA2) : Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text('Male', style: TextStyle(
                          color: _gender == 'Male' ? Colors.white : Colors.black,
                          fontSize: 14, fontWeight: FontWeight.w600)),
                      ),
                    )),
                    Expanded(child: GestureDetector(
                      onTap: () => setState(() => _gender = 'Female'),
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _gender == 'Female' ? const Color(0xFF7B1FA2) : Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text('Female', style: TextStyle(
                          color: _gender == 'Female' ? Colors.white : Colors.black,
                          fontSize: 14, fontWeight: FontWeight.w600)),
                      ),
                    )),
                    Expanded(child: GestureDetector(
                      onTap: () => setState(() => _gender = 'Other'),
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _gender == 'Other' ? const Color(0xFF7B1FA2) : Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text('Other', style: TextStyle(
                          color: _gender == 'Other' ? Colors.white : Colors.black,
                          fontSize: 14, fontWeight: FontWeight.w600)),
                      ),
                    )),
                  ],
                ),
              ),

              // Country ফিল্ড
              tapArea(
                top: 0.60, height: 0.07,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: w * 0.08),
                  child: TextField(
                    controller: _countryController,
                    style: const TextStyle(color: Colors.black, fontSize: 15),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Country',
                      hintStyle: TextStyle(color: Colors.grey),
                      contentPadding: EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
              ),

              // Province ফিল্ড
              tapArea(
                top: 0.69, height: 0.07,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: w * 0.08),
                  child: TextField(
                    controller: _provinceController,
                    style: const TextStyle(color: Colors.black, fontSize: 15),
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Province',
                      hintStyle: TextStyle(color: Colors.grey),
                      contentPadding: EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
              ),

              // Bio ফিল্ড
              tapArea(
                top: 0.78, height: 0.09,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: w * 0.08),
                  child: TextField(
                    controller: _bioController,
                    style: const TextStyle(color: Colors.black, fontSize: 15),
                    maxLines: 2,
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      hintText: "What's up (Bio)",
                      hintStyle: TextStyle(color: Colors.grey),
                      contentPadding: EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
              ),

              // Save Changes বাটন
              Positioned(
                top: h * 0.92, height: h * 0.07,
                left: w * 0.06, right: w * 0.06,
                child: GestureDetector(
                  onTap: _isLoading ? null : _saveProfile,
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF4A148C), Color(0xFFE040FB)],
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: _isLoading
                        ? const SizedBox(width: 22, height: 22,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Text('Save Changes',
                            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
