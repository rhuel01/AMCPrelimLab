import 'dart:convert'; 
import 'package:http/http.dart' as http; 
import '../models/chat_message.dart'; 
 

class GeminiService {
  static const String apiKey = '';
  static const String apiUrl = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash-lite:generateContent';

   static List<Map<String, dynamic>> _formatMessages(List<ChatMessage> messages) {
    return messages.map((msg) {
      return {
        'role': msg.role,
        'parts': [{'text': msg.text}],
      };
    }).toList();
  }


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
          'temperature': 0.7,
          'maxOutputTokens': 100,
        },
      };

      if (systemInstruction != null && systemInstruction.isNotEmpty) {
        requestBody['systemInstruction'] = {
          'parts': [{'text': systemInstruction}]
        };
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
