import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'pages/chat_page.dart';
import 'pages/history_page.dart';
import 'pages/settings_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Force oriented portrait for responsive page
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Status bar color
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF0F1B5C),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  runApp(const XentriAIApp());
}

class XentriAIApp extends StatelessWidget {
  const XentriAIApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'XentriAI',
      debugShowCheckedModeBanner: false,

      // ============= THEME ===============
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF0F1B5C),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF00E5FF),
          surface: Color(0xFF0F1B5C),
          onPrimary: Color(0xFF0F1B5C),
          onSurface: Colors.white,
        ),
        fontFamily: 'Inter',
        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: Colors.white),
          bodySmall: TextStyle(color: Colors.white70),
        ),
        iconTheme: const IconThemeData(color: Colors.white70),
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.android: CupertinoPageTransitionsBuilder(),
            TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          },
        ),
      ),

      // ============= HALAMAN AWAL ===========
      home: const ChatPage(),
      // ============== ROUTE MAP ===============
      routes: {
        '/chat': (context) => const ChatPage(),
        '/history': (context) => const HistoryPage(),
        '/settings': (context) => const SettingsPage(),
      },
    );
  }
}
