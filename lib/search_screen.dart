import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'room_screen.dart';
import 'user_profile_page.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;
  final TextEditingController _controller = TextEditingController();
  List<Map<String, dynamic>> _rooms = [];
  List<Map<String, dynamic>> _users = [];
  bool _loading = false;
  String _query = '';

  static const Color _purple = Color(0xFFE040FB);
  static const Color _purpleDark = Color(0xFF7B1FA2);

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
    _tab.addListener(() {
      if (!_tab.indexIsChanging) setState(() {});
    });
  }

  @override
  void dispose() {
    _tab.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _search(String q) async {
    _query = q.trim();
    if (_query.isEmpty) {
      setState(() {
        _rooms = [];
        _users = [];
        _loading = false;
      });
      return;
    }
    setState(() => _loading = true);
    try {
      final roomRes = await Supabase.instance.client
          .from('rooms')
          .select('id, name, cover_image, description, country, room_number, mic_count, host_id')
          .eq('room_number', _query)
          .eq('is_active', true)
          .limit(20);

      // room country fallback: host_id → users.country
      final roomList = List<Map<String, dynamic>>.from(roomRes as List);
      for (var r in roomList) {
        final c = (r['country'] ?? '').toString();
        if (c.trim().isEmpty && r['host_id'] != null) {
          try {
            final u = await Supabase.instance.client
                .from('users')
                .select('country')
                .eq('id', r['host_id'])
                .maybeSingle();
            if (u != null && u['country'] != null) {
              r['country'] = u['country'];
            }
          } catch (_) {}
        }
      }

      final userRes = await Supabase.instance.client
          .from('users')
          .select('id, name, avatar_url, country, user_id_number')
          .eq('user_id_number', _query)
          .limit(20);

      if (!mounted) return;
      setState(() {
        _rooms = roomList;
        _users = List<Map<String, dynamic>>.from(userRes as List);
        _loading = false;
      });
    } catch (e) {
      debugPrint('search error: $e');
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      body: SafeArea(
        child: Column(
          children: [
            // === সার্চ বার ===
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          const SizedBox(width: 12),
                          Icon(Icons.search, color: Colors.grey.shade500, size: 20),
                          const SizedBox(width: 6),
                          Expanded(
                            child: TextField(
                              controller: _controller,
                              keyboardType: TextInputType.number,
                              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                              onChanged: _search,
                              style: const TextStyle(color: Colors.black87, fontSize: 15),
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                hintText: '',
                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                              ),
                            ),
                          ),
                          if (_controller.text.isNotEmpty)
                            GestureDetector(
                              onTap: () {
                                _controller.clear();
                                _search('');
                              },
                              child: Container(
                                margin: const EdgeInsets.only(right: 8),
                                width: 18, height: 18,
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade400,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.close, size: 12, color: Colors.white),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                      child: Text('Cancel',
                          style: TextStyle(color: _purple, fontSize: 14)),
                    ),
                  ),
                ],
              ),
            ),
            // === TabBar ===
            TabBar(
              controller: _tab,
              indicatorColor: _purple,
              labelColor: _purple,
              unselectedLabelColor: Colors.grey.shade600,
              indicatorSize: TabBarIndicatorSize.label,
              labelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              tabs: const [
                Tab(text: 'Room'),
                Tab(text: 'User'),
              ],
            ),
            const SizedBox(height: 6),
            // === TabBarView ===
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator(color: _purple))
                  : TabBarView(
                      controller: _tab,
                      children: [
                        _buildRoomsList(),
                        _buildUsersList(),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoomsList() {
    if (_query.isEmpty) return const SizedBox.shrink();
    if (_rooms.isEmpty) {
      return Center(
        child: Text('No room found',
            style: TextStyle(color: Colors.grey.shade500, fontSize: 14)),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: _rooms.length,
      itemBuilder: (_, i) {
        final r = _rooms[i];
        final cover = (r['cover_image'] ?? '').toString();
        final country = (r['country'] ?? '').toString();
        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => RoomScreen(
                  roomId: r['id'].toString(),
                  roomName: (r['name'] ?? '').toString(),
                  isHost: false,
                ),
              ),
            );
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: cover.startsWith('http')
                      ? Image.network(cover, width: 76, height: 76, fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _roomIconPlaceholder())
                      : _roomIconPlaceholder(),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (r['name'] ?? '').toString(),
                        style: const TextStyle(
                            color: Colors.black87,
                            fontSize: 16,
                            fontWeight: FontWeight.bold),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text(_countryToFlag(country),
                              style: const TextStyle(fontSize: 16)),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              (r['description'] ?? '').toString(),
                              style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _roomIconPlaceholder() {
    return Container(
      width: 76, height: 76,
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Icon(Icons.image, color: Colors.grey),
    );
  }

  Widget _buildUsersList() {
    if (_query.isEmpty) return const SizedBox.shrink();
    if (_users.isEmpty) {
      return Center(
        child: Text('No user found',
            style: TextStyle(color: Colors.grey.shade500, fontSize: 14)),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: _users.length,
      itemBuilder: (_, i) {
        final u = _users[i];
        final avatar = (u['avatar_url'] ?? '').toString();
        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => UserProfilePage(
                  userId: u['id'].toString(),
                ),
              ),
            );
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: Colors.grey.shade300,
                  backgroundImage: avatar.startsWith('http')
                      ? NetworkImage(avatar) as ImageProvider
                      : null,
                  child: !avatar.startsWith('http')
                      ? const Icon(Icons.person, color: Colors.grey)
                      : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    (u['name'] ?? 'User').toString(),
                    style: const TextStyle(
                        color: Colors.black87,
                        fontSize: 15,
                        fontWeight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _countryToFlag(String? country) {
    if (country == null || country.trim().isEmpty) return '🏳️';
    final c = country.trim().toLowerCase();
    const map = {
      'bangladesh': 'BD', 'india': 'IN', 'pakistan': 'PK', 'nepal': 'NP',
      'sri lanka': 'LK', 'philippines': 'PH', 'afghanistan': 'AF', 'albania': 'AL',
      'algeria': 'DZ', 'andorra': 'AD', 'angola': 'AO', 'argentina': 'AR',
      'armenia': 'AM', 'australia': 'AU', 'austria': 'AT', 'azerbaijan': 'AZ',
      'bahamas': 'BS', 'bahrain': 'BH', 'barbados': 'BB', 'belarus': 'BY',
      'belgium': 'BE', 'belize': 'BZ', 'benin': 'BJ', 'bhutan': 'BT',
      'bolivia': 'BO', 'bosnia': 'BA', 'botswana': 'BW', 'brazil': 'BR',
      'brunei': 'BN', 'bulgaria': 'BG', 'burkina faso': 'BF', 'burundi': 'BI',
      'cambodia': 'KH', 'cameroon': 'CM', 'canada': 'CA', 'cape verde': 'CV',
      'central african republic': 'CF', 'chad': 'TD', 'chile': 'CL', 'china': 'CN',
      'colombia': 'CO', 'comoros': 'KM', 'congo': 'CG', 'costa rica': 'CR',
      'croatia': 'HR', 'cuba': 'CU', 'cyprus': 'CY', 'czech republic': 'CZ',
      'denmark': 'DK', 'djibouti': 'DJ', 'dominica': 'DM', 'dominican republic': 'DO',
      'ecuador': 'EC', 'egypt': 'EG', 'el salvador': 'SV', 'equatorial guinea': 'GQ',
      'eritrea': 'ER', 'estonia': 'EE', 'eswatini': 'SZ', 'ethiopia': 'ET',
      'fiji': 'FJ', 'finland': 'FI', 'france': 'FR', 'gabon': 'GA',
      'gambia': 'GM', 'georgia': 'GE', 'germany': 'DE', 'ghana': 'GH',
      'greece': 'GR', 'grenada': 'GD', 'guatemala': 'GT', 'guinea': 'GN',
      'guinea-bissau': 'GW', 'guyana': 'GY', 'haiti': 'HT', 'honduras': 'HN',
      'hong kong': 'HK', 'hungary': 'HU', 'iceland': 'IS', 'indonesia': 'ID',
      'iran': 'IR', 'iraq': 'IQ', 'ireland': 'IE', 'israel': 'IL',
      'italy': 'IT', 'ivory coast': 'CI', 'jamaica': 'JM', 'japan': 'JP',
      'jordan': 'JO', 'kazakhstan': 'KZ', 'kenya': 'KE', 'kiribati': 'KI',
      'korea': 'KR', 'south korea': 'KR', 'kuwait': 'KW', 'kyrgyzstan': 'KG',
      'laos': 'LA', 'latvia': 'LV', 'lebanon': 'LB', 'lesotho': 'LS',
      'liberia': 'LR', 'libya': 'LY', 'liechtenstein': 'LI', 'lithuania': 'LT',
      'luxembourg': 'LU', 'macau': 'MO', 'madagascar': 'MG', 'malawi': 'MW',
      'malaysia': 'MY', 'maldives': 'MV', 'mali': 'ML', 'malta': 'MT',
      'marshall islands': 'MH', 'mauritania': 'MR', 'mauritius': 'MU', 'mexico': 'MX',
      'micronesia': 'FM', 'moldova': 'MD', 'monaco': 'MC', 'mongolia': 'MN',
      'montenegro': 'ME', 'morocco': 'MA', 'mozambique': 'MZ', 'myanmar': 'MM',
      'namibia': 'NA', 'nauru': 'NR', 'netherlands': 'NL', 'new zealand': 'NZ',
      'nicaragua': 'NI', 'niger': 'NE', 'nigeria': 'NG', 'north macedonia': 'MK',
      'norway': 'NO', 'oman': 'OM', 'palau': 'PW', 'palestine': 'PS',
      'panama': 'PA', 'papua new guinea': 'PG', 'paraguay': 'PY', 'peru': 'PE',
      'poland': 'PL', 'portugal': 'PT', 'qatar': 'QA', 'romania': 'RO',
      'russia': 'RU', 'rwanda': 'RW', 'saint kitts and nevis': 'KN',
      'saint lucia': 'LC', 'saint vincent': 'VC', 'samoa': 'WS', 'san marino': 'SM',
      'sao tome': 'ST', 'saudi arabia': 'SA', 'senegal': 'SN', 'serbia': 'RS',
      'seychelles': 'SC', 'sierra leone': 'SL', 'singapore': 'SG',
      'slovakia': 'SK', 'slovenia': 'SI', 'solomon islands': 'SB',
      'somalia': 'SO', 'south africa': 'ZA', 'south sudan': 'SS', 'spain': 'ES',
      'sudan': 'SD', 'suriname': 'SR', 'sweden': 'SE', 'switzerland': 'CH',
      'syria': 'SY', 'taiwan': 'TW', 'tajikistan': 'TJ', 'tanzania': 'TZ',
      'thailand': 'TH', 'timor-leste': 'TL', 'togo': 'TG', 'tonga': 'TO',
      'trinidad and tobago': 'TT', 'tunisia': 'TN', 'turkey': 'TR',
      'turkmenistan': 'TM', 'tuvalu': 'TV', 'uganda': 'UG', 'ukraine': 'UA',
      'united arab emirates': 'AE', 'united kingdom': 'GB', 'united states': 'US',
      'uruguay': 'UY', 'uzbekistan': 'UZ', 'vanuatu': 'VU', 'vatican': 'VA',
      'venezuela': 'VE', 'vietnam': 'VN', 'yemen': 'YE', 'zambia': 'ZM',
      'zimbabwe': 'ZW',
    };
    final code = map[c] ?? (c.length == 2 ? c.toUpperCase() : '');
    if (code.length != 2) return '🏳️';
    return String.fromCharCodes(code.codeUnits.map((u) => u + 127397));
  }
}
