import 'package:flutter/material.dart';

class WelcomeMessage extends StatelessWidget {
  const WelcomeMessage({required this.onSuggestion, super.key});

  final ValueChanged<String>? onSuggestion;

  static const _suggestions = [
    'Explain binary search.',
    'How do I write a study plan?',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        children: [
          Icon(
            Icons.chat_bubble_outline,
            size: 30,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: 16),
          Text(
            'What would you like to explore?',
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          const Text(
            'Ask a general question or upload a PDF to ask about its contents.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 18),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final question in _suggestions)
                ActionChip(
                  label: Text(question),
                  onPressed: onSuggestion == null
                      ? null
                      : () => onSuggestion!(question),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
