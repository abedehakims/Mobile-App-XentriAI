import 'package:flutter/material.dart';
import 'chat_page.dart';
import 'history_page.dart';
import 'settings_page.dart';
import 'help_modal.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    // Take active name route
    final String? currentRoute = ModalRoute.of(context)?.settings.name;

    return Drawer(
      width: 260,
      backgroundColor: const Color(0xFF0D1750),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            // -------- HEADER --------
            _DrawerHeader(onClose: () => Navigator.pop(context)),
            // -------- NAV ITEMS --------
            const SizedBox(height: 8),
            _NavItem(
              icon: Icons.chat_bubble_outline_rounded,
              // === NEW CHAT ===
              label: 'Chat Baru',
              isActive: currentRoute == '/chat' || currentRoute == null,
              onTap: () {
                Navigator.pop(context);
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ChatPage(),
                    settings: const RouteSettings(name: '/chat'),
                  ),
                  (route) => false,
                );
              },
            ),
            _NavItem(
              icon: Icons.history_rounded,
              label: 'Riwayat Chat',
              isActive: currentRoute == '/history',
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const HistoryPage(),
                    settings: const RouteSettings(name: '/history'),
                  ),
                );
              },
            ),
            _NavItem(
              icon: Icons.settings_outlined,
              label: 'Pengaturan',
              isActive: currentRoute == '/settings',
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const SettingsPage(),
                    settings: const RouteSettings(name: '/settings'),
                  ),
                );
              },
            ),
            const Spacer(),
            // --------- FOOTER ---------
            const Divider(color: Color(0x14FFFFFF), height: 1),
            const SizedBox(height: 8),
            _FooterItem(
              icon: Icons.help_outline_rounded,
              label: 'Bantuan',
              onTap: () {
                Navigator.pop(context);
                HelpModal.show(context);
              },
            ),
            _FooterItem(
              icon: Icons.feedback_outlined,
              label: 'Umpan balik',
              onTap: () {
                Navigator.pop(context);
                HelpModal.show(context);
              },
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

// ========= DRAWER HEADER
class _DrawerHeader extends StatelessWidget {
  final VoidCallback onClose;
  const _DrawerHeader({required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 12, 16),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0x14FFFFFF), width: 1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row LOGO & Close button
          Row(
            children: [
              // Logo Icon
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: XColors.cyan,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Center(
                  child: Text(
                    'X',
                    style: TextStyle(
                      color: XColors.bgPrimary,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              const Text(
                'XentriAI',
                style: TextStyle(
                  color: XColors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),

              const Spacer(),
              // Close Button
              GestureDetector(
                onTap: onClose,
                child: const Icon(
                  Icons.close_rounded,
                  color: XColors.whiteFaint,
                  size: 20,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Need help button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: XColors.cyan,
                foregroundColor: XColors.bgPrimary,
                padding: const EdgeInsets.symmetric(vertical: 11),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text(
                'Dapatkan Bantuan!',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ==================== NAV ITEM =================
class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: isActive ? XColors.cyanSoft : Colors.transparent,
          border: Border(
            right: isActive
                ? const BorderSide(color: XColors.cyan, width: 2.5)
                : BorderSide.none,
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: isActive ? XColors.cyan : XColors.whiteMuted,
            ),
            const SizedBox(width: 14),
            Text(
              label,
              style: TextStyle(
                color: isActive ? XColors.white : XColors.whiteMuted,
                fontSize: 14,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==================== FOOTER ITEM ===============
class _FooterItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _FooterItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
        child: Row(
          children: [
            Icon(icon, size: 19, color: XColors.whiteFaint),
            const SizedBox(width: 14),
            Text(
              label,
              style: const TextStyle(
                color: XColors.whiteFaint,
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
