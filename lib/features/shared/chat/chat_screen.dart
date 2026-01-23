import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../data/services/chat_service.dart';
import '../../../data/models/message_model.dart';
import '../../../data/models/room_model.dart';
import '../../tenant/room_detail/room_detail_screen.dart';

class ChatScreen extends StatefulWidget {
  final String conversationId;
  final String otherUserId;

  const ChatScreen({
    super.key,
    required this.conversationId,
    required this.otherUserId,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _textCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();

  final ChatService _chatService = ChatService();
  final String _currentUserId =
      FirebaseAuth.instance.currentUser!.uid;

  String _roomTitle = '';
  String _tenantId = '';
  String _tenantName = '';
  String _landlordId = '';
  String _landlordName = '';

  @override
  void initState() {
    super.initState();

    _chatService.markMessagesAsRead(
      widget.conversationId,
      _currentUserId,
    );
  }

  // ================= SEND MESSAGE =================
  Future<void> _sendMessage() async {
    final text = _textCtrl.text.trim();
    if (text.isEmpty) return;

    _textCtrl.clear();

    await _chatService.sendMessage(
      conversationId: widget.conversationId,
      senderId: _currentUserId,
      text: text,
    );

    _scrollToBottom();
  }

  void _scrollToBottom() {
    if (!_scrollCtrl.hasClients) return;

    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          0,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('conversations')
          .doc(widget.conversationId)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final data =
            snapshot.data!.data() as Map<String, dynamic>? ?? {};

        _roomTitle = data['roomTitle'] ?? _roomTitle;
        _tenantName = data['tenantName'] ?? _tenantName;
        _landlordName = data['landlordName'] ?? _landlordName;
        _tenantId = data['tenantId'] ?? '';
        _landlordId = data['landlordId'] ?? '';

        final isLandlord = _currentUserId == _landlordId;
        final otherUserName =
        isLandlord ? _tenantName : _landlordName;

        return Scaffold(
          appBar: AppBar(
            titleSpacing: 0,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  otherUserName,
                  style: const TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 2),
                Text(
                  'Phòng: $_roomTitle',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
          body: Column(
            children: [
              Expanded(
                child: StreamBuilder<List<Message>>(
                  stream:
                  _chatService.getMessages(widget.conversationId),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Center(
                        child: CircularProgressIndicator(),
                      );
                    }

                    final messages = snapshot.data!;
                    if (messages.isEmpty) {
                      return const Center(
                        child: Text('Chưa có tin nhắn'),
                      );
                    }

                    return ListView.builder(
                      controller: _scrollCtrl,
                      reverse: true,
                      padding: const EdgeInsets.all(12),
                      itemCount: messages.length,
                      itemBuilder: (context, index) {
                        final msg = messages[index];
                        final isMe =
                            msg.senderId == _currentUserId;

                        final senderName = isMe
                            ? 'Bạn'
                            : (msg.senderId == _tenantId
                            ? _tenantName
                            : _landlordName);

                        if (msg.type == 'room') {
                          return _roomMessageCard(msg, senderName);
                        }

                        return _textBubble(msg, isMe, senderName);
                      },
                    );
                  },
                ),
              ),
              _inputBar(),
            ],
          ),
        );
      },
    );
  }

  // ================= ROOM MESSAGE =================
  Widget _roomMessageCard(Message msg, String senderName) {
    if (msg.roomId == null) return const SizedBox();

    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance
          .collection('rooms')
          .doc(msg.roomId)
          .get(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || !snapshot.data!.exists) {
          return const SizedBox();
        }

        final room = Room.fromFirestore(snapshot.data!);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              senderName,
              style: const TextStyle(
                fontSize: 11,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 4),
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => RoomDetailScreen(room: room),
                  ),
                );
              },
              child: Card(
                color: Colors.orange.shade50,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  leading:
                  const Icon(Icons.home, color: Colors.orange),
                  title: Text(
                    room.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: const Text(
                    'Xem chi tiết phòng',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // ================= TEXT MESSAGE =================
  Widget _textBubble(
      Message msg,
      bool isMe,
      String senderName,
      ) {
    return Align(
      alignment:
      isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Column(
        crossAxisAlignment:
        isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Text(
            senderName,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 2),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 10,
            ),
            margin: const EdgeInsets.symmetric(vertical: 4),
            constraints: const BoxConstraints(maxWidth: 280),
            decoration: BoxDecoration(
              color: isMe ? Colors.orange : Colors.grey.shade200,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              msg.text,
              style: TextStyle(
                color: isMe ? Colors.white : Colors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================= INPUT BAR =================
  Widget _inputBar() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _textCtrl,
                onSubmitted: (_) => _sendMessage(),
                decoration: InputDecoration(
                  hintText: 'Nhập tin nhắn...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
              ),
            ),
            IconButton(
              icon:
              const Icon(Icons.send, color: Colors.orange),
              onPressed: _sendMessage,
            ),
          ],
        ),
      ),
    );
  }
}
