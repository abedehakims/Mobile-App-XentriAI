import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'chat_page.dart';

class HelpModal {
  /// Tampilkan modal bantuan sebagai bottom sheet
  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => const _HelpSheet(),
    );
  }
}

class _HelpSheet extends StatelessWidget {
  const _HelpSheet();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF162270),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ============================ Header ================================
          Row(
            children: [
              const Icon(
                Icons.help_outline_rounded,
                color: XColors.cyan,
                size: 20,
              ),
              const SizedBox(width: 8),
              const Text(
                'Pusat Bantuan',
                style: TextStyle(
                  color: XColors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: XColors.bgInput,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.close_rounded,
                    color: XColors.whiteMuted,
                    size: 14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // ============================ Cara Penggunaan ================================
          _SectionTitle(
            icon: Icons.smartphone_outlined,
            label: 'Cara Penggunaan',
          ),
          const SizedBox(height: 10),
          const _HelpItem(
            number: '1',
            title: 'Chat dengan XentriAI',
            body:
                'Ketik pertanyaan Anda di kotak pesan bawah, lalu tekan enter atau tombol kirim. Anda juga dapat mengunggah gambar untuk dianalisis.',
          ),
          const SizedBox(height: 10),
          const _HelpItem(
            number: '2',
            title: 'Mengganti Tema & Bahasa',
            body:
                'Buka menu Pengaturan di sidebar untuk mengubah tema (terang/gelap) dan bahasa antarmuka.',
          ),
          const SizedBox(height: 10),
          const _HelpItem(
            number: '3',
            title: 'Riwayat Chat',
            body:
                'Akses percakapan Anda sebelumnya melalui menu Riwayat di sidebar.',
          ),

          // ============================ Divider ================================
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Divider(color: Color(0x14FFFFFF), height: 1),
          ),

          // ============================ Kontak & Bantuan Layanan ================================
          _SectionTitle(
            icon: Icons.headset_mic_outlined,
            label: 'Kontak & Bantuan Layanan',
          ),
          const SizedBox(height: 10),
          _ContactCard(
            icon: Icons.phone_outlined,
            label: 'Call Center IT',
            value: '0812-5250-1921',
            onTap: () async {
              final uri = Uri.parse('tel:081252501921');
              if (await canLaunchUrl(uri)) launchUrl(uri);
            },
          ),

          // ============================ Tutup button ================================
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: XColors.cyan,
                foregroundColor: XColors.bgPrimary,
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: const Text(
                'Tutup',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================ Section Title ===========================
class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String label;

  const _SectionTitle({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: XColors.cyan, size: 15),
        const SizedBox(width: 6),
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            color: XColors.cyan,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.6,
          ),
        ),
      ],
    );
  }
}

// ============================ Help Item (nomor + teks) ============================
class _HelpItem extends StatelessWidget {
  final String number;
  final String title;
  final String body;

  const _HelpItem({
    required this.number,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Nomor bulat
        Container(
          width: 20,
          height: 20,
          margin: const EdgeInsets.only(top: 1),
          decoration: const BoxDecoration(
            color: XColors.cyanSoft,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              number,
              style: const TextStyle(
                color: XColors.cyan,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        // Teks
        Expanded(
          child: RichText(
            text: TextSpan(
              style: const TextStyle(
                color: XColors.whiteMuted,
                fontSize: 12,
                height: 1.55,
              ),
              children: [
                TextSpan(
                  text: '$title: ',
                  style: const TextStyle(
                    color: XColors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                TextSpan(text: body),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ============================ Contact Card ============================
class _ContactCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  const _ContactCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: XColors.bgInput,
          border: Border.all(color: XColors.borderSoft),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: XColors.cyan, size: 20),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: XColors.whiteFaint,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    color: XColors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const Spacer(),
            const Icon(
              Icons.chevron_right_rounded,
              color: XColors.whiteFaint,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}
