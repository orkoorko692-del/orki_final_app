import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'settings_screen.dart';

class RoomInfoScreen extends StatefulWidget {
  final String? roomId;
  final String? roomName;
  final String? coverImage;
  final String? announcement;
  final String? country;
  const RoomInfoScreen({Key? key, this.roomId, this.roomName, this.coverImage, this.announcement, this.country}) : super(key: key);

  @override
  State<RoomInfoScreen> createState() => _RoomInfoScreenState();
}

class _RoomInfoScreenState extends State<RoomInfoScreen> {
  int _tab = 0;
  String? _country;


  @override
  void initState() {
    super.initState();
    _country = widget.country;
    _loadCountry();
  }

  Future<void> _loadCountry() async {
    if (widget.roomId == null || widget.roomId!.isEmpty) return;
    try {
      final data = await Supabase.instance.client
          .from('rooms')
          .select('country, host_id')
          .eq('id', widget.roomId!)
          .maybeSingle();
      String c = (data?['country'] ?? '').toString();
      if (c.trim().isEmpty && data?['host_id'] != null) {
        final u = await Supabase.instance.client
            .from('users')
            .select('country')
            .eq('id', data!['host_id'])
            .maybeSingle();
        c = (u?['country'] ?? '').toString();
      }
      if (mounted && c.trim().isNotEmpty) {
        setState(() => _country = c);
      }
    } catch (e) {
      debugPrint('load country error: $e');
    }
  }

  void _openSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SettingsScreen(
          roomId: widget.roomId,
          initialRoomName: widget.roomName,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top header
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                      child: Row(
                        children: [
                          Container(
                            width: 56, height: 56,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              color: const Color(0xFF2A2438),
                              image: (widget.coverImage != null && widget.coverImage!.startsWith('http'))
                                  ? DecorationImage(image: NetworkImage(widget.coverImage!), fit: BoxFit.cover)
                                  : null,
                            ),
                            child: !(widget.coverImage != null && widget.coverImage!.startsWith('http'))
                                ? const Icon(Icons.image, color: Colors.white24, size: 24)
                                : null,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(widget.roomName ?? '—',
                                    style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                                    overflow: TextOverflow.ellipsis),
                                const SizedBox(height: 4),
                                const Row(
                                  children: [
                                    Text('Member: —', style: TextStyle(color: Colors.white54, fontSize: 12)),
                                    SizedBox(width: 8),
                                    Text('|', style: TextStyle(color: Colors.white24, fontSize: 12)),
                                    SizedBox(width: 8),
                                    Text('Follower: —', style: TextStyle(color: Colors.white54, fontSize: 12)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.refresh, color: Colors.white54, size: 20),
                        ],
                      ),
                    ),

                    // Tabs
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                      child: Row(
                        children: [
                          _tabItem('Profile', 0),
                          const SizedBox(width: 22),
                          _tabItem('Member', 1),
                          const SizedBox(width: 22),
                          _tabItem('Activity', 2),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Announcement
                    _sectionHeader('Announcement'),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(27, 4, 16, 0),
                      child: Text(
                        (widget.announcement != null && widget.announcement!.isNotEmpty) ? widget.announcement! : '—',
                        style: const TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Country
                    _sectionHeader('Country'),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(27, 4, 16, 0),
                      child: Text(
                        ((_country != null && _country!.trim().isNotEmpty) ? '${_countryToFlagForInfo(_country)} ${_country!.trim()}' : '—'),
                        style: const TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Level
                    _sectionHeader('Level'),
                    const Padding(
                      padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
                      child: Row(
                        children: [
                          Text('LV —', style: TextStyle(color: Color(0xFFE040FB), fontSize: 17, fontWeight: FontWeight.bold)),
                          Spacer(),
                          Text('Rules >', style: TextStyle(color: Colors.white54, fontSize: 12)),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: Stack(
                          children: [
                            Container(height: 6, color: Colors.white.withOpacity(0.08)),
                            FractionallySizedBox(
                              widthFactor: 0.0,
                              child: Container(height: 6, decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF7B1FA2), Color(0xFFE040FB)]))),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.fromLTRB(16, 6, 16, 0),
                      child: Text('To upgrade : — / —', style: TextStyle(color: Colors.white38, fontSize: 11)),
                    ),
                    const SizedBox(height: 16),

                    // 5 option lines
                    _option('Room Rewards', '0'),
                    _option('Room Support', ''),
                    _option('Room Certification', ''),
                    _option('Room Activity', ''),
                    _option('Apply for Banner', ''),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),

            // Bottom buttons
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {},
                      child: Container(
                        height: 44,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          gradient: const LinearGradient(colors: [Color(0xFF7B1FA2), Color(0xFFE040FB)]),
                        ),
                        alignment: Alignment.center,
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.rocket_launch, color: Colors.white, size: 18),
                            SizedBox(width: 6),
                            Text('Top', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: _openSettings,
                      child: Container(
                        height: 44,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: const Color(0xFF4A148C),
                        ),
                        alignment: Alignment.center,
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.settings, color: Colors.white, size: 18),
                            SizedBox(width: 6),
                            Text('Setting', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tabItem(String title, int idx) {
    final selected = _tab == idx;
    return GestureDetector(
      onTap: () => setState(() => _tab = idx),
      child: Text(title, style: TextStyle(color: selected ? Colors.white : Colors.white38, fontSize: 15, fontWeight: selected ? FontWeight.bold : FontWeight.w500)),
    );
  }

  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
      child: Row(
        children: [
          Container(width: 3, height: 14, color: const Color(0xFFE040FB)),
          const SizedBox(width: 8),
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _option(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Expanded(child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 14))),
          if (value.isNotEmpty) Text(value, style: const TextStyle(color: Colors.white70, fontSize: 14)),
          const SizedBox(width: 4),
          const Icon(Icons.chevron_right, color: Colors.white38, size: 20),
        ],
      ),
    );
  }
}

// Country name -> flag emoji
String _countryToFlagForInfo(String? country) {
  if (country == null || country.trim().isEmpty) return '🏳️';
  final c = country.trim().toLowerCase();
  const map = {
    'bangladesh': 'BD', 'india': 'IN', 'pakistan': 'PK', 'nepal': 'NP', 'sri lanka': 'LK',
    'philippines': 'PH', 'afghanistan': 'AF', 'albania': 'AL', 'algeria': 'DZ', 'andorra': 'AD',
    'angola': 'AO', 'argentina': 'AR', 'armenia': 'AM', 'australia': 'AU', 'austria': 'AT',
    'azerbaijan': 'AZ', 'bahamas': 'BS', 'bahrain': 'BH', 'barbados': 'BB', 'belarus': 'BY',
    'belgium': 'BE', 'belize': 'BZ', 'benin': 'BJ', 'bhutan': 'BT', 'bolivia': 'BO',
    'bosnia': 'BA', 'botswana': 'BW', 'brazil': 'BR', 'brunei': 'BN', 'bulgaria': 'BG',
    'burkina faso': 'BF', 'burundi': 'BI', 'cambodia': 'KH', 'cameroon': 'CM', 'canada': 'CA',
    'cape verde': 'CV', 'central african republic': 'CF', 'chad': 'TD', 'chile': 'CL', 'china': 'CN',
    'colombia': 'CO', 'comoros': 'KM', 'congo': 'CG', 'costa rica': 'CR', 'croatia': 'HR',
    'cuba': 'CU', 'cyprus': 'CY', 'czech republic': 'CZ', 'denmark': 'DK', 'djibouti': 'DJ',
    'dominica': 'DM', 'dominican republic': 'DO', 'ecuador': 'EC', 'egypt': 'EG', 'el salvador': 'SV',
    'equatorial guinea': 'GQ', 'eritrea': 'ER', 'estonia': 'EE', 'eswatini': 'SZ', 'ethiopia': 'ET',
    'fiji': 'FJ', 'finland': 'FI', 'france': 'FR', 'gabon': 'GA', 'gambia': 'GM',
    'georgia': 'GE', 'germany': 'DE', 'ghana': 'GH', 'greece': 'GR', 'grenada': 'GD',
    'guatemala': 'GT', 'guinea': 'GN', 'guinea-bissau': 'GW', 'guyana': 'GY', 'haiti': 'HT',
    'honduras': 'HN', 'hong kong': 'HK', 'hungary': 'HU', 'iceland': 'IS', 'indonesia': 'ID',
    'iran': 'IR', 'iraq': 'IQ', 'ireland': 'IE', 'israel': 'IL', 'italy': 'IT',
    'ivory coast': 'CI', 'jamaica': 'JM', 'japan': 'JP', 'jordan': 'JO', 'kazakhstan': 'KZ',
    'kenya': 'KE', 'kiribati': 'KI', 'korea': 'KR', 'kuwait': 'KW', 'kyrgyzstan': 'KG',
    'laos': 'LA', 'latvia': 'LV', 'lebanon': 'LB', 'lesotho': 'LS', 'liberia': 'LR',
    'libya': 'LY', 'liechtenstein': 'LI', 'lithuania': 'LT', 'luxembourg': 'LU', 'macau': 'MO',
    'madagascar': 'MG', 'malawi': 'MW', 'malaysia': 'MY', 'maldives': 'MV', 'mali': 'ML',
    'malta': 'MT', 'marshall islands': 'MH', 'mauritania': 'MR', 'mauritius': 'MU', 'mexico': 'MX',
    'micronesia': 'FM', 'moldova': 'MD', 'monaco': 'MC', 'mongolia': 'MN', 'montenegro': 'ME',
    'morocco': 'MA', 'mozambique': 'MZ', 'myanmar': 'MM', 'namibia': 'NA', 'nauru': 'NR',
    'netherlands': 'NL', 'new zealand': 'NZ', 'nicaragua': 'NI', 'niger': 'NE', 'nigeria': 'NG',
    'north macedonia': 'MK', 'norway': 'NO', 'oman': 'OM', 'palau': 'PW', 'palestine': 'PS',
    'panama': 'PA', 'papua new guinea': 'PG', 'paraguay': 'PY', 'peru': 'PE', 'poland': 'PL',
    'portugal': 'PT', 'qatar': 'QA', 'romania': 'RO', 'russia': 'RU', 'rwanda': 'RW',
    'saint kitts and nevis': 'KN', 'saint lucia': 'LC', 'saint vincent': 'VC', 'samoa': 'WS',
    'san marino': 'SM', 'sao tome': 'ST', 'saudi arabia': 'SA', 'senegal': 'SN', 'serbia': 'RS',
    'seychelles': 'SC', 'sierra leone': 'SL', 'singapore': 'SG', 'slovakia': 'SK', 'slovenia': 'SI',
    'solomon islands': 'SB', 'somalia': 'SO', 'south africa': 'ZA', 'south korea': 'KR',
    'south sudan': 'SS', 'spain': 'ES', 'sudan': 'SD', 'suriname': 'SR', 'sweden': 'SE',
    'switzerland': 'CH', 'syria': 'SY', 'taiwan': 'TW', 'tajikistan': 'TJ', 'tanzania': 'TZ',
    'thailand': 'TH', 'timor-leste': 'TL', 'togo': 'TG', 'tonga': 'TO', 'trinidad and tobago': 'TT',
    'tunisia': 'TN', 'turkey': 'TR', 'turkmenistan': 'TM', 'tuvalu': 'TV', 'uganda': 'UG',
    'ukraine': 'UA', 'united arab emirates': 'AE', 'united kingdom': 'GB', 'united states': 'US',
    'uruguay': 'UY', 'uzbekistan': 'UZ', 'vanuatu': 'VU', 'vatican': 'VA', 'venezuela': 'VE',
    'vietnam': 'VN', 'yemen': 'YE', 'zambia': 'ZM', 'zimbabwe': 'ZW',
  };
  final code = map[c] ?? (c.length == 2 ? c.toUpperCase() : '');
  if (code.length != 2) return '🏳️';
  return String.fromCharCodes(code.codeUnits.map((u) => u + 127397));
}

