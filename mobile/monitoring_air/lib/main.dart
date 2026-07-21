import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'routes/app_routes.dart';
import 'firebase_options.dart';
import 'features/auth/data/services/auth_service.dart';
import 'core/theme/theme_manager.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize ThemeManager
  final themeManager = ThemeManager();
  await themeManager.initialize();
  
  // Initialize Firebase only for non-web platforms
  if (!kIsWeb) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }
  
  // Initialize AuthService for all platforms
  final authService = AuthService();
  await authService.initialize();
  
  runApp(const HydroSmartApp());
}

class HydroSmartApp extends StatelessWidget {
  const HydroSmartApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ThemeManager(),
      builder: (context, child) {
        final themeManager = ThemeManager();
        return MaterialApp(
          title: 'HydroSmart IoT',
          debugShowCheckedModeBanner: false,
          theme: themeManager.lightTheme,
          darkTheme: themeManager.darkTheme,
          themeMode: themeManager.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          initialRoute: AppRoutes.splash,
          onGenerateRoute: AppRoutes.generateRoute,
        );
      },
    );
  }
}
