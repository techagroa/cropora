import 'package:cropora/core/constant/app_colors.dart';
import 'package:cropora/core/constant/app_constants.dart';
import 'package:cropora/core/services/language_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import 'core/routes/app_routes.dart';
import 'firebase_options.dart';
import 'presentation/screens/language_select_screen.dart';
import 'presentation/screens/navigations/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  if (kIsWeb) {
    await FirebaseAuth.instance.setPersistence(Persistence.LOCAL);
  }
  runApp(const CroporaApp());
}

class CroporaApp extends StatelessWidget {
  const CroporaApp({super.key, this.authStateChanges});

  final Stream<User?>? authStateChanges;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppLanguage>(
      valueListenable: LanguageService.instance.currentLanguage,
      builder: (context, language, _) {
        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          locale: language.locale,
          theme: ThemeData(
            primaryColor: AppColors.primaryAppColor,
            scaffoldBackgroundColor: const Color(0xFFF4F7F4),
            useMaterial3: true,
          ),
          home: _AuthGate(
            authStateChanges:
                authStateChanges ?? FirebaseAuth.instance.authStateChanges(),
          ),
          onGenerateRoute: AppRoutes.onGenerateRoute,
        );
      },
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate({required this.authStateChanges});

  final Stream<User?> authStateChanges;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Text(
                'Could not check sign-in status: ${snapshot.error}',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return snapshot.data == null
            ? const LanguageSelectScreen()
            : const HomeScreen();
      },
    );
  }
}
ஃ