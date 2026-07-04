import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'lib/providers/app_state.dart';
import 'lib/screens/login_screen.dart';
import 'lib/screens/main_navigation.dart';
import 'lib/theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState(),
      child: const AlKautsarApp(),
    ),
  );
}

class AlKautsarApp extends StatelessWidget {
  const AlKautsarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, child) {
        return MaterialApp(
          title: 'Al-Kautsar Mobile',
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.system, // Adapts to system settings
          debugShowCheckedModeBanner: false,
          initialRoute: appState.isAuthenticated ? '/dashboard' : '/',
          routes: {
            '/': (context) => const LoginScreen(),
            '/dashboard': (context) => const MainNavigationWrapper(),
          },
        );
      },
    );
  }
}
