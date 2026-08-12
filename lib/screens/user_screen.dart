import 'package:chat_app/screens/chat_conversation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  String _createChatId(
    String currentUserId,
    String otherUserId,
  ) {
    final ids = [
      currentUserId,
      otherUserId,
    ]..sort();

    return '${ids[0]}_${ids[1]}';
  }

  Future<void> _deleteUser(
    BuildContext context,
    String userId,
    String username,
  ) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete User?'),
          content: Text(
            'Remove "$username" from the New Chat list?',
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
      await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .delete();

      if (!context.mounted) return;

      ScaffoldMessenger.of(context)
          .clearSnackBars();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '$username removed from New Chat.',
          ),
        ),
      );
    } catch (error) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context)
          .clearSnackBars();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Failed to delete user:\n$error',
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
          child: Text('Please login again.'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'New Chat',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: StreamBuilder<
          QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('users')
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

          final users =
              snapshot.data?.docs ?? [];

          // Don't show current user.
          final otherUsers = users
              .where(
                (user) =>
                    user.id != currentUser.uid,
              )
              .toList();

          if (otherUsers.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize:
                    MainAxisSize.min,
                children: [
                  Icon(
                    Icons.people_outline,
                    size: 70,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 15),
                  Text(
                    'No other users found',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Ask another user to create an account.',
                    style: TextStyle(
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.separated(
            itemCount: otherUsers.length,

            separatorBuilder: (_, __) =>
                const Divider(
              height: 1,
              indent: 80,
            ),

            itemBuilder: (context, index) {
              final user =
                  otherUsers[index];

              final data = user.data();

              final username =
                  data['username']
                          ?.toString() ??
                      'User';

              final email =
                  data['email']
                          ?.toString() ??
                      '';

              final imageUrl =
                  data['ImageURL']
                      ?.toString();

              final chatId =
                  _createChatId(
                currentUser.uid,
                user.id,
              );

              return ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 7,
                ),

                leading: CircleAvatar(
                  radius: 27,
                  backgroundImage:
                      imageUrl != null &&
                              imageUrl.isNotEmpty
                          ? NetworkImage(
                              imageUrl,
                            )
                          : null,
                  child:
                      imageUrl == null ||
                              imageUrl.isEmpty
                          ? const Icon(
                              Icons.person,
                              size: 28,
                            )
                          : null,
                ),

                title: Text(
                  username,
                  style: const TextStyle(
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),

                subtitle: Text(
                  email,
                  maxLines: 1,
                  overflow:
                      TextOverflow.ellipsis,
                ),

                trailing: PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'chat') {
                      Navigator.of(context)
                          .push(
                        MaterialPageRoute(
                          builder: (_) =>
                              ChatConversationScreen(
                            chatId: chatId,
                            otherUserId:
                                user.id,
                            otherUserName:
                                username,
                            otherUserImage:
                                imageUrl,
                          ),
                        ),
                      );
                    }

                    if (value == 'delete') {
                      _deleteUser(
                        context,
                        user.id,
                        username,
                      );
                    }
                  },

                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'chat',
                      child: Row(
                        children: [
                          Icon(
                            Icons.chat_outlined,
                          ),
                          SizedBox(width: 10),
                          Text('Chat'),
                        ],
                      ),
                    ),

                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                          ),
                          SizedBox(width: 10),
                          Text(
                            'Delete',
                            style: TextStyle(
                              color: Colors.red,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                onTap: () {
                  Navigator.of(context)
                      .push(
                    MaterialPageRoute(
                      builder: (_) =>
                          ChatConversationScreen(
                        chatId: chatId,
                        otherUserId: user.id,
                        otherUserName:
                            username,
                        otherUserImage:
                            imageUrl,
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