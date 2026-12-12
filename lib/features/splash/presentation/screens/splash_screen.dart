import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/widgets/error_widget.dart';
import '../../../../core/widgets/loading_widget.dart';
import '../../../chat/presentation/providers/chat_provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _initialize();
    });
  }

  Future<void> _initialize() async {
    final ready = await context.read<ChatProvider>().initialize();
    if (mounted && ready) {
      Navigator.of(context).pushReplacementNamed(AppRoutes.chat);
    }
  }

  @override
  Widget build(BuildContext context) {
    final error = context.watch<ChatProvider>().error;
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 34,
                    backgroundColor: theme.colorScheme.primaryContainer,
                    foregroundColor: theme.colorScheme.onPrimaryContainer,
                    child: const Icon(Icons.picture_as_pdf_outlined, size: 32),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'AI PDF Assistant',
                    style: theme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Your intelligent document companion.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 28),
                  if (error == null)
                    const LoadingWidget(label: 'Getting your chat ready…')
                  else
                    ErrorNotice(message: error, onAction: _initialize),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
