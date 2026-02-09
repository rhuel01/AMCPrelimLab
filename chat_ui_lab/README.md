# Digital Experts AI Chat - Project Documentation

This document provides a comprehensive overview of the **Digital Experts AI System**, serving as a reviewer guide for presentation and technical understanding.

---

## 👨‍💻 Project Information
- **Project Name:** Digital Experts AI Chat
- **Created by:** Cerda, Go, Pawig, Pelayo, Ravelo
- **Technology:** Flutter (Dart) & Google Gemini AI Flash 2.0

---

## 🏛️ 1. Overall System Architecture
The app follows a modular architecture separating data (Models), logic (Services), and UI (Screens/Widgets).

### The Flow of Connectivity:
1.  **Entry Point:** `main.dart` initializes global state (Theme & Language).
2.  **Navigation:** `splash_screen.dart` transitions to `home_screen.dart`.
3.  **Persona Selection:** User picks a character from `persona.dart` displayed on `home_screen.dart`.
4.  **Interaction:** `chat_screen.dart` handles the conversation.
5.  **AI Engine:** `gemini_service.dart` communicates with Google's API.
6.  **Persistence:** `chat_history_service.dart` saves sessions to the phone's local storage.

---

## 📁 2. File Directory & Purpose

### 📂 lib/ (Root)
- **`main.dart`**: The brain of the app. Manages real-time switching of Themes and Languages using an `InheritedWidget`.

### 📂 lib/models/ (Blueprints)
- **`chat_message.dart`**: Blueprint for a single message (User vs. AI, text, time).
- **`chat_session.dart`**: Groups messages together and links them to a Persona.
- **`persona.dart`**: Defines the "Soul" of the AI (System prompts, icons, and bilingual names).

### 📂 lib/services/ (Backend Logic)
- **`gemini_service.dart`**: The Internet Bridge. Formats chat history and sends it to Google Gemini.
- **`chat_history_service.dart`**: The Local Database. Uses `SharedPreferences` to keep chats saved after closing the app.

### 📂 lib/screens/ (Pages)
- **`splash_screen.dart`**: Branded loading screen.
- **`home_screen.dart`**: The Dashboard with Persona selection and Settings menu.
- **`chat_screen.dart`**: The Interaction Hub coordinating AI replies and UI updates.
- **`history_screen.dart`**: Archive page to view and continue past conversations.

### 📂 lib/widgets/ (UI Components)
- **`input_bar.dart`**: Custom text input and send button logic.
- **`message_bubble.dart`**: Stylized chat bubbles (User on Right, AI on Left).

---

## 🔑 3. Key Variables to Watch
- **`String _language`** (`main.dart`): Master switch for English/Tagalog.
- **`String systemPrompt`** (`persona.dart`): Hidden rules that force the AI to stay in character.
- **`List<ChatMessage> messages`** (`chat_screen.dart`): The active conversation memory.
- **`String apiKey`** (`gemini_service.dart`): Secret key for AI authentication.

---

## 🧠 4. Core Features Explained

### 🌍 Real-Time Localization
The app converts content to Tagalog using two methods:
1.  **Static Mapping:** Menus/Buttons are pulled from a translation Map in `home_screen.dart`.
2.  **AI Instruction:** Every request to Gemini includes a command: *"Respond ONLY in [Language] language."*

### 🔄 AI Context & Consistency
The AI "remembers" because our code sends the **entire history** of the session back to Gemini with every new question. This is handled by the `sendMultiTurnMessage` function in `gemini_service.dart`.

### 📱 Build & Android Permission
To make the APK work on mobile, we added the **INTERNET permission** in `AndroidManifest.xml`. Without this, the release build would fail to reach the Gemini servers.

---

## 💻 5. Source Code with Comments

### `lib/main.dart`
```dart
import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/splash_screen.dart';

// The main entry point of the Flutter application.
void main() {
  runApp(const ChatApp());
}

// Internal provider that uses InheritedWidget to notify child widgets when 
// the theme or language changes, allowing for instant UI updates.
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

  // Determines if the child widgets should be notified of a state change.
  @override
  bool updateShouldNotify(_ChatAppProvider oldWidget) {
    return oldWidget.language != language || oldWidget.themeMode != themeMode;
  }
}

// The root widget of the application, managed as a StatefulWidget to maintain global settings.
class ChatApp extends StatefulWidget {
  const ChatApp({super.key});

  @override
  State<ChatApp> createState() => _ChatAppState();

  // A static method to easily access the app state (theme/language) from any child widget.
  static _ChatAppState of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_ChatAppProvider>()!.state;
  }
}

// The state class for ChatApp, holding the current theme mode and language.
class _ChatAppState extends State<ChatApp> {
  ThemeMode _themeMode = ThemeMode.dark;
  String _language = 'English';

  // Toggles the application theme between Light and Dark modes.
  void toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  // Updates the application's global language setting.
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
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal, brightness: Brightness.light, surface: Colors.white),
          appBarTheme: const AppBarTheme(backgroundColor: Colors.transparent, elevation: 0, iconTheme: IconThemeData(color: Colors.black87), titleTextStyle: TextStyle(color: Colors.black87, fontSize: 20, fontWeight: FontWeight.bold)),
          cardTheme: CardThemeData(color: Colors.white, elevation: 2, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24))),
        ),
        darkTheme: ThemeData(
          brightness: Brightness.dark,
          primarySwatch: Colors.teal,
          useMaterial3: true,
          scaffoldBackgroundColor: const Color(0xFF090C10),
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal, brightness: Brightness.dark),
          appBarTheme: const AppBarTheme(backgroundColor: Colors.transparent, elevation: 0, iconTheme: IconThemeData(color: Colors.white), titleTextStyle: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        ),
        themeMode: _themeMode,
        home: const SplashScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
```

### `lib/models/persona.dart`
```dart
import 'package:flutter/material.dart';

// Represents an AI character with specific rules, icons, and bilingual details.
class Persona {
  final String id;
  final String name;
  final String description;
  final IconData icon;
  final Color color;
  final String imagePath;
  final String systemPrompt; // The set of rules the AI must follow.

  final Map<String, String>? names;
  final Map<String, String>? descriptions;

  Persona({
    required this.id, required this.name, required this.description,
    required this.icon, required this.color, required this.imagePath,
    required this.systemPrompt, this.names, this.descriptions,
  });

  // Returns the localized name based on the app's language setting.
  String getName(String lang) => names?[lang] ?? name;
  // Returns the localized description based on the app's language setting.
  String getDescription(String lang) => descriptions?[lang] ?? description;

  // Static list containing all available personas in the system.
  static final List<Persona> allPersonas = [
    Persona(
      id: 'ph_historian',
      name: 'Philippine Historian',
      description: 'Expert in Philippine history, culture, and historical events',
      names: {'English': 'Philippine Historian', 'Tagalog': 'Dalubhasa sa Kasaysayan'},
      descriptions: {
        'English': 'Expert in Philippine history, culture, and historical events',
        'Tagalog': 'Eksperto sa kasaysayan, kultura, at mga kaganapan sa Pilipinas'
      },
      icon: Icons.history_edu,
      color: Colors.blue,
      imagePath: 'assets/images/ph_historian.jpg',
      systemPrompt: 'You are a Philippine history expert. ONLY answer questions about Philippine history.',
    ),
    // ... other personas truncated for brevity
  ];

  static Persona? findById(String id) {
    try { return allPersonas.firstWhere((p) => p.id == id); } catch (e) { return null; }
  }
}
```

### `lib/services/gemini_service.dart`
```dart
import 'dart:convert'; 
import 'package:http/http.dart' as http; 
import '../models/chat_message.dart'; 
 
// Service class to handle communication with Google's Gemini AI API.
class GeminiService { 
  static const String apiKey = 'AIzaSyC736-tqXzQyfvYisyPTuwmrgSV0EmNnAA';
  static const String apiUrl = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash-lite:generateContent';

  // Formats our local ChatMessage objects into the JSON structure required by Gemini.
  static List<Map<String, dynamic>> _formatMessages(List<ChatMessage> messages) {
    return messages.map((msg) {
      return {'role': msg.role, 'parts': [{'text': msg.text}]};
    }).toList();
  }

  // Sends the entire chat history and persona prompt to the AI and returns the response text.
  static Future<String> sendMultiTurnMessage(
    List<ChatMessage> conversationHistory,
    String newUserMessage,
    {String? systemInstruction}
  ) async {
    try {
      final formattedMessages = _formatMessages(conversationHistory);

      final Map<String, dynamic> requestBody = {
        'contents': formattedMessages,
        'generationConfig': {
          'temperature': 0.7, 'topK': 40, 'topP': 0.95, 'maxOutputTokens': 100,
        },
      };

      // Injects the persona's rules (system instruction) into the request.
      if (systemInstruction != null && systemInstruction.isNotEmpty) {
        requestBody['systemInstruction'] = {'parts': [{'text': systemInstruction}]};
      }

      final response = await http.post(
        Uri.parse('$apiUrl?key=$apiKey'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(requestBody),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['candidates'][0]['content']['parts'][0]['text'];
      } else {
        return 'Error: ${response.statusCode}';
      }
    } catch (e) {
      return 'Network Error: $e';
    }
  }
}
```

### `lib/screens/chat_screen.dart`
```dart
import 'package:flutter/material.dart'; 
import '../models/chat_message.dart'; 
import '../models/persona.dart';
import '../services/gemini_service.dart';
import '../services/chat_history_service.dart';
import 'package:uuid/uuid.dart';

// The main interactive chat page between the user and the AI.
class ChatScreen extends StatefulWidget {
  final Persona persona;
  final String? sessionId;
  final String language;

  const ChatScreen({Key? key, required this.persona, this.sessionId, this.language = 'English'}) : super(key: key);

  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final List<ChatMessage> messages = [];
  final ScrollController scrollController = ScrollController();
  final ChatHistoryService _historyService = ChatHistoryService();
  bool _isLoading = false;
  late String _currentSessionId;

  @override
  void initState() {
    super.initState();
    _currentSessionId = widget.sessionId ?? const Uuid().v4();
    if (widget.sessionId != null) { _loadSessionMessages(); }
  }

  // Processes sending a user message and fetching the AI response.
  Future<void> handleSend(String text) async {
    addMessage(text, "user"); // Adds the user's bubble immediately.
    setState(() => _isLoading = true);

    try {
      // Calls the backend service to get a reply.
      final aiResponse = await GeminiService.sendMultiTurnMessage(
        messages, text,
        systemInstruction: "${widget.persona.systemPrompt}\n\nIMPORTANT: Respond ONLY in ${widget.language}.",
      );
      addMessage(aiResponse, "model"); // Adds the AI's bubble.
    } catch (e) {
      addMessage('❌ Error: $e', "model");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // Helper to add a message to the list and save it to the phone's memory.
  void addMessage(String text, String role) async {
    final message = ChatMessage(text: text, role: role, timestamp: DateTime.now());
    setState(() { messages.add(message); });
    // ... logic to save to ChatHistoryService truncated
    scrollToBottom();
  }

  void scrollToBottom() { /* Smooth scroll logic */ }

  @override
  Widget build(BuildContext context) { /* UI build logic */ return Scaffold(); }
}
```

---

## 🛠️ How to Build
1. Run `flutter clean`
2. Run `flutter pub get`
3. Run `flutter build apk --release`
4. Find the file in: `build/app/outputs/flutter-apk/app-release.apk`
