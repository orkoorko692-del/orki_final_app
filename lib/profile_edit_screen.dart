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
      backgroundColor: const Color(0xFFF7F5FA),
      body: SafeArea(
        child: Column(
          children: [
            // ===== Purple AppBar =====
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
              decoration: const BoxDecoration(
                gradient: LinearGradient(colors: [Color(0xFF7B1FA2), Color(0xFF9C27B0)]),
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Expanded(
                    child: Text('Profile',
                        style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 40),
                ],
              ),
            ),

            // ===== Content =====
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  // Avatar header
                  Container(
                    color: Colors.white,
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: const [
                              Text('Profile',
                                  style: TextStyle(color: Colors.black87, fontSize: 16, fontWeight: FontWeight.w600)),
                              SizedBox(height: 4),
                              Text('Tap the photo to change your avatar',
                                  style: TextStyle(color: Colors.black38, fontSize: 12)),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: _pickImage,
                          child: Container(
                            width: 72, height: 72,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: const Color(0xFF7B1FA2), width: 2),
                              image: _image != null
                                  ? DecorationImage(image: FileImage(_image!), fit: BoxFit.cover)
                                  : null,
                            ),
                            child: _image == null
                                ? const Icon(Icons.person, size: 34, color: Colors.black26)
                                : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),

                  // ===== Info rows =====
                  _row('Username', _nameController.text.isEmpty ? '—' : _nameController.text, onTap: () => _editDialog(context, 'Username', _nameController)),
                  _divider(),
                  _row('Gender', _gender, onTap: () => _genderDialog(context)),
                  _divider(),
                  _row('Date of Birth', _dobController.text.isEmpty ? '—' : _dobController.text, onTap: () => _editDialog(context, 'Date of Birth (YYYY-MM-DD)', _dobController)),
                  const SizedBox(height: 8),

                  _row('Country', _countryController.text.isEmpty ? '—' : _countryController.text, onTap: () => _editDialog(context, 'Country', _countryController)),
                  _divider(),
                  _row('Province', _provinceController.text.isEmpty ? '—' : _provinceController.text, onTap: () => _editDialog(context, 'Province', _provinceController)),
                  _divider(),
                  _row("What's up", _bioController.text.isEmpty ? '—' : _bioController.text, onTap: () => _editDialog(context, "What's up (Bio)", _bioController)),
                  const SizedBox(height: 24),

                  // Save button
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: GestureDetector(
                      onTap: _isLoading ? null : _saveProfile,
                      child: Container(
                        height: 50,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(25),
                          gradient: const LinearGradient(colors: [Color(0xFF7B1FA2), Color(0xFFE040FB)]),
                          boxShadow: [
                            BoxShadow(color: const Color(0xFFE040FB).withOpacity(0.30), blurRadius: 12, spreadRadius: 1),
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
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        color: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            Expanded(
              child: Text(label,
                  style: const TextStyle(color: Colors.black87, fontSize: 15)),
            ),
            Text(value,
                style: const TextStyle(color: Colors.black45, fontSize: 14),
                overflow: TextOverflow.ellipsis),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right, color: Colors.black26, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _divider() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.only(left: 16),
      child: const Divider(height: 1, thickness: 0.5, color: Color(0xFFEEEEEE)),
    );
  }

  Future<void> _editDialog(BuildContext context, String title, TextEditingController controller) async {
    final c = TextEditingController(text: controller.text);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        title: Text(title, style: const TextStyle(color: Colors.black87, fontSize: 16)),
        content: TextField(
          controller: c,
          style: const TextStyle(color: Colors.black87),
          decoration: InputDecoration(
            hintText: 'Enter $title',
            hintStyle: const TextStyle(color: Colors.black26),
            filled: true,
            fillColor: const Color(0xFFF7F5FA),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: Colors.black38)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, c.text.trim()),
            child: const Text('Save', style: TextStyle(color: Color(0xFF7B1FA2), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
    if (result != null) {
      setState(() => controller.text = result);
    }
  }

  Future<void> _genderDialog(BuildContext context) async {
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text('Gender', style: TextStyle(color: Colors.black87, fontSize: 16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: ['Male', 'Female', 'Other'].map((g) => ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(g, style: const TextStyle(color: Colors.black87)),
            trailing: _gender == g ? const Icon(Icons.check, color: Color(0xFF7B1FA2)) : null,
            onTap: () => Navigator.pop(ctx, g),
          )).toList(),
        ),
      ),
    );
    if (result != null) {
      setState(() => _gender = result);
    }
  }
}
