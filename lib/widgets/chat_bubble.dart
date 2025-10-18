import 'package:flutter/material.dart';

class ChatBubble extends StatelessWidget {
  final String text;
  final bool isMe;
  final email;

  const ChatBubble({
    super.key,
    required this.text,
    required this.isMe,
    required this.email,
  });

  @override
  Widget build(BuildContext context) {
    final Alignment alignment = isMe
        ? Alignment.centerRight
        : Alignment.centerLeft;

    final bgColor = isMe ? Colors.blueAccent : Colors.black;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 3, horizontal: 5),
      child: Align(
        alignment: alignment,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              !isMe
                  ? Text(
                      email ?? '',
                      style: TextStyle(
                        color: Colors.orangeAccent,
                        fontSize: 12,
                      ),
                    )
                  : const SizedBox.shrink(),
              Text(text.trim(), style: const TextStyle(color: Colors.white)),
            ],
          ),
        ),
      ),
    );
  }
}
