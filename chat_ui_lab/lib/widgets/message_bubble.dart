import 'package:flutter/material.dart';
import '../models/chat_message.dart';

// UI COMPONENT: This widget renders a single message bubble in the chat list.
class MessageBubble extends StatelessWidget {
  final ChatMessage message; // The data model for the message being displayed.
  final Color? personaColor; // The theme color of the AI persona for styling.

  const MessageBubble({
    Key? key,
    required this.message,
    this.personaColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final bool isUser = message.isUserMessage;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 12.0),
        padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.85,
        ),
        decoration: BoxDecoration(
          color: isUser
              ? const Color(0xFF007AFF)
              : (personaColor ?? Colors.grey[800])!.withOpacity(0.8),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomLeft: Radius.circular(isUser ? 20 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 20),
          ),
          border: Border.all(
            color: isUser
              ? Colors.white.withOpacity(0.1)
              : (personaColor?.withOpacity(0.3) ?? Colors.white10),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          message.text,
          style: const TextStyle(
            fontSize: 15,
            color: Colors.white,
            height: 1.4,
            fontWeight: FontWeight.w400,
          ),
        ),
      ),
    );
  }
}
