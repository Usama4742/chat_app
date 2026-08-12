import 'package:chat_app/widgets/message_bubble.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ChatMessages extends StatelessWidget {
  const ChatMessages({
    super.key,
    required this.chatId,
    required this.onReply,
  });

  final String chatId;
  final void Function(Map<String, dynamic> message) onReply;

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      return const Center(
        child: Text('Please login again.'),
      );
    }

    return StreamBuilder<
        QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .orderBy(
            'createdAt',
            descending: true,
          )
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Something went wrong:\n${snapshot.error}',
              textAlign: TextAlign.center,
            ),
          );
        }

        final messages = snapshot.data?.docs ?? [];

        if (messages.isEmpty) {
          return const Center(
            child: Text('Say hello 👋'),
          );
        }

        return ListView.builder(
          reverse: true,
          padding: const EdgeInsets.only(
            top: 15,
            bottom: 15,
            left: 10,
            right: 10,
          ),
          itemCount: messages.length,
          itemBuilder: (context, index) {
            final doc = messages[index];
            final message = doc.data();

            final senderId =
                message['senderId'] as String? ?? '';

            final isMe =
                senderId == currentUser.uid;

            return GestureDetector(
              onLongPress: () {
                _showMessageActions(
                  context,
                  message,
                );
              },
              child: MessageBubble(
                message:
                    message['text'] as String? ?? '',
                isMe: isMe,
                username:
                    message['senderName'] as String?,
                createdAt:
                    message['createdAt'] as Timestamp?,
                replyTo:
                    message['replyTo']
                        as Map<String, dynamic>?,
              ),
            );
          },
        );
      },
    );
  }

  void _showMessageActions(
    BuildContext context,
    Map<String, dynamic> message,
  ) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(
                  Icons.reply,
                ),
                title: const Text('Reply'),
                onTap: () {
                  Navigator.pop(context);

                  onReply(message);
                },
              ),

              ListTile(
                leading: const Icon(
                  Icons.close,
                ),
                title: const Text('Cancel'),
                onTap: () {
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }
}