import 'package:chat_app/services/auth_service.dart';
import 'package:chat_app/widgets/chat_bubble.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  // This works as the route name
  static String id = "chat_screen";

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final CollectionReference<Map<String, dynamic>> messageCollection =
      FirebaseFirestore.instance.collection('messages');

  final AuthService _authService = AuthService();

  String? _currentUid;
  String? _currentEmail;

  final TextEditingController _controller = TextEditingController();

  late final Stream<QuerySnapshot<Map<String, dynamic>>> _messagesStream;

  bool get _canSend => _currentUid != null;

  @override
  void initState() {
    super.initState();

    _messagesStream = messageCollection
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots();

    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = await _authService.getCurrentUser();
    if (!mounted) return;
    setState(() {
      _currentUid = user?.uid;
      _currentEmail = user?.email;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty || !_canSend) return;

    try {
      await messageCollection.add({
        'text': text,
        'senderId': _currentUid,
        'senderEmail': _currentEmail, // optional, useful to display
        'createdAt': FieldValue.serverTimestamp(),
      });
      _controller.clear();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('No se pudo enviar: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Chat"),
        centerTitle: true,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Messages list
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _messagesStream, // stable stream
              builder: (context, snapshot) {
                // Show Firestore errors (e.g., permission-denied) instead of a spinner loop
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'Firestore error: ${snapshot.error}',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                // Only show loader while the FIRST connection waits
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data?.docs ?? [];
                if (docs.isEmpty) {
                  return const Center(child: Text('No messages yet'));
                }

                return ListView.builder(
                  reverse: true,
                  padding: const EdgeInsets.all(10),
                  itemCount: docs.length,
                  itemBuilder: (context, i) {
                    final data = docs[i].data();

                    // Back-compat (message/email)
                    final text = (data['text'] ?? data['message'] ?? '')
                        .toString();
                    final senderId = (data['senderId'] ?? '').toString();
                    final senderEmail = (data['senderEmail'] ?? '').toString();
                    final isMe = senderId == _currentUid;

                    return ChatBubble(
                      text: text,
                      isMe: isMe,
                      email: senderEmail,
                    );
                  },
                );
              },
            ),
          ),

          // Input field
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: InputDecoration(
                        hintText: "Type a message...",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                      ),
                      onSubmitted: (_) => _sendMessage(),
                      enabled: _canSend, // disabled until we know the uid
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.send),
                    onPressed: _canSend ? _sendMessage : null,
                    color: Colors.blueAccent,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
