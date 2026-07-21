import 'package:flutter/material.dart';
import 'package:hydrosmart_iot/features/notification/presentation/notification_screen.dart';
import 'package:hydrosmart_iot/features/sensor/presentation/sensor_screen.dart';
import '../features/splash/presentation/splash_screen.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/profile/presentation/account_info_screen.dart';
import '../features/profile/presentation/change_password_screen.dart';
import '../features/profile/presentation/privacy_policy_screen.dart';
import '../features/profile/presentation/notification_settings_screen.dart';
import '../features/profile/presentation/help_center_screen.dart';
import '../features/profile/presentation/about_screen.dart';
import '../core/navigation/main_navigation_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String dashboard = '/dashboard';
  static const String sensor = '/sensor';
  static const String navAlert = '/notifikasi';
  static const String accountInfo = '/account-info';
  static const String changePassword = '/change-password';
  static const String privacyPolicy = '/privacy-policy';
  static const String notificationSettings = '/notification-settings';
  static const String helpCenter = '/help-center';
  static const String about = '/about';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case dashboard:
        return MaterialPageRoute(builder: (_) => const MainNavigationScreen());
      case sensor:
        return MaterialPageRoute(builder: (_) => const SensorScreen());
      case navAlert:
        return MaterialPageRoute(builder: (_) => const NotificationScreen());
      case accountInfo:
        return MaterialPageRoute(builder: (_) => const AccountInfoScreen());
      case changePassword:
        return MaterialPageRoute(builder: (_) => const ChangePasswordScreen());
      case privacyPolicy:
        return MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen());
      case notificationSettings:
        return MaterialPageRoute(builder: (_) => const NotificationSettingsScreen());
      case helpCenter:
        return MaterialPageRoute(builder: (_) => const HelpCenterScreen());
      case about:
        return MaterialPageRoute(builder: (_) => const AboutScreen());
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text('No route defined for ${settings.name}')),
          ),
        );
    }
  }
}
