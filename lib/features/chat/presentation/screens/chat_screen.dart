import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/widgets/error_widget.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../providers/chat_provider.dart';
import '../widgets/chat_app_bar.dart';
import '../widgets/chat_input_field.dart';
import '../widgets/message_bubble.dart';
import '../widgets/pdf_attachment_card.dart';
import '../widgets/welcome_message.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _input = TextEditingController();
  final _focus = FocusNode();

  Future<void> _send() async {
    final sent = await context.read<ChatProvider>().send(_input.text);
    if (mounted && sent) _input.clear();
  }

  Future<void> _startNewChat() async {
    final created = await context.read<ChatProvider>().startNewChat();
    if (mounted && created) _input.clear();
  }

  void _useSuggestion(String question) {
    _input.value = TextEditingValue(
      text: question,
      selection: TextSelection.collapsed(offset: question.length),
    );
    _focus.requestFocus();
  }

  @override
  void dispose() {
    _input.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chat = context.watch<ChatProvider>();
    final messages = chat.messages;
    final selected = chat.selectedPdf;
    final uploaded = chat.uploadedPdf;
    final sending = chat.operation == ChatOperation.sending;
    final uploading = chat.operation == ChatOperation.uploadingPdf;
    final progress = chat.uploadProgress;
    final error = chat.error;

    return Scaffold(
      appBar: ChatAppBar(onNewChat: chat.isBusy ? null : _startNewChat),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 780),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: LayoutBuilder(
                builder: (context, constraints) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (chat.operation == ChatOperation.starting)
                      const Padding(
                        padding: EdgeInsets.only(bottom: 8),
                        child: LoadingWidget(label: 'Starting a new chat…'),
                      ),
                    Expanded(
                      child: messages.isEmpty
                          ? ListView(
                              children: [
                                WelcomeMessage(
                                  onSuggestion: chat.canUseSession
                                      ? _useSuggestion
                                      : null,
                                ),
                              ],
                            )
                          : ListView.builder(
                              reverse: true,
                              itemCount: messages.length + (sending ? 1 : 0),
                              itemBuilder: (context, index) {
                                if (sending && index == 0) {
                                  return const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 12),
                                    child: LoadingWidget(
                                      label: 'Preparing your answer…',
                                    ),
                                  );
                                }
                                final messageIndex =
                                    messages.length -
                                    1 -
                                    index +
                                    (sending ? 1 : 0);
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: MessageBubble(
                                    message: messages[messageIndex],
                                  ),
                                );
                              },
                            ),
                    ),
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: constraints.maxHeight * 0.42,
                      ),
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (error != null)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: ErrorNotice(
                                  message: error,
                                  onAction:
                                      chat.sessionId == null && !chat.isBusy
                                      ? _startNewChat
                                      : null,
                                  actionLabel: 'New Chat',
                                ),
                              ),
                            if (uploaded != null)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: PdfAttachmentCard(
                                  filename: uploaded.filename,
                                  status: 'Ready for questions',
                                ),
                              ),
                            if (selected != null)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: PdfAttachmentCard(
                                  filename: selected.filename,
                                  status: uploading
                                      ? (progress == 1
                                            ? 'Reading your PDF…'
                                            : 'Uploading PDF…')
                                      : 'Click Upload to ask about this PDF',
                                  isUploading: uploading,
                                  progress: progress == 1 ? null : progress,
                                  onRemove: chat.isBusy
                                      ? null
                                      : chat.removeSelection,
                                  onUpload: chat.canUseSession
                                      ? chat.uploadSelectedPdf
                                      : null,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    ChatInputField(
                      controller: _input,
                      focusNode: _focus,
                      enabled: chat.canUseSession,
                      onAttach: chat.selectPdf,
                      onSend: _send,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
