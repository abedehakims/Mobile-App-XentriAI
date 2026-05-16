import 'package:flutter/material.dart';
import 'chat_page.dart';

enum SettingsTab { tampilan, privasi, bahasa }

// ======================= Define Settings Page ===============================
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  // ===================== Remembering State =======================
  SettingsTab _activeTab = SettingsTab.tampilan;

  // Tampilan
  bool _isDark = true;

  // Privasi
  bool _shareAnalytics = true;
  bool _saveHistory = true;

  // Bahasa
  String _selectedLang = 'id';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: XColors.bgPrimary,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTopBar(context),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Pengaturan',
                      style: TextStyle(
                        color: XColors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildTabList(),
                    const SizedBox(height: 20),
                    _buildActivePanel(),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================== Top Bar ==================================
  Widget _buildTopBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: XColors.whiteMuted,
              size: 20,
            ),
          ),
          const Spacer(),
          const Text(
            'Pengaturan',
            style: TextStyle(
              color: XColors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const Spacer(),
          const Icon(
            Icons.notifications_outlined,
            color: XColors.whiteMuted,
            size: 22,
          ),
        ],
      ),
    );
  }

  // ============================= Tab List ===================================
  Widget _buildTabList() {
    return Column(
      children: [
        _TabItem(
          icon: Icons.palette_outlined,
          label: 'Tampilan',
          isActive: _activeTab == SettingsTab.tampilan,
          onTap: () => setState(() => _activeTab = SettingsTab.tampilan),
        ),
        const SizedBox(height: 2),
        _TabItem(
          icon: Icons.shield_outlined,
          label: 'Privasi & Keamanan',
          isActive: _activeTab == SettingsTab.privasi,
          onTap: () => setState(() => _activeTab = SettingsTab.privasi),
        ),
        const SizedBox(height: 2),
        _TabItem(
          icon: Icons.language_outlined,
          label: 'Bahasa',
          isActive: _activeTab == SettingsTab.bahasa,
          onTap: () => setState(() => _activeTab = SettingsTab.bahasa),
        ),
      ],
    );
  }

  // ============================= Panel aktif sesuai tab =============================
  Widget _buildActivePanel() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: switch (_activeTab) {
        SettingsTab.tampilan => _buildPanelTampilan(),
        SettingsTab.privasi => _buildPanelPrivasi(),
        SettingsTab.bahasa => _buildPanelBahasa(),
      },
    );
  }

  // ============================= Panel 1: Tampilan =============================
  Widget _buildPanelTampilan() {
    return _Panel(
      key: const ValueKey('tampilan'),
      title: 'Tema Antarmuka',
      child: Row(
        children: [
          Expanded(
            child: _ThemeOption(
              icon: Icons.dark_mode_outlined,
              label: 'Gelap',
              isActive: _isDark,
              onTap: () => setState(() => _isDark = true),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _ThemeOption(
              icon: Icons.light_mode_outlined,
              label: 'Terang',
              isActive: !_isDark,
              onTap: () => setState(() => _isDark = false),
            ),
          ),
        ],
      ),
    );
  }

  // ============================= Panel 2: Privasi & Keamanan =============================
  Widget _buildPanelPrivasi() {
    return _Panel(
      key: const ValueKey('privasi'),
      title: 'Privasi & Keamanan',
      child: Column(
        children: [
          _ToggleRow(
            title: 'Berbagi Data Analitik',
            subtitle:
                'Bantu kami meningkatkan layanan dengan membagikan data error dan penggunaan secara anonim.',
            value: _shareAnalytics,
            onChanged: (v) => setState(() => _shareAnalytics = v),
          ),
          const SizedBox(height: 14),
          _ToggleRow(
            title: 'Simpan Riwayat Chat',
            subtitle: 'Simpan percakapan secara lokal di perangkat Anda.',
            value: _saveHistory,
            onChanged: (v) => setState(() => _saveHistory = v),
          ),
          const SizedBox(height: 16),
          // Tombol hapus riwayat
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: _confirmDeleteHistory,
              style: TextButton.styleFrom(
                backgroundColor: const Color(0x1AFF4444),
                foregroundColor: const Color(0xFFFF6B6B),
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: Color(0x40FF4444), width: 1.5),
                ),
              ),
              child: const Text(
                'Hapus Semua Riwayat',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================= Panel 3: Bahasa =============================
  Widget _buildPanelBahasa() {
    return _Panel(
      key: const ValueKey('bahasa'),
      title: 'Pilihan Bahasa',
      child: Row(
        children: [
          Expanded(
            child: _LangOption(
              code: 'ID',
              label: 'Bahasa Indonesia',
              isActive: _selectedLang == 'id',
              onTap: () => setState(() => _selectedLang = 'id'),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _LangOption(
              code: 'GB',
              label: 'English',
              isActive: _selectedLang == 'en',
              onTap: () => setState(() => _selectedLang = 'en'),
            ),
          ),
        ],
      ),
    );
  }

  // ============================= Konfirmasi hapus riwayat =============================
  void _confirmDeleteHistory() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF162270),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Hapus Semua Riwayat?',
          style: TextStyle(
            color: XColors.white,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: const Text(
          'Semua percakapan yang tersimpan akan dihapus secara permanen dan tidak dapat dikembalikan.',
          style: TextStyle(
            color: XColors.whiteMuted,
            fontSize: 13,
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Batal',
              style: TextStyle(color: XColors.whiteMuted),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              // TODO: Hapus riwayat dari local storage / Django API
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Semua riwayat berhasil dihapus.'),
                  backgroundColor: const Color(0xFF162270),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              );
            },
            child: const Text(
              'Hapus',
              style: TextStyle(
                color: Color(0xFFFF6B6B),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================= Tab Item =============================
class _TabItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _TabItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: isActive ? XColors.cyanSoft : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 18,
              color: isActive ? XColors.cyan : XColors.whiteMuted,
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                color: isActive ? XColors.white : XColors.whiteMuted,
                fontSize: 13.5,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================= Panel Container =============================
class _Panel extends StatelessWidget {
  final String title;
  final Widget child;

  const _Panel({super.key, required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: XColors.bgInput,
        border: Border.all(color: XColors.borderSoft),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: XColors.white,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

// ============================= Theme Option Button =============================
class _ThemeOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _ThemeOption({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: isActive ? XColors.cyanSoft : XColors.bgInput,
          border: Border.all(
            color: isActive ? XColors.borderCyan : XColors.borderSoft,
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 24,
              color: isActive ? XColors.cyan : XColors.whiteMuted,
            ),
            const SizedBox(height: 6),
            Text(
              isActive ? '$label (Aktif)' : label,
              style: TextStyle(
                color: isActive ? XColors.white : XColors.whiteMuted,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================= Toggle Row =============================
class _ToggleRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: XColors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(
                  color: XColors.whiteFaint,
                  fontSize: 11.5,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: XColors.bgPrimary,
          activeTrackColor: XColors.cyan,
          inactiveThumbColor: XColors.whiteFaint,
          inactiveTrackColor: const Color(0x22FFFFFF),
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ],
    );
  }
}

// ============================= Language Option Button =============================
class _LangOption extends StatelessWidget {
  final String code;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _LangOption({
    required this.code,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: isActive ? XColors.cyanSoft : XColors.bgInput,
          border: Border.all(
            color: isActive ? XColors.borderCyan : XColors.borderSoft,
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              code,
              style: TextStyle(
                color: isActive ? XColors.cyan : XColors.whiteMuted,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              isActive ? '$label\n(Aktif)' : label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isActive ? XColors.whiteMuted : XColors.whiteFaint,
                fontSize: 11,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
