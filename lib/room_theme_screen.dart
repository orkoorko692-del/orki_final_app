import 'dart:io';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'wallet_page.dart';

class RoomThemeItem {
  final String id;
  final String name;
  final String assetOrUrl;
  final int priceGolds;
  final int priceDays;
  final bool isFree;
  final bool isSovereign;
  const RoomThemeItem({
    required this.id,
    required this.name,
    required this.assetOrUrl,
    this.priceGolds = 0,
    this.priceDays = 0,
    this.isFree = false,
    this.isSovereign = false,
  });
}

class RoomThemeScreen extends StatefulWidget {
  final String? roomId;
  const RoomThemeScreen({super.key, this.roomId});
  @override
  State<RoomThemeScreen> createState() => _RoomThemeScreenState();
}

class _RoomThemeScreenState extends State<RoomThemeScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;
  int _goldBalance = 0;
  String? _currentTheme;

  // ৫% কম দাম: reference 5000/7d -> 4750, 10000/day -> 9500
  static const List<RoomThemeItem> _themes = [
    RoomThemeItem(
      id: 'them1',
      name: 'Theme 1',
      assetOrUrl: 'assets/room_themes/them1.jpg',
      isFree: true,
    ),
    RoomThemeItem(
      id: 'them2',
      name: 'Theme 2',
      assetOrUrl: 'assets/room_themes/them2.jpg',
      isFree: true,
    ),
    RoomThemeItem(
      id: 'them3',
      name: 'Theme 3',
      assetOrUrl: 'assets/room_themes/them3.jpg',
      isFree: true,
    ),
    RoomThemeItem(
      id: 'them4',
      name: 'Theme 4',
      assetOrUrl: 'assets/room_themes/them4.jpg',
      isFree: true,
    ),
    RoomThemeItem(
      id: 'them5',
      name: 'Theme 5',
      assetOrUrl: 'assets/room_themes/them5.jpg',
      isFree: true,
    ),
    RoomThemeItem(
      id: 'them6',
      name: 'Theme 6',
      assetOrUrl: 'assets/room_themes/them6.jpg',
      isFree: true,
    ),
    RoomThemeItem(
      id: 'them7',
      name: 'Theme 7',
      assetOrUrl: 'assets/room_themes/them7.jpg',
      isFree: true,
    ),
    RoomThemeItem(
      id: 'them8',
      name: 'Theme 8',
      assetOrUrl: 'assets/room_themes/them8.jpg',
      isFree: true,
    ),
    RoomThemeItem(
      id: 'them9',
      name: 'Theme 9',
      assetOrUrl: 'assets/room_themes/them9.jpg',
      isFree: true,
    ),
    RoomThemeItem(
      id: 'them10',
      name: 'Theme 10',
      assetOrUrl: 'assets/room_themes/them10.jpg',
      isFree: true,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 3, vsync: this);
    _loadBalance();
    _loadCurrentTheme();
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  Future<void> _loadBalance() async {
    try {
      final uid = Supabase.instance.client.auth.currentUser?.id;
      if (uid == null) return;
      final data = await Supabase.instance.client
          .from('users')
          .select('coins')
          .eq('id', uid)
          .maybeSingle();
      if (mounted && data != null) {
        final c = data['coins'];
        _goldBalance = c is int ? c : int.tryParse(c.toString()) ?? 0;
        setState(() {});
      }
    } catch (e) {
      debugPrint('balance load error: $e');
    }
  }

  Future<void> _loadCurrentTheme() async {
    if (widget.roomId == null) return;
    try {
      final data = await Supabase.instance.client
          .from('rooms')
          .select('theme')
          .eq('id', widget.roomId!)
          .maybeSingle();
      if (mounted && data != null) {
        setState(() => _currentTheme = data['theme']?.toString());
      }
    } catch (e) {
      debugPrint('theme load error: $e');
    }
  }

  Future<bool> _spendGolds(int cost) async {
    if (cost <= 0) return true;
    if (_goldBalance < cost) return false;
    try {
      final uid = Supabase.instance.client.auth.currentUser?.id;
      if (uid == null) return false;
      final newBal = _goldBalance - cost;
      await Supabase.instance.client
          .from('users')
          .update({'coins': newBal}).eq('id', uid);
      if (mounted) setState(() => _goldBalance = newBal);
      return true;
    } catch (e) {
      debugPrint('spend error: $e');
      return false;
    }
  }

  Future<void> _applyTheme(String themeId) async {
    if (widget.roomId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Room ID missing')),
      );
      return;
    }
    try {
      await Supabase.instance.client
          .from('rooms')
          .update({'theme': themeId}).eq('id', widget.roomId!);
      if (mounted) {
        setState(() => _currentTheme = themeId);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Theme applied')),
        );
      }
    } catch (e) {
      debugPrint('apply theme error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed: $e')),
        );
      }
    }
  }

  Future<void> _buyTheme(RoomThemeItem t) async {
    if (t.isFree) {
      await _applyTheme(t.id);
      return;
    }
    if (_goldBalance < t.priceGolds) {
      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const WalletPage()),
      );
      _loadBalance();
      return;
    }
    final ok = await _spendGolds(t.priceGolds);
    if (!ok) return;
    try {
      final uid = Supabase.instance.client.auth.currentUser?.id;
      if (uid == null) return;
      final expiresAt =
          DateTime.now().add(Duration(days: t.priceDays)).toIso8601String();
      await Supabase.instance.client.from('user_themes').insert({
        'user_id': uid,
        'theme_id': t.id,
        'name': t.name,
        'image_url': t.assetOrUrl,
        'expires_at': expiresAt,
        'active': false,
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Purchased!')),
        );
        _tab.animateTo(1);
      }
    } catch (e) {
      debugPrint('purchase error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Purchase failed: $e')),
        );
      }
    }
  }

  Future<void> _openCustomTheme() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _CustomThemePage(
          roomId: widget.roomId,
          goldBalance: _goldBalance,
        ),
      ),
    );
    _loadBalance();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E1E),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Theme',
            style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: Row(children: [
                const Icon(Icons.monetization_on, color: Colors.amber, size: 18),
                const SizedBox(width: 4),
                Text('$_goldBalance',
                    style: const TextStyle(color: Colors.white, fontSize: 13)),
              ]),
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tab,
          indicatorColor: const Color(0xFFE040FB),
          labelColor: Colors.white,
          unselectedLabelColor: Colors.grey,
          tabs: const [
            Tab(text: 'Theme'),
            Tab(text: 'My'),
            Tab(text: 'Customize'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tab,
        children: [
          _buildThemesGrid(),
          _buildMyThemes(),
          _CustomThemePage(
            roomId: widget.roomId,
            goldBalance: _goldBalance,
          ),
        ],
      ),
    );
  }

  Widget _buildThemesGrid() {
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.72,
      ),
      itemCount: _themes.length,
      itemBuilder: (_, i) {
        final t = _themes[i];
        final isSelected = _currentTheme == t.id;
        return GestureDetector(
          onTap: () => _buyTheme(t),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? const Color(0xFFE040FB) : Colors.transparent,
                width: 2,
              ),
              image: DecorationImage(
                image: t.assetOrUrl.startsWith('http')
                    ? NetworkImage(t.assetOrUrl) as ImageProvider
                    : AssetImage(t.assetOrUrl),
                fit: BoxFit.cover,
              ),
            ),
            child: Stack(
              children: [
                if (t.isSovereign)
                  Positioned(
                    top: 6, left: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD4AF37),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text('SOVEREIGN',
                          style: TextStyle(color: Colors.black, fontSize: 8, fontWeight: FontWeight.bold)),
                    ),
                  ),
                if (isSelected)
                  const Positioned(
                    top: 6, right: 6,
                    child: Icon(Icons.check_circle, color: Color(0xFFE040FB), size: 20),
                  ),
                Positioned(
                  bottom: 0, left: 0, right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      borderRadius: BorderRadius.vertical(bottom: Radius.circular(10)),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter, end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black87],
                      ),
                    ),
                    child: Text(
                      t.isFree ? 'Free' : '${t.priceGolds} golds/${t.priceDays} Days',
                      style: const TextStyle(color: Colors.white, fontSize: 11),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMyThemes() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: Supabase.instance.client
          .from('user_themes')
          .select()
          .eq('user_id', Supabase.instance.client.auth.currentUser?.id ?? '')
          .order('created_at', ascending: false),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFFE040FB)));
        }
        final list = snap.data ?? [];
        if (list.isEmpty) {
          return const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.inbox, color: Colors.grey, size: 60),
                SizedBox(height: 8),
                Text('Empty~', style: TextStyle(color: Colors.grey, fontSize: 14)),
              ],
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: list.length,
          itemBuilder: (_, i) {
            final item = list[i];
            final exp = DateTime.tryParse(item['expires_at']?.toString() ?? '');
            final daysLeft = exp != null ? exp.difference(DateTime.now()).inDays : 0;
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF2C2C3E),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      item['image_url'] ?? '',
                      width: 60, height: 60, fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(Icons.image, color: Colors.grey),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item['name'] ?? '',
                            style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text('$daysLeft days left',
                            style: const TextStyle(color: Colors.grey, fontSize: 12)),
                      ],
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () => _applyTheme(item['theme_id'] ?? ''),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE040FB),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    ),
                    child: const Text('Use', style: TextStyle(fontSize: 12, color: Colors.white)),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildCustomizeTab() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const SizedBox(height: 20),
          Expanded(
            child: GestureDetector(
              onTap: _openCustomTheme,
              child: Container(
                width: 220,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.grey.shade600, width: 1.5),
                ),
                child: const Center(
                  child: Icon(Icons.add, color: Colors.grey, size: 50),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text('Tap + to upload your custom theme',
              style: TextStyle(color: Colors.grey, fontSize: 12)),
        ],
      ),
    );
  }
}

class _CustomThemePage extends StatefulWidget {
  final String? roomId;
  final int goldBalance;
  const _CustomThemePage({this.roomId, required this.goldBalance});
  @override
  State<_CustomThemePage> createState() => _CustomThemePageState();
}

class _CustomThemePageState extends State<_CustomThemePage> {
  XFile? _pickedFile;
  int _days = 30;

  // ৫% কম: reference 10000/day -> 9500/day
  int get _totalPrice => 9500 * _days;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final f = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (f != null && mounted) setState(() => _pickedFile = f);
  }

  Future<void> _pickDays() async {
    int temp = _days;
    await showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF2C2C3E),
      builder: (ctx) => SizedBox(
        height: 280,
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () { setState(() => _days = temp); Navigator.pop(ctx); },
                child: const Text('Confirm', style: TextStyle(color: Color(0xFFE040FB), fontSize: 14)),
              ),
            ),
            Expanded(
              child: ListWheelScrollView.useDelegate(
                itemExtent: 36,
                diameterRatio: 1.6,
                physics: const FixedExtentScrollPhysics(),
                onSelectedItemChanged: (i) => temp = 1 + i,
                childDelegate: ListWheelChildBuilderDelegate(
                  childCount: 30, // 1..30
                  builder: (_, i) => Center(
                    child: Text('${1 + i}',
                        style: TextStyle(
                          color: (1 + i) == temp ? const Color(0xFFE040FB) : Colors.white70,
                          fontSize: 16,
                        )),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirm() async {
    if (_pickedFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please pick an image first')),
      );
      return;
    }
    if (widget.goldBalance < _totalPrice) {
      await Navigator.push(context, MaterialPageRoute(builder: (_) => const WalletPage()));
      return;
    }
    // এখানে ছবি Supabase Storage-এ আপলোড করতে হবে (bucket: room_themes)
    try {
      final uid = Supabase.instance.client.auth.currentUser?.id;
      if (uid == null) return;
      final bytes = await _pickedFile!.readAsBytes();
      final path = 'themes/${uid}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      await Supabase.instance.client.storage.from('room_themes').uploadBinary(path, bytes);
      final url = Supabase.instance.client.storage.from('room_themes').getPublicUrl(path);
      await Supabase.instance.client.from('rooms').update({'theme': url}).eq('id', widget.roomId!);
      // coins কাটা
      final newBal = widget.goldBalance - _totalPrice;
      await Supabase.instance.client.from('users').update({'coins': newBal}).eq('id', uid);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      debugPrint('custom theme error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E1E),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Custom Theme',
            style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 30),
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                width: 220, height: 280,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.grey.shade600, width: 1.5),
                  image: _pickedFile != null
                      ? DecorationImage(image: FileImage(File(_pickedFile!.path)), fit: BoxFit.cover)
                      : null,
                ),
                child: _pickedFile == null
                    ? const Center(child: Icon(Icons.add, color: Colors.grey, size: 50))
                    : null,
              ),
            ),
            const SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Validity period (Days)', style: TextStyle(color: Colors.white, fontSize: 15)),
                GestureDetector(
                  onTap: _pickDays,
                  child: Row(children: [
                    Text('$_days days', style: const TextStyle(color: Colors.white, fontSize: 15)),
                    const Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 14),
                  ]),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text('*9500 golds/ Day\n*The review will be completed within 72 hours, please be patient',
                  style: TextStyle(color: Colors.grey, fontSize: 12)),
            ),
            const Spacer(),
            GestureDetector(
              onTap: _confirm,
              child: Container(
                height: 46,
                width: 220,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(23),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF7B1FA2), Color(0xFFE040FB)],
                  ),
                ),
                alignment: Alignment.center,
                child: Text('$_totalPrice golds/$_days Days',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
              ),
            ),
            const SizedBox(height: 16),
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.headset_mic, color: Color(0xFFE040FB), size: 18),
                SizedBox(width: 6),
                Text('Contact us', style: TextStyle(color: Color(0xFFE040FB), fontSize: 13)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
