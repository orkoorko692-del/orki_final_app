file_path = 'lib/me_screen.dart'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

# 1. Replace icons with premium rounded set (no container)
replacements = {
    "Icons.account_balance_wallet_outlined": "Icons.account_balance_wallet_rounded",
    "Icons.workspace_premium_rounded": "Icons.workspace_premium_rounded",
    "Icons.bookmark_border": "Icons.workspace_premium_rounded",
    "Icons.diamond_outlined": "Icons.verified_rounded",
    "Icons.favorite_border": "Icons.favorite_rounded",
    "Icons.open_in_new": "Icons.card_giftcard_rounded",
    "Icons.military_tech_outlined": "Icons.emoji_events_rounded",
    "Icons.shopping_bag_outlined": "Icons.backpack_rounded",
    "Icons.settings_outlined": "Icons.settings_rounded",
}
for old, new in replacements.items():
    content = content.replace(old, new)

# 2. Revert the circular badge if it was added previously (back to plain Icon)
old_badge = """            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFF2F2F5),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(icon, color: Colors.black87, size: 22),
            ),"""
new_plain = """            Icon(icon, color: Colors.black87, size: 24),"""
content = content.replace(old_badge, new_plain)

with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print("✅ Me icons upgraded (no circle, plain premium icons)!")
