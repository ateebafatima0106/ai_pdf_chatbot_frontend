import 'package:flutter/material.dart';

import '../../domain/entities/chat_message.dart';

class MessageBubble extends StatelessWidget {
  const MessageBubble({required this.message, super.key});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final fromUser = message.role == ChatRole.user;

    return Align(
      alignment: fromUser ? Alignment.centerRight : Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: 0.88,
        alignment: fromUser ? Alignment.centerRight : Alignment.centerLeft,
        child: Align(
          alignment: fromUser ? Alignment.centerRight : Alignment.centerLeft,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: fromUser ? colors.primaryContainer : colors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: colors.outlineVariant),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    fromUser ? 'You' : 'Assistant',
                    style: theme.textTheme.labelMedium,
                  ),
                  const SizedBox(height: 5),
                  SelectableText(
                    message.text,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: fromUser
                          ? colors.onPrimaryContainer
                          : colors.onSurface,
                    ),
                  ),
                  if (message.sourcePages.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text('Pages used', style: theme.textTheme.labelMedium),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        for (final page in message.sourcePages)
                          Chip(label: Text('Page $page')),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
