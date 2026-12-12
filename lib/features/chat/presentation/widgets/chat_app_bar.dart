import 'package:flutter/material.dart';

class ChatAppBar extends StatelessWidget implements PreferredSizeWidget {
  const ChatAppBar({required this.onNewChat, super.key});

  final VoidCallback? onNewChat;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) => AppBar(
    title: const Text('AI PDF Assistant'),
    actions: [
      TextButton.icon(
        onPressed: onNewChat,
        icon: const Icon(Icons.add),
        label: const Text('New Chat'),
      ),
      const SizedBox(width: 8),
    ],
  );
}
