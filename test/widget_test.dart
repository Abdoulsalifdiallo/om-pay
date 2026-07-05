import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:om_pay/app.dart';
import 'package:om_pay/core/auth/auth_controller.dart';
import 'package:om_pay/core/data/transaction_repository.dart';
import 'package:om_pay/core/data/user_repository.dart';
import 'package:om_pay/core/i18n/locale_controller.dart';
import 'package:om_pay/core/services/storage_service.dart';
import 'package:om_pay/core/theme/theme_controller.dart';
import 'package:om_pay/core/wallet/wallet_controller.dart';

void main() {
  testWidgets('OM Pay affiche l\'écran de connexion au démarrage', (WidgetTester tester) async {
    final storageService = StorageService();
    final userRepository = UserRepository(storageService);
    final transactionRepository = TransactionRepository(storageService);
    final authController = AuthController(storageService, userRepository);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthController>.value(value: authController),
          ChangeNotifierProvider<ThemeController>(create: (_) => ThemeController(storageService)),
          ChangeNotifierProvider<LocaleController>(create: (_) => LocaleController(storageService)),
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
    await tester.pumpAndSettle();

    expect(find.text('OM Pay'), findsOneWidget);
    expect(find.text('Se connecter'), findsOneWidget);
  });
}
