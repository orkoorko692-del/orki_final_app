import 'package:flutter/material.dart';

class RoomDetailsPopup extends StatelessWidget {
  final String role;
  const RoomDetailsPopup({Key? key, this.role = 'member'}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.zero,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xFF2A2A2A).withOpacity(0.95), // ডার্ক ব্যাকগ্রাউন্ড
          borderRadius: BorderRadius.zero,
          border: Border.all(color: Colors.white12, width: 1),
        ),
        child: Column(
          children: [
            // === টপ সেকশন (প্রোফাইল ও আইডি) ===
            Padding(
              padding: const EdgeInsets.all(15.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CircleAvatar(
                    radius: 30,
                    backgroundImage: AssetImage('assets/icon_fruity.png'), // আপনার ছবি
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('~ZODIAC~', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 5),
                        Row(
                          children: const [
                            Text('Member: 2421', style: TextStyle(color: Colors.grey, fontSize: 12)),
                            SizedBox(width: 15),
                            Text('Follower: 494', style: TextStyle(color: Colors.grey, fontSize: 12)),
                          ],
                        ),
                        const SizedBox(height: 5),
                        const Text('ID: 56005600', style: TextStyle(color: Colors.grey, fontSize: 12)),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(icon: const Icon(Icons.refresh, color: Colors.white, size: 20), onPressed: () {}),
                      IconButton(icon: const Icon(Icons.more_horiz, color: Colors.white, size: 20), onPressed: () {}),
                    ],
                  )
                ],
              ),
            ),

            // === ট্যাব সেকশন ===
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15.0),
              child: Row(
                children: const [
                  Text('Profile', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  SizedBox(width: 20),
                  Text('Member', style: TextStyle(color: Colors.grey, fontSize: 16)),
                  SizedBox(width: 20),
                  Text('Activity', style: TextStyle(color: Colors.grey, fontSize: 16)),
                ],
              ),
            ),
            const SizedBox(height: 15),

            // === মেইন কন্টেন্ট (স্ক্রলেবল) ===
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle('Announcement'),
                    const Padding(
                      padding: EdgeInsets.only(left: 10, bottom: 15),
                      child: Text('Welcome', style: TextStyle(color: Colors.white70)),
                    ),
                    
                    _buildSectionTitle('Country'),
                    const Padding(
                      padding: EdgeInsets.only(left: 10, bottom: 15),
                      child: Text('Bangladesh', style: TextStyle(color: Colors.white70)),
                    ),
                    
                    _buildSectionTitle('Level'),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: const [
                        Padding(
                          padding: EdgeInsets.only(left: 10),
                          child: Text('LV 24', style: TextStyle(color: Colors.greenAccent, fontSize: 16, fontWeight: FontWeight.bold)),
                        ),
                        Text('Rules >', style: TextStyle(color: Colors.white70, fontSize: 14)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // প্রোগ্রেস বার
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: 0.6, // ডেমো ভ্যালু
                        backgroundColor: Colors.white12,
                        valueColor: const AlwaysStoppedAnimation<Color>(Colors.greenAccent),
                        minHeight: 8,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Padding(
                      padding: EdgeInsets.only(left: 10),
                      child: Text('To upgrade : 36945672/320000000', style: TextStyle(color: Colors.grey, fontSize: 12)),
                    ),
                    const SizedBox(height: 20),

                    _buildSectionTitle('Room Medal'),
                    const SizedBox(height: 10),
                    
                    // মেডেল গ্রিড
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        childAspectRatio: 0.8,
                      ),
                      itemCount: 12,
                      itemBuilder: (context, index) {
                        return _buildMedalPlaceholder((index + 1) * 30);
                      },
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),

            // === নিচের বাটন ===
            Padding(
              padding: const EdgeInsets.all(15.0),
              child: Row(
                children: [
                  Expanded(
                    child: (role == 'owner' || role == 'manager')
                        ? ElevatedButton.icon(
                            onPressed: () {},
                            icon: const Icon(Icons.settings, color: Colors.white),
                            label: const Text('Setting', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blueAccent.withOpacity(0.8),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          )
                        : ElevatedButton.icon(
                            onPressed: () {},
                            icon: const Icon(Icons.person_off, color: Colors.white),
                            label: const Text('Quit my role', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.greenAccent.withOpacity(0.8),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          ),
                  ),
                    ),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Container(width: 4, height: 16, color: Colors.greenAccent, margin: const EdgeInsets.only(right: 8)),
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  // ডেমো মেডেল (পরে আপনি এখানে ছবি বসাতে পারবেন)
  Widget _buildMedalPlaceholder(int million) {
    return Column(
      children: [
        Container(
          width: 50, height: 50,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.amber.withOpacity(0.2),
            border: Border.all(color: Colors.amber, width: 2),
            boxShadow: [BoxShadow(color: Colors.amber.withOpacity(0.3), blurRadius: 5)],
          ),
          child: const Icon(Icons.military_tech, color: Colors.amber, size: 30),
        ),
        const SizedBox(height: 4),
        Text('${million}M', style: const TextStyle(color: Colors.white70, fontSize: 10, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
