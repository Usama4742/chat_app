import 'package:chat_app/widgets/chat_messages.dart';
import 'package:chat_app/widgets/new_messages.dart';
import 'package:flutter/material.dart';

class ChatConversationScreen extends StatefulWidget {
  const ChatConversationScreen({
    super.key,
    required this.chatId,
    required this.otherUserId,
    required this.otherUserName,
    this.otherUserImage,
  });

  final String chatId;
  final String otherUserId;
  final String otherUserName;
  final String? otherUserImage;

  @override
  State<ChatConversationScreen> createState() =>
      _ChatConversationScreenState();
}

class _ChatConversationScreenState
    extends State<ChatConversationScreen> {
  Map<String, dynamic>? _replyMessage;

  void _startReply(Map<String, dynamic> message) {
    setState(() {
      _replyMessage = message;
    });
  }

  void _cancelReply() {
    setState(() {
      _replyMessage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(
            Icons.arrow_back_ios_new,
          ),
        ),
        titleSpacing: 0,
        title: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundImage:
                  widget.otherUserImage != null &&
                          widget.otherUserImage!.isNotEmpty
                      ? NetworkImage(widget.otherUserImage!)
                      : null,
              child:
                  widget.otherUserImage == null ||
                          widget.otherUserImage!.isEmpty
                      ? const Icon(Icons.person)
                      : null,
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Text(
                widget.otherUserName,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),

      body: Column(
        children: [
          Expanded(
            child: ChatMessages(
              chatId: widget.chatId,
              onReply: _startReply,
            ),
          ),

          NewMessages(
            chatId: widget.chatId,
            otherUserId: widget.otherUserId,
            replyMessage: _replyMessage,
            onCancelReply: _cancelReply,
          ),
        ],
      ),
    );
  }
}