import 'package:flutter/material.dart';

import 'routes/app_routes.dart';
import 'theme/app_theme.dart';

class AiPdfAssistantApp extends StatelessWidget {
  const AiPdfAssistantApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'AI PDF Assistant',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    initialRoute: AppRoutes.splash,
    routes: AppRoutes.routes,
  );
}
