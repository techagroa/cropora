import 'package:flutter/material.dart';

import '../../presentation/screens/language_select_screen.dart';
import '../../presentation/screens/navigations/ledger_screen.dart';
import '../../presentation/screens/notifications_screen.dart';
import '../../presentation/screens/settings_screen.dart';

import '../../presentation/screens/auth/login_screen.dart';
import '../../presentation/screens/auth/register_screen.dart';

import '../../presentation/screens/navigations/community_screen.dart';
import '../../presentation/screens/navigations/explore_screen.dart';
import '../../presentation/screens/navigations/home_screen.dart';
import '../../presentation/screens/navigations/market_screen.dart';
import '../../presentation/screens/navigations/profile_screen.dart';
import '../../presentation/screens/plant_disease_screen.dart';

class AppRoutes {
  static const String languageSelect = '/';
  static const String login = '/login';
  static const String register = '/signup';
  static const String legacyRegister = '/register';
  static const String home = '/home';
  static const String explore = '/explore';
  static const String market = '/market';
  static const String community = '/community';
  static const String profile = '/profile';
  static const String plantDisease = '/plant-disease';
  static const String ledger = '/ledger';
  static const String notifications = '/notifications';
  static const String settings = '/settings';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case languageSelect:
        return MaterialPageRoute(builder: (_) => const LanguageSelectScreen());
      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case register:
      case legacyRegister:
        return MaterialPageRoute(builder: (_) => const RegisterScreen());
      case home:
        return MaterialPageRoute(
          builder: (_) => HomeScreen(isGuest: settings.arguments == true),
        );
      case explore:
        return MaterialPageRoute(builder: (_) => const ExploreScreen());
      case market:
        return MaterialPageRoute(builder: (_) => const MarketScreen());
      case community:
        return MaterialPageRoute(builder: (_) => const CommunityScreen());
      case profile:
        return MaterialPageRoute(builder: (_) => const ProfileScreen());
      case plantDisease:
        return MaterialPageRoute(builder: (_) => const PlantDiseaseScreen());
      case ledger:
        return MaterialPageRoute(builder: (_) => const LedgerScreen());
      case notifications:
        return MaterialPageRoute(builder: (_) => const NotificationsScreen());
      case AppRoutes.settings:
        return MaterialPageRoute(builder: (_) => const SettingsScreen());
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text('404 Not Found : ${settings.name}')),
          ),
        );
    }
  }
}
