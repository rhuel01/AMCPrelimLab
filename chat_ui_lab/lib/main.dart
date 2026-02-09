import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/splash_screen.dart';

void main() {
  runApp(const ChatApp());
}

class _ChatAppProvider extends InheritedWidget {
  final _ChatAppState state;
  final String language;
  final ThemeMode themeMode;

  const _ChatAppProvider({
    required this.state,
    required this.language,
    required this.themeMode,
    required super.child,
  });

  @override
  bool updateShouldNotify(_ChatAppProvider oldWidget) {
    return oldWidget.language != language || oldWidget.themeMode != themeMode;
  }
}

class ChatApp extends StatefulWidget {
  const ChatApp({super.key});

  @override
  State<ChatApp> createState() => _ChatAppState();

  static _ChatAppState of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_ChatAppProvider>()!.state;
  }
}

class _ChatAppState extends State<ChatApp> {
  ThemeMode _themeMode = ThemeMode.dark;
  String _language = 'English';

  void toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  void setLanguage(String lang) {
    setState(() {
      _language = lang;
    });
  }

  ThemeMode get themeMode => _themeMode;
  String get language => _language;

  @override
  Widget build(BuildContext context) {
    return _ChatAppProvider(
      state: this,
      language: _language,
      themeMode: _themeMode,
      child: MaterialApp(
        title: 'AI Personas Chat',
        theme: ThemeData(
          brightness: Brightness.light,
          primarySwatch: Colors.teal,
          useMaterial3: true,
          scaffoldBackgroundColor: const Color(0xFFF4F4F4),
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.teal,
            brightness: Brightness.light,
            surface: Colors.white,
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.transparent,
            elevation: 0,
            iconTheme: IconThemeData(color: Colors.black87),
            titleTextStyle: TextStyle(color: Colors.black87, fontSize: 20, fontWeight: FontWeight.bold),
          ),
          cardTheme: CardThemeData(
            color: Colors.white,
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          ),
        ),
        darkTheme: ThemeData(
          brightness: Brightness.dark,
          primarySwatch: Colors.teal,
          useMaterial3: true,
          scaffoldBackgroundColor: const Color(0xFF090C10),
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.teal,
            brightness: Brightness.dark,
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.transparent,
            elevation: 0,
            iconTheme: IconThemeData(color: Colors.white),
            titleTextStyle: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ),
        themeMode: _themeMode,
        home: const SplashScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
