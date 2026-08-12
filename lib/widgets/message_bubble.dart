import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.message,
    required this.isMe,
    this.username,
    this.createdAt,
    this.replyTo,
  });

  final String message;
  final bool isMe;
  final String? username;
  final Timestamp? createdAt;
  final Map<String, dynamic>? replyTo;

  @override
  Widget build(BuildContext context) {
    final displayName =
        username?.trim().isNotEmpty == true
            ? username!.trim()
            : 'User';

    final messageTime =
        createdAt != null
            ? DateFormat('h:mm a')
                .format(createdAt!.toDate())
            : '';

    return Align(
      alignment:
          isMe
              ? Alignment.centerRight
              : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth:
              MediaQuery.of(context)
                      .size
                      .width *
                  0.65,
        ),
        margin:
            const EdgeInsets.symmetric(
          vertical: 3,
          horizontal: 6,
        ),
        padding:
            const EdgeInsets.symmetric(
          horizontal: 13,
          vertical: 9,
        ),
        decoration: BoxDecoration(
          color: isMe
              ? Theme.of(context)
                  .colorScheme
                  .primary
              : Colors.grey.shade200,
          borderRadius:
              BorderRadius.only(
            topLeft:
                const Radius.circular(16),
            topRight:
                const Radius.circular(16),
            bottomLeft:
                Radius.circular(
              isMe ? 16 : 3,
            ),
            bottomRight:
                Radius.circular(
              isMe ? 3 : 16,
            ),
          ),
        ),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            // ==========================
            // SENDER NAME
            // ==========================

            Text(
              displayName,
              style: TextStyle(
                fontSize: 13,
                fontWeight:
                    FontWeight.bold,
                color: isMe
                    ? Colors.white
                        .withOpacity(0.9)
                    : Theme.of(context)
                        .colorScheme
                        .primary,
              ),
            ),

            const SizedBox(height: 4),

            // ==========================
            // REPLIED MESSAGE
            // ==========================

            if (replyTo != null)
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.all(8),
                margin:
                    const EdgeInsets.only(
                  bottom: 5,
                ),
                decoration:
                    BoxDecoration(
                  color: isMe
                      ? Colors.white
                          .withOpacity(0.15)
                      : Colors.white,
                  borderRadius:
                      BorderRadius.circular(
                    7,
                  ),
                  border: Border(
                    left: BorderSide(
                      color: isMe
                          ? Colors.white
                          : Theme.of(context)
                              .colorScheme
                              .primary,
                      width: 3,
                    ),
                  ),
                ),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      replyTo![
                                  'senderName']
                              ?.toString() ??
                          'User',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight:
                            FontWeight.bold,
                        color: isMe
                            ? Colors.white
                            : Theme.of(context)
                                .colorScheme
                                .primary,
                      ),
                    ),
                    const SizedBox(
                      height: 2,
                    ),
                    Text(
                      replyTo!['text']
                              ?.toString() ??
                          '',
                      maxLines: 2,
                      overflow:
                          TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: isMe
                            ? Colors.white
                                .withOpacity(
                                0.85,
                              )
                            : Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),

            // ==========================
            // MESSAGE
            // ==========================

            Text(
              message,
              style: TextStyle(
                fontSize: 18,
                color: isMe
                    ? Colors.white
                    : Colors.black87,
              ),
            ),

            const SizedBox(height: 3),

            // ==========================
            // TIME
            // ==========================

            Align(
              alignment:
                  Alignment.bottomRight,
              child: Text(
                messageTime,
                style: TextStyle(
                  fontSize: 11,
                  color: isMe
                      ? Colors.white
                          .withOpacity(0.75)
                      : Colors.grey.shade600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}