import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/auth/auth_controller.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';
import 'features/pin/pin_screen.dart';
import 'features/profile/profile_screen.dart';
import 'shared/widgets/auth_gate.dart';

class OmPayApp extends StatelessWidget {
  const OmPayApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<ThemeController>().mode;
    return MaterialApp(
      title: 'OM Pay',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      home: const AuthGate(),
      routes: {
        '/pin': (_) => const PinScreen(),
      },
      // '/profile' n'est pas dans `routes` : une route statique ne peut pas
      // vérifier l'authentification avant d'afficher l'écran. `onGenerateRoute`
      // s'exécute à chaque navigation et peut rediriger vers AuthGate si la
      // session n'est pas active (protection équivalente à authGuard côté Angular).
      onGenerateRoute: (settings) {
        if (settings.name == '/profile') {
          return MaterialPageRoute(
            settings: settings,
            builder: (context) {
              final isAuthenticated = context.read<AuthController>().isAuthenticated;
              return isAuthenticated ? const ProfileScreen() : const AuthGate();
            },
          );
        }
        return null;
      },
    );
  }
}
