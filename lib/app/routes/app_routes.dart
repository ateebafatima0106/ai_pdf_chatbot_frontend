import 'package:flutter/material.dart';

import '../../features/chat/presentation/screens/chat_screen.dart';
import '../../features/splash/presentation/screens/splash_screen.dart';

abstract final class AppRoutes {
  static const splash = '/';
  static const chat = '/chat';

  static final Map<String, WidgetBuilder> routes = {
    splash: (_) => const SplashScreen(),
    chat: (_) => const ChatScreen(),
  };
}
