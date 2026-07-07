import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'screens/main_navigation_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: KannadaSummaryApp()));
}

class KannadaSummaryApp extends StatelessWidget {
  const KannadaSummaryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Kannada Summaries',
      theme: AppTheme.dark,
      home: const MainNavigationScreen(),
    );
  }
}
