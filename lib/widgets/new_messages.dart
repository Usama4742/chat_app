import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class NewMessages extends StatefulWidget {
  const NewMessages({
    super.key,
    required this.chatId,
    required this.otherUserId,
    this.replyMessage,
    required this.onCancelReply,
  });

  final String chatId;
  final String otherUserId;

  final Map<String, dynamic>? replyMessage;

  final VoidCallback onCancelReply;

  @override
  State<NewMessages> createState() => _NewMessagesState();
}

class _NewMessagesState extends State<NewMessages> {
  final _messagesController = TextEditingController();

  bool _showEmojiPicker = false;
  bool _isSending = false;

  @override
  void dispose() {
    _messagesController.dispose();
    super.dispose();
  }

  // void _toggleEmojiPicker() {
  //   FocusScope.of(context).unfocus();

  //   setState(() {
  //     _showEmojiPicker = !_showEmojiPicker;
  //   });
  // }

  Future<void> _submitMessage() async {
    final enteredMessage = _messagesController.text.trim();

    if (enteredMessage.isEmpty || _isSending) {
      return;
    }

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return;
    }

    setState(() {
      _isSending = true;
    });

    try {
      final firestore = FirebaseFirestore.instance;

      final userDoc = await firestore.collection('users').doc(user.uid).get();

      final otherUserDoc = await firestore
          .collection('users')
          .doc(widget.otherUserId)
          .get();

      final userData = userDoc.data() ?? {};

      final otherUserData = otherUserDoc.data() ?? {};

      final currentUsername = userData['username']?.toString() ?? 'User';

      final currentImage = userData['ImageURL']?.toString() ?? '';

      final otherUsername = otherUserData['username']?.toString() ?? 'User';

      final otherImage = otherUserData['ImageURL']?.toString() ?? '';

      final chatRef = firestore.collection('chats').doc(widget.chatId);

      final Map<String, dynamic> messageData = {
        'text': enteredMessage,
        'senderId': user.uid,
        'receiverId': widget.otherUserId,
        'senderName': currentUsername,
        'createdAt': FieldValue.serverTimestamp(),
      };

      // ==============================
      // REPLY INFORMATION
      // ==============================

      if (widget.replyMessage != null) {
        final reply = widget.replyMessage!;

        messageData['replyTo'] = {
          'messageId': reply['messageId'],
          'text': reply['text']?.toString() ?? '',
          'senderId': reply['senderId']?.toString() ?? '',
          'senderName': reply['senderName']?.toString() ?? 'User',
        };
      }

      // ==============================
      // ADD MESSAGE
      // ==============================

      await chatRef.collection('messages').add(messageData);

      // ==============================
      // UPDATE CHAT
      // ==============================

      await chatRef.set({
        'participants': [user.uid, widget.otherUserId],

        'lastMessage': enteredMessage,

        'lastMessageAt': FieldValue.serverTimestamp(),

        'participantNames': {
          user.uid: currentUsername,
          widget.otherUserId: otherUsername,
        },

        'participantImages': {
          user.uid: currentImage,
          widget.otherUserId: otherImage,
        },
      }, SetOptions(merge: true));

      _messagesController.clear();

      widget.onCancelReply();

      if (_showEmojiPicker && mounted) {
        setState(() {
          _showEmojiPicker = false;
        });
      }
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).clearSnackBars();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to send message:\n$error')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSending = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // ==============================
        // REPLY PREVIEW
        // ==============================
        if (widget.replyMessage != null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              border: Border(top: BorderSide(color: Colors.grey.shade300)),
            ),
            child: Row(
              children: [
                Container(
                  width: 4,
                  height: 45,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.replyMessage!['senderName']?.toString() ??
                            'User',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),

                      const SizedBox(height: 3),

                      Text(
                        widget.replyMessage!['text']?.toString() ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: Colors.grey.shade700),
                      ),
                    ],
                  ),
                ),

                IconButton(
                  onPressed: widget.onCancelReply,
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),

        // ==============================
        // MESSAGE INPUT
        // ==============================
        SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // IconButton(
                //   onPressed: _toggleEmojiPicker,
                //   icon: Icon(
                //     _showEmojiPicker
                //         ? Icons.keyboard
                //         : Icons.emoji_emotions_outlined,
                //   ),
                //   color: Theme.of(context).colorScheme.primary,
                // ),

                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: Colors.grey),
                      ),
                      child: TextField(
                        controller: _messagesController,
                        minLines: 1,
                        maxLines: 5,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          hintText: 'Enter Your Message',
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 5),

                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: CircleAvatar(
                    radius: 23,
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    child: IconButton(
                      onPressed: _isSending ? null : _submitMessage,
                      icon: _isSending
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.send, color: Colors.white, size: 20),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
