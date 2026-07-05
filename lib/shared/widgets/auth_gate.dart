import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/auth/auth_controller.dart';
import '../../features/home/home_screen.dart';
import '../../features/login/login_screen.dart';

/// Racine de la navigation : observe [AuthController] (pattern Observer) et
/// choisit l'écran affiché en conséquence, sans dépendre d'une route nommée.
/// Les écrans internes (PIN, profil) sont eux poussés via des routes nommées
/// définies dans [MaterialApp.routes].
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthController>().bootstrap();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    if (!auth.isReady) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return auth.isAuthenticated ? const HomeScreen() : const LoginScreen();
  }
}
