import 'package:cloud_firestore/cloud_firestore.dart';

class ChatMessage {
  final String id;
  final String text;
  final String senderId;
  final String? senderEmail;
  final Timestamp? createdAt;

  ChatMessage({
    required this.id,
    required this.text,
    required this.senderId,
    required this.senderEmail,
    required this.createdAt,
  });

  factory ChatMessage.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return ChatMessage(
      id: doc.id,
      text: (data['text'] ?? data['message'] ?? '').toString(),
      senderId: (data['senderId'] ?? '').toString(),
      senderEmail: (data['senderEmail'] ?? data['email'])?.toString(),
      createdAt: data['createdAt'] as Timestamp?,
    );
  }

  Map<String, dynamic> toMap() => {
    'text': text,
    'senderId': senderId,
    'senderEmail': senderEmail,
    'createdAt': createdAt,
  };
}




