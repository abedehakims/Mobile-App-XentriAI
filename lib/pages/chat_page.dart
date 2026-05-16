import 'package:flutter/material.dart';
import 'package:xentriai_mobile/API/api_service.dart';
import 'package:xentriai_mobile/pages/app_drawer.dart';

void main() {
  runApp(const XentriAIApp());
}

class XentriAIApp extends StatelessWidget {
  const XentriAIApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'XentriAI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: XColors.bgPrimary,
        fontFamily: 'Inter', // TODO : GANTI FONT NYA
      ),
      home: const ChatPage(),
    );
  }
}

class XColors {
  static const Color bgPrimary = Color(0xFF0F1B5C);
  static const Color bgCard = Color(0xFF162270);
  static const Color bgInput = Color(0x11FFFFFF);
  static const Color cyan = Color(0xFF00E5FF);
  static const Color cyanSoft = Color(0x1A00E5FF);
  static const Color white = Color(0xFFFFFFFF);
  static const Color whiteMuted = Color(0x99FFFFFF);
  static const Color whiteFaint = Color(0x4DFFFFFF);
  static const Color borderSoft = Color(0x1FFFFFFF);
  static const Color borderCyan = Color(0x4000E5FF);
}

// ============== Message Model ==============
class ChatMessage {
  final String role;
  String text;
  final DateTime time;

  ChatMessage({required this.role, required this.text, DateTime? time})
    : time = time ?? DateTime.now();
}

// ================= CHAT PAGE ==================
class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _controller = TextEditingController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final ScrollController _scrollController = ScrollController();
  final ApiService _api = ApiService();

  final List<ChatMessage> _messages = [];
  bool _isLoading = false;
  String? _errorMessage;

  // ============ SEND MESSAGE =========
  void _sendMessage(String text) {
    if (text.trim().isEmpty) return;

    final userMsg = ChatMessage(role: 'user', text: text.trim());
    final botMsg = ChatMessage(role: 'bot', text: '');

    setState(() {
      _messages.add(userMsg);
      _messages.add(botMsg);
      _isLoading = true;
      _errorMessage = null;
    });

    _controller.clear();
    _scrollToBottom();

    _api.sendMessage(
      query: text.trim(),
      model: ChatModel.model2,

      // Setiap ada text baru => append ke bubble chat botnya
      onChunk: (chunk) {
        if (!mounted) return;
        setState(() => botMsg.text += chunk);
        _scrollToBottom();
      },

      // Stream selesai
      onDone: () {
        if (!mounted) return;
        setState(() => _isLoading = false);
      },

      // Jika terdapat error
      onError: (error) {
        if (!mounted) return;
        setState(() {
          _isLoading = false;
          _errorMessage = error;
          if (botMsg.text.isEmpty) _messages.remove(botMsg);
        });
      },
    );
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      drawer: const AppDrawer(),
      backgroundColor: XColors.bgPrimary,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(),
            if (_errorMessage != null) _buildErrorBanner(),
            Expanded(
              child: _messages.isEmpty ? _buildWelcomeView() : _buildChatView(),
            ),
            _buildInputArea(),
            _buildDisclaimer(),
          ],
        ),
      ),
    );
  }

  // ============== Error Banner ================
  Widget _buildErrorBanner() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0x1AFF4444),
        border: Border.all(color: const Color(0x40FF4444)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: Color(0xFFFF6B6B),
            size: 16,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _errorMessage!,
              style: const TextStyle(color: Color(0xFFFF6B6B), fontSize: 12),
            ),
          ),
          GestureDetector(
            onTap: () => setState(() => _errorMessage = null),
            child: const Icon(
              Icons.close_rounded,
              color: Color(0xFFFF6B6B),
              size: 16,
            ),
          ),
        ],
      ),
    );
  }

  // ================ TOP BAR ===============
  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      child: Row(
        children: [
          // LOGO / ICON
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF005EFF), Color(0xFF00B4D8)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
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
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const Spacer(),
          // Bell Icon
          IconButton(
            onPressed: () {
              // TODO : PAGE NOTIFICATION
            },
            icon: const Icon(
              Icons.notifications_outlined,
              color: XColors.whiteMuted,
              size: 22,
            ),
          ),
          // Hamburger / Drawer pressed
          IconButton(
            onPressed: () => _scaffoldKey.currentState?.openDrawer(),
            icon: const Icon(
              Icons.menu_rounded,
              color: XColors.whiteMuted,
              size: 22,
            ),
          ),
        ],
      ),
    );
  }

  // ============== WELCOME VIEW (BEFORE CHAT) ==============
  Widget _buildWelcomeView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          // Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: XColors.cyanSoft,
              border: Border.all(color: XColors.borderCyan),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'AI Campus Assistant',
              style: TextStyle(
                color: XColors.cyan,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Heading
          RichText(
            text: const TextSpan(
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                height: 1.25,
              ),
              children: [
                TextSpan(
                  text: 'Selamat\nDatang di',
                  style: TextStyle(color: XColors.white),
                ),
                TextSpan(
                  text: 'XentriAI',
                  style: TextStyle(color: XColors.cyan),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Saya adalah asisten virtual kampus Anda. Tanyakan jadwal, informasi akademik, atau panduan fasilitas kampus.',
            style: TextStyle(
              color: XColors.whiteMuted,
              fontSize: 13,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 28),
          // Suggestion chips
          _SuggestionChip(
            icon: Icons.calendar_today_outlined,
            text: 'Sistem penilaian IPK di Kampus Telkom University',
            onTap: () => _sendMessage(
              'Sistem penilaian IPK di Kampus Telkom University',
            ),
          ),
          const SizedBox(height: 8),
          // Suggestion chips
          _SuggestionChip(
            icon: Icons.apartment_outlined,
            text: 'Atur management waktu saya untuk perkuliahan',
            onTap: () => _sendMessage(
              'Tolong atur management waktu saya untuk perkuliahan',
            ),
          ),
          const SizedBox(height: 8),
          // Suggestion chips
          _SuggestionChip(
            icon: Icons.description_outlined,
            text: 'Berikan saya materi untuk saya belajar Matematika Diskrit',
            onTap: () => _sendMessage(
              'Berikan saya materi untuk saya belajar Matematika Diskrit',
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // ========== CHAT VIEW (WITH MESSAGES) ==============
  Widget _buildChatView() {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: _messages.length,
      itemBuilder: (context, index) {
        final msg = _messages[index];
        final isUser = msg.role == 'user';
        final isLastBot =
            !isUser && index == _messages.length - 1 && _isLoading;

        return _ChatBubble(
          text: msg.text,
          isUser: isUser,
          isStreaming: isLastBot,
        );
      },
    );
  }

  // ========== INPUT AREA ============
  Widget _buildInputArea() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: XColors.bgInput,
        border: Border.all(color: XColors.borderSoft, width: 1.5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          // Camera Icon
          GestureDetector(
            onTap: () {
              // TODO: PICTURE UPLOAD
            },
            child: const Icon(
              Icons.camera_alt_outlined,
              color: XColors.whiteFaint,
              size: 22,
            ),
          ),
          const SizedBox(width: 10),
          // Text Field
          Expanded(
            child: TextField(
              controller: _controller,
              enabled: !_isLoading,
              style: const TextStyle(color: XColors.white, fontSize: 13),
              decoration: InputDecoration.collapsed(
                hintText: _isLoading
                    ? 'XentriAI sedang mengetik...'
                    : 'Ketik pesan anda disini...',
                hintStyle: TextStyle(color: XColors.whiteFaint, fontSize: 13),
              ),
              onSubmitted: _sendMessage,
            ),
          ),
          const SizedBox(width: 10),
          // Send Button
          GestureDetector(
            onTap: _isLoading ? null : () => _sendMessage(_controller.text),
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: _isLoading ? XColors.whiteFaint : XColors.cyan,
                shape: BoxShape.circle,
              ),
              child: _isLoading
                  ? const Padding(
                      padding: EdgeInsets.all(10),
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: XColors.bgPrimary,
                      ),
                    )
                  : const Icon(
                      Icons.send_rounded,
                      color: XColors.bgPrimary,
                      size: 16,
                    ),
            ),
          ),
        ],
      ),
    );
  }

  // ============= DISCLAIMER ===========
  Widget _buildDisclaimer() {
    return const Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: Text(
        'AI can make mistakes. Consider verifying important information.',
        textAlign: TextAlign.center,
        style: TextStyle(color: XColors.whiteFaint, fontSize: 10),
      ),
    );
  }
}

// ============= SUGGESTION CHIP CLASS =============
class _SuggestionChip extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback onTap;

  const _SuggestionChip({
    required this.icon,
    required this.text,
    required this.onTap,
  });

  @override
  Widget build(BuildContext contex) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: XColors.bgInput,
          border: Border.all(color: XColors.borderSoft),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(icon, color: XColors.cyan, size: 16),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                style: const TextStyle(
                  color: XColors.whiteMuted,
                  fontSize: 12.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =============== CHAT BUBBLE WIDGET ===============
class _ChatBubble extends StatelessWidget {
  final String text;
  final bool isUser;
  final bool isStreaming;

  const _ChatBubble({
    required this.text,
    required this.isUser,
    this.isStreaming = false,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      // Mengatur posisi chat user dan chatbot
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: const BoxConstraints(maxWidth: 270),
        decoration: BoxDecoration(
          // Membedakan warna antara chat user dengan chatbot
          color: isUser ? XColors.cyan : XColors.bgCard,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isUser ? 16 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 16),
          ),
        ),

        // Tampilkan typing indicator saat streaming
        child: isStreaming && text.isEmpty
            ? const _TypingIndicator()
            : Text(
                text,
                style: TextStyle(
                  color: isUser ? XColors.bgPrimary : XColors.white,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
      ),
    );
  }
}

// ============= TYPING INDICATOR ===============
class _TypingIndicator extends StatefulWidget {
  const _TypingIndicator();

  @override
  State<_TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<_TypingIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, _) => Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(3, (i) {
          final opacity = ((_ctrl.value * 3 - i) % 1.0).clamp(0.2, 1.0);
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Opacity(
              opacity: opacity,
              child: const CircleAvatar(
                radius: 4,
                backgroundColor: XColors.whiteMuted,
              ),
            ),
          );
        }),
      ),
    );
  }
}
