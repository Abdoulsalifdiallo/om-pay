import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'core/auth/auth_controller.dart';
import 'core/data/transaction_repository.dart';
import 'core/data/user_repository.dart';
import 'core/i18n/locale_controller.dart';
import 'core/services/storage_service.dart';
import 'core/theme/theme_controller.dart';
import 'core/wallet/wallet_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final storageService = StorageService();
  final userRepository = UserRepository(storageService);
  final transactionRepository = TransactionRepository(storageService);
  final authController = AuthController(storageService, userRepository);
  final themeController = ThemeController(storageService)..load();
  final localeController = LocaleController(storageService)..load();

  runApp(
    MultiProvider(
      providers: [
        Provider<StorageService>.value(value: storageService),
        Provider<UserRepository>.value(value: userRepository),
        Provider<TransactionRepository>.value(value: transactionRepository),
        ChangeNotifierProvider<AuthController>.value(value: authController),
        ChangeNotifierProvider<ThemeController>.value(value: themeController),
        ChangeNotifierProvider<LocaleController>.value(value: localeController),
        ChangeNotifierProvider<WalletController>(
          create: (_) => WalletController(
            authController: authController,
            userRepository: userRepository,
            transactionRepository: transactionRepository,
            storageService: storageService,
          ),
        ),
      ],
      child: const OmPayApp(),
    ),
  );
}
