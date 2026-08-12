import 'package:chat_app/screens/auth.dart';
import 'package:chat_app/screens/chat_conversation.dart';
import 'package:chat_app/screens/user_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  // ==========================================
  // DELETE CHAT
  // ==========================================

  Future<void> _deleteChat(
    BuildContext context,
    String chatId,
    String userName,
  ) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Chat?'),
          content: Text(
            'Delete your conversation with $userName?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text(
                'Delete',
                style: TextStyle(
                  color: Colors.red,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true) {
      return;
    }

    try {
      final firestore =
          FirebaseFirestore.instance;

      // ==========================================
      // DELETE ALL MESSAGES
      // ==========================================

      final messagesSnapshot = await firestore
          .collection('chats')
          .doc(chatId)
          .collection('messages')
          .get();

      final batch = firestore.batch();

      for (final message
          in messagesSnapshot.docs) {
        batch.delete(message.reference);
      }

      // ==========================================
      // DELETE CHAT DOCUMENT
      // ==========================================

      batch.delete(
        firestore
            .collection('chats')
            .doc(chatId),
      );

      await batch.commit();

      if (!context.mounted) return;

      ScaffoldMessenger.of(context)
          .clearSnackBars();

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            'Chat with $userName deleted.',
          ),
        ),
      );
    } catch (error) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context)
          .clearSnackBars();

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            'Failed to delete chat:\n$error',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser =
        FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      return const Scaffold(
        body: Center(
          child: Text(
            'Please login again.',
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Chats',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),

        actions: [
          IconButton(
            tooltip: 'Logout',
            onPressed: () async {
              await FirebaseAuth.instance
                  .signOut();

              if (!context.mounted) return;

              Navigator.of(context)
                  .pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (_) =>
                      const AuthScreen(),
                ),
                (route) => false,
              );
            },
            icon: const Icon(
              Icons.logout,
            ),
          ),
        ],
      ),

      // ==========================================
      // NEW CHAT BUTTON
      // ==========================================

      floatingActionButton:
          FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) =>
                  const UsersScreen(),
            ),
          );
        },
        child: const Icon(
          Icons.chat,
        ),
      ),

      // ==========================================
      // CHATS
      // ==========================================

      body: StreamBuilder<
          QuerySnapshot<
              Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('chats')
            .where(
              'participants',
              arrayContains:
                  currentUser.uid,
            )
            .orderBy(
              'lastMessageAt',
              descending: true,
            )
            .snapshots(),

        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child:
                  CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding:
                    const EdgeInsets.all(20),
                child: Text(
                  'Unable to load chats.\n\n'
                  '${snapshot.error}',
                  textAlign:
                      TextAlign.center,
                ),
              ),
            );
          }

          final chats =
              snapshot.data?.docs ?? [];

          // ==========================================
          // NO CHATS
          // ==========================================

          if (chats.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize:
                    MainAxisSize.min,
                children: [
                  const Icon(
                    Icons
                        .chat_bubble_outline,
                    size: 80,
                    color: Colors.grey,
                  ),
                  const SizedBox(
                    height: 15,
                  ),
                  const Text(
                    'No chats yet',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.separated(
            itemCount: chats.length,

            separatorBuilder:
                (_, __) => const Divider(
              height: 1,
              indent: 80,
            ),

            itemBuilder:
                (context, index) {
              final chat =
                  chats[index].data();

              // ==========================================
              // PARTICIPANTS
              // ==========================================

              final participants =
                  List<String>.from(
                chat['participants'] ??
                    [],
              );

              final otherUserId =
                  participants.firstWhere(
                (id) =>
                    id !=
                    currentUser.uid,
                orElse: () => '',
              );

              if (otherUserId.isEmpty) {
                return const SizedBox
                    .shrink();
              }

              // ==========================================
              // USER DATA
              // ==========================================

              final participantNames =
                  Map<String, dynamic>.from(
                chat['participantNames'] ??
                    {},
              );

              final participantImages =
                  Map<String, dynamic>.from(
                chat['participantImages'] ??
                    {},
              );

              final otherUserName =
                  participantNames[
                              otherUserId]
                          ?.toString() ??
                      'User';

              final image =
                  participantImages[
                              otherUserId]
                          ?.toString();

              // ==========================================
              // LAST MESSAGE
              // ==========================================

              final lastMessage =
                  chat['lastMessage']
                          ?.toString() ??
                      '';

              // ==========================================
              // LAST MESSAGE TIME
              // ==========================================

              final Timestamp?
                  lastMessageAt =
                  chat['lastMessageAt']
                      as Timestamp?;

              String messageDate = '';

              if (lastMessageAt != null) {
                final date =
                    lastMessageAt
                        .toDate();

                final now =
                    DateTime.now();

                if (date.year ==
                        now.year &&
                    date.month ==
                        now.month &&
                    date.day ==
                        now.day) {
                  messageDate =
                      DateFormat(
                    'h:mm a',
                  ).format(date);
                } else if (date.year ==
                    now.year) {
                  messageDate =
                      DateFormat(
                    'dd MMM',
                  ).format(date);
                } else {
                  messageDate =
                      DateFormat(
                    'dd/MM/yyyy',
                  ).format(date);
                }
              }

              // ==========================================
              // CHAT TILE
              // ==========================================

              return ListTile(
                contentPadding:
                    const EdgeInsets
                        .symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),

                // ==========================================
                // PROFILE IMAGE
                // ==========================================

                leading: CircleAvatar(
                  radius: 27,
                  backgroundImage:
                      image != null &&
                              image.isNotEmpty
                          ? NetworkImage(
                              image,
                            )
                          : null,
                  child:
                      image == null ||
                              image.isEmpty
                          ? const Icon(
                              Icons.person,
                              size: 28,
                            )
                          : null,
                ),

                // ==========================================
                // NAME + TIME
                // ==========================================

                title: Row(
                  children: [
                    Expanded(
                      child: Text(
                        otherUserName,
                        style:
                            const TextStyle(
                          fontWeight:
                              FontWeight.bold,
                          fontSize: 16,
                        ),
                        overflow:
                            TextOverflow
                                .ellipsis,
                      ),
                    ),

                    if (messageDate
                        .isNotEmpty)
                      Text(
                        messageDate,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors
                              .grey
                              .shade600,
                        ),
                      ),
                  ],
                ),

                // ==========================================
                // LAST MESSAGE
                // ==========================================

                subtitle: Text(
                  lastMessage,
                  maxLines: 1,
                  overflow:
                      TextOverflow.ellipsis,
                ),

                // ==========================================
                // THREE DOT MENU
                // ==========================================

                trailing:
                    PopupMenuButton<String>(
                  onSelected:
                      (value) {
                    if (value ==
                        'delete') {
                      _deleteChat(
                        context,
                        chats[index].id,
                        otherUserName,
                      );
                    }
                  },

                  itemBuilder:
                      (context) => [
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(
                            Icons
                                .delete_outline,
                            color:
                                Colors.red,
                          ),
                          SizedBox(
                            width: 10,
                          ),
                          Text(
                            'Delete Chat',
                            style:
                                TextStyle(
                              color:
                                  Colors.red,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                // ==========================================
                // OPEN CHAT
                // ==========================================

                onTap: () {
                  Navigator.of(
                          context)
                      .push(
                    MaterialPageRoute(
                      builder: (_) =>
                          ChatConversationScreen(
                        chatId:
                            chats[index]
                                .id,
                        otherUserId:
                            otherUserId,
                        otherUserName:
                            otherUserName,
                        otherUserImage:
                            image,
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}