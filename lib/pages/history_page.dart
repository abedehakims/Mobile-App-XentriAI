import 'package:flutter/material.dart';
import 'chat_page.dart';

// History Page Model
class ChatHistory {
  final String id;
  final String title;
  final String preview;
  final DateTime dateTime;

  const ChatHistory({
    required this.id,
    required this.title,
    required this.preview,
    required this.dateTime,
  });
}

// ==================== History Page ====================
class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final TextEditingController _searchController = TextEditingController();
  DateTime? _selectedDate;
  String _searchQuery = "";
  // =========================== DUMMY DATA =======================
  final List<ChatHistory> _allHistory = [
    ChatHistory(
      id: '1',
      title: 'JadwalKuliah',
      preview: 'Jadwal kuliah hari ini',
      dateTime: DateTime.now().subtract(const Duration(days: 1)),
    ),
    ChatHistory(
      id: '2',
      title: 'Info Jurusan',
      preview: 'Info jurusan',
      dateTime: DateTime.now().subtract(const Duration(days: 2)),
    ),
    ChatHistory(
      id: '3',
      title: 'Info Beasiswa',
      preview: 'Info Beasiswa',
      dateTime: DateTime.now().subtract(const Duration(days: 3)),
    ),
  ];
  // =========================== DUMMY DATA ===========================

  // =========================== FILTER & GROUP ========================
  List<ChatHistory> get _filtered {
    return _allHistory.where((h) {
      final matchQuery =
          _searchQuery.isEmpty ||
          h.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          h.preview.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchDate =
          _selectedDate == null ||
          (h.dateTime.year == _selectedDate!.year &&
              h.dateTime.month == _selectedDate!.month &&
              h.dateTime.day == _selectedDate!.day);
      return matchQuery && matchDate;
    }).toList();
  }

  Map<String, List<ChatHistory>> get _grouped {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    final Map<String, List<ChatHistory>> groups = {
      'Hari Ini': [],
      'Kemarin': [],
      'Seminggu terakhir': [],
    };

    for (final h in _filtered) {
      final d = DateTime(h.dateTime.year, h.dateTime.month, h.dateTime.day);
      if (d == today) {
        groups['Hari Ini']!.add(h);
      } else if (d == yesterday) {
        groups['Kemarin']!.add(h);
      } else {
        groups['Seminggu terakhir']!.add(h);
      }
    }

    // Hapus section yang kosong
    groups.removeWhere((key, value) => value.isEmpty);
    return groups;
  }

  // ============================ Date Picker =============================
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: XColors.cyan,
              surface: Color(0xFF162270),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  void _clearDate() => setState(() => _selectedDate = null);

  // ============================ Format helpers =========================
  String _formatTime(DateTime dt) {
    return '${dt.hour.toString().padLeft(2, '0')}.${dt.minute.toString().padLeft(2, '0')}';
  }

  String _formatDateLabel(DateTime dt) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return '${dt.day} ${months[dt.month - 1]}';
  }

  String _formatSelectedDate(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final grouped = _grouped;
    final hasResults = grouped.isNotEmpty;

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
                    // Heading
                    const Text(
                      'Riwayat Percakapan',
                      style: TextStyle(
                        color: XColors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Lanjutkan percakapan sebelumnya atau ulas kembali informasi yang telah Anda dapatkan.',
                      style: TextStyle(
                        color: XColors.whiteMuted,
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Search bar
                    _buildSearchBar(),
                    const SizedBox(height: 10),

                    // Date filter
                    _buildDateFilter(),
                    const SizedBox(height: 18),

                    // Konten
                    if (!hasResults)
                      _buildEmptyState()
                    else
                      ...grouped.entries.map(
                        (entry) => Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _SectionLabel(label: entry.key),
                            const SizedBox(height: 8),
                            ...entry.value.map(
                              (h) => _ChatCard(
                                history: h,
                                timeLabel: entry.key == '7 Hari Lalu'
                                    ? _formatDateLabel(h.dateTime)
                                    : _formatTime(h.dateTime),
                                onTap: () {
                                  // TODO: CHATPAGE NAVIGATION
                                  //
                                  //
                                  //
                                },
                              ),
                            ),
                            const SizedBox(height: 14),
                          ],
                        ),
                      ),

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

  // ============================ Top Bar =================================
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
            'Riwayat',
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

  // =========================== Search Bar ======================
  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: XColors.bgInput,
        border: Border.all(color: XColors.borderSoft, width: 1.5),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Icon(Icons.search_rounded, color: XColors.whiteFaint, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _searchController,
              style: const TextStyle(color: XColors.white, fontSize: 13),
              decoration: const InputDecoration.collapsed(
                hintText: 'Cari riwayat (kata kunci)...',
                hintStyle: TextStyle(color: XColors.whiteFaint, fontSize: 13),
              ),
              onChanged: (v) => setState(() => _searchQuery = v),
            ),
          ),
          if (_searchQuery.isNotEmpty)
            GestureDetector(
              onTap: () {
                _searchController.clear();
                setState(() => _searchQuery = '');
              },
              child: const Icon(
                Icons.close_rounded,
                color: XColors.whiteFaint,
                size: 16,
              ),
            ),
        ],
      ),
    );
  }

  // =============================== Date Filter =================================
  Widget _buildDateFilter() {
    return GestureDetector(
      onTap: _pickDate,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: XColors.bgInput,
          border: Border.all(
            color: _selectedDate != null
                ? XColors.borderCyan
                : XColors.borderSoft,
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(
              Icons.calendar_today_outlined,
              color: _selectedDate != null ? XColors.cyan : XColors.whiteFaint,
              size: 17,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                _selectedDate != null
                    ? _formatSelectedDate(_selectedDate!)
                    : 'dd/mm/yyyy',
                style: TextStyle(
                  color: _selectedDate != null
                      ? XColors.white
                      : XColors.whiteFaint,
                  fontSize: 13,
                ),
              ),
            ),
            if (_selectedDate != null)
              GestureDetector(
                onTap: _clearDate,
                child: const Icon(
                  Icons.close_rounded,
                  color: XColors.whiteFaint,
                  size: 16,
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ================================ Empty State ============================
  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
      decoration: BoxDecoration(
        color: XColors.bgInput,
        border: Border.all(
          color: XColors.borderSoft,
          style: BorderStyle.solid,
          width: 1.5,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.chat_bubble_outline_rounded,
            color: XColors.whiteFaint,
            size: 36,
          ),
          SizedBox(height: 12),
          Text(
            'Belum ada riwayat percakapan',
            style: TextStyle(
              color: XColors.whiteMuted,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Coba sesuaikan kata kunci atau filter tanggal Anda, atau mulai chat baru.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: XColors.whiteFaint,
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

// =========================== Section Label ============================
class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      style: const TextStyle(
        color: XColors.whiteFaint,
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.8,
      ),
    );
  }
}

// =================== Chat History Card =========================
class _ChatCard extends StatelessWidget {
  final ChatHistory history;
  final String timeLabel;
  final VoidCallback onTap;

  const _ChatCard({
    required this.history,
    required this.timeLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: XColors.bgInput,
          border: Border.all(color: XColors.borderSoft),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    history.title,
                    style: const TextStyle(
                      color: XColors.white,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  timeLabel,
                  style: const TextStyle(
                    color: XColors.whiteFaint,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              history.preview,
              style: const TextStyle(color: XColors.whiteMuted, fontSize: 12),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
