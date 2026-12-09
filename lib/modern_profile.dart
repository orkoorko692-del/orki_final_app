import 'package:flutter/material.dart';
import 'settings_page.dart';

class ModernProfilePage extends StatelessWidget {
  const ModernProfilePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F5),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeaderSection(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  _buildQuickActions(),
                  const SizedBox(height: 20),
                  _buildWalletSection(),
                  const SizedBox(height: 16),
                  _buildListItem(
                    icon: Icons.mail_rounded,
                    iconColor: Colors.blue,
                    title: 'Invite Friends to Earn Coins',
                    trailing: const Icon(Icons.monetization_on, color: Colors.amber),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(16)),
                    child: Column(
                      children: [
                        _buildListItem(icon: Icons.shield, iconColor: Colors.orange, title: 'Family'),
                        _buildDivider(),
                        _buildListItem(icon: Icons.sports_esports, iconColor: Colors.blueAccent, title: 'Game Level'),
                        _buildDivider(),
                        _buildListItem(icon: Icons.favorite, iconColor: Colors.pink, title: 'Relationship'),
                        _buildDivider(),
                        _buildListItem(icon: Icons.star, iconColor: Colors.green, title: 'Official Room'),
                        _buildDivider(),
                        _buildListItem(
                          icon: Icons.settings, 
                          iconColor: Colors.blue, 
                          title: 'Setting',
                          onTap: () {
                            Navigator.push(context, MaterialPageRoute(builder: (context) => const SettingsPage()));
                          },
                        ),
                      ],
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

  Widget _buildHeaderSection() {
    return Container(
      padding: const EdgeInsets.only(top: 50, left: 20, right: 20, bottom: 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(colors: [Color(0xFFE0F7FA), Color(0xFFF5F8F5)], begin: Alignment.topCenter, end: Alignment.bottomCenter),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const CircleAvatar(radius: 40, backgroundImage: NetworkImage('https://i.pravatar.cc/150?img=11')),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text('ORKO', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, fontStyle: FontStyle.italic)),
                      const SizedBox(width: 8),
                      Icon(Icons.edit, size: 18, color: Colors.grey[700]),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text('ID: 256771', style: TextStyle(color: Colors.grey, fontSize: 14)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _buildBadge('83', Colors.orange),
                      const SizedBox(width: 4),
                      _buildBadge('87', Colors.purpleAccent),
                      const SizedBox(width: 4),
                      _buildBadge('43', Colors.blue),
                      const SizedBox(width: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(color: Colors.purple, borderRadius: BorderRadius.circular(10)),
                        child: const Text('Lord', style: TextStyle(color: Colors.black87, fontSize: 10)),
                      )
                    ],
                  )
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem('16', 'Follow'),
              _buildStatItem('1.0K', 'Fans'),
              _buildStatItem('25.5K', 'Visitors'),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildActionIcon(Icons.storefront, Colors.orange, 'Store'),
        _buildActionIcon(Icons.shield_moon, Colors.lightBlue, 'Honor Wall'),
        _buildActionIcon(Icons.workspace_premium, Colors.purpleAccent, 'VIP'),
        _buildActionIcon(Icons.card_giftcard, Colors.green, 'Gifts'),
      ],
    );
  }

  Widget _buildWalletSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.account_balance_wallet, color: Colors.amber),
              const SizedBox(width: 8),
              const Text('Wallet', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const Spacer(),
              Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey[400]),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFF4A2C00), Color(0xFF2A1500)]),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.amber.withOpacity(0.5)),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('SVIP', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
                      SizedBox(height: 4),
                      Text('Check now >', style: TextStyle(color: Colors.black87, fontSize: 12)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFF0F3D1A), Color(0xFF051F0B)]),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.green.withOpacity(0.5)),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Aristocracy', style: TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold)),
                      SizedBox(height: 4),
                      Text('Join now >', style: TextStyle(color: Colors.black87, fontSize: 12)),
                    ],
                  ),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildStatItem(String count, String label) {
    return Column(
      children: [
        Text(count, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
      ],
    );
  }

  Widget _buildBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(10)),
      child: Text(text, style: const TextStyle(color: Colors.black87, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildActionIcon(IconData icon, Color color, String label) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: color.withOpacity(0.2), shape: BoxShape.circle),
          child: Icon(icon, color: color, size: 28),
        ),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.black87)),
      ],
    );
  }

  Widget _buildListItem({required IconData icon, required Color iconColor, required String title, Widget? trailing, VoidCallback? onTap}) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: iconColor),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      trailing: trailing ?? Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey[400]),
    );
  }

  Widget _buildDivider() {
    return const Divider(height: 1, indent: 50, endIndent: 20, color: Color(0xFFEEEEEE));
  }
}
