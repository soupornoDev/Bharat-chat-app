import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await BcThemeController.instance.load();
  runApp(const BharatChatApp());
}

class BharatChatApp extends StatelessWidget {
  const BharatChatApp({super.key});

  @override
  Widget build(BuildContext context) {
    final tc = BcThemeController.instance;
    return AnimatedBuilder(
      animation: tc,
      builder: (context, child) {
        return MaterialApp(
          title: 'Bharat Chat',
          debugShowCheckedModeBanner: false,
          themeMode: tc.themeMode,
          theme: BcAppTheme.light(tc.accentColor),
          darkTheme: BcAppTheme.dark(tc.accentColor),
          home: const BharatSplashScreen(),
        );
      },
    );
  }
}
