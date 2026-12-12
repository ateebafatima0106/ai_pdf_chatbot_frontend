import 'package:flutter/material.dart';

import '../../domain/usecases/send_message.dart';

class ChatInputField extends StatelessWidget {
  const ChatInputField({
    required this.controller,
    required this.focusNode,
    required this.enabled,
    required this.onAttach,
    required this.onSend,
    super.key,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool enabled;
  final VoidCallback onAttach;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: controller,
    builder: (context, value, _) {
      final text = value.text.trim();
      final canSend =
          enabled &&
          text.isNotEmpty &&
          text.runes.length <= SendMessage.maxQuestionLength;
      return Row(
        children: [
          IconButton.outlined(
            onPressed: enabled ? onAttach : null,
            tooltip: 'Select a PDF',
            icon: const Icon(Icons.attach_file),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              readOnly: !enabled,
              textInputAction: TextInputAction.send,
              maxLength: SendMessage.maxQuestionLength,
              onSubmitted: canSend ? (_) => onSend() : null,
              decoration: InputDecoration(
                hintText: 'Ask a question',
                counterText: '',
                filled: true,
                fillColor: Theme.of(context).colorScheme.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton.filled(
            onPressed: canSend ? onSend : null,
            tooltip: 'Send question',
            icon: const Icon(Icons.arrow_upward),
          ),
        ],
      );
    },
  );
}
