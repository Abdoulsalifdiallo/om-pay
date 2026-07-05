import 'package:flutter/foundation.dart';

import '../auth/auth_controller.dart';
import '../data/transaction_repository.dart';
import '../data/user_repository.dart';
import '../models/transaction.dart';
import '../services/storage_service.dart';
import 'transaction_factory.dart';
import 'validators/operation_validator.dart';
import 'validators/payment_validator.dart';
import 'validators/transfer_validator.dart';

/// Façade exposant une API simple (`pay`, `transfer`, `refreshHistory`,
/// `toggleBalanceVisibility`) à l'écran d'accueil, masquant l'orchestration
/// entre validateurs (Strategy), fabrique de transaction (Factory) et
/// dépôts de données (Repository). Notifie ses observateurs (Observer) à
/// chaque changement d'état pertinent pour l'UI.
// Les paramètres nommés `userRepository`/`transactionRepository` ne sont pas
// convertis en "initializing formals" (`this._userRepository`) : le nom d'un
// formal serait alors préfixé par `_`, ce qui le rendrait impossible à
// utiliser comme argument nommé depuis main.dart (autre bibliothèque).
class WalletController extends ChangeNotifier {
  WalletController({
    required AuthController authController,
    required UserRepository userRepository,
    required TransactionRepository transactionRepository,
    required StorageService storageService,
  })  : _auth = authController,
        // ignore: prefer_initializing_formals
        _userRepository = userRepository,
        // ignore: prefer_initializing_formals
        _transactionRepository = transactionRepository,
        _storage = storageService;

  final AuthController _auth;
  final UserRepository _userRepository;
  final TransactionRepository _transactionRepository;
  final StorageService _storage;

  final OperationValidator _paymentValidator = PaymentValidator();
  final OperationValidator _transferValidator = TransferValidator();

  List<Transaction> _history = [];
  bool _isBalanceVisible = false;
  bool _isLoadingHistory = false;
  bool _isScannerEnabled = false;

  List<Transaction> get history => List.unmodifiable(_history);
  bool get isBalanceVisible => _isBalanceVisible;
  bool get isLoadingHistory => _isLoadingHistory;
  bool get isScannerEnabled => _isScannerEnabled;
  double get balance => _auth.currentUser?.balance ?? 0;

  Future<void> init() async {
    _isScannerEnabled = await _storage.readScannerEnabled();
    await refreshHistory(delay: Duration.zero);
  }

  void toggleBalanceVisibility() {
    _isBalanceVisible = !_isBalanceVisible;
    notifyListeners();
  }

  Future<void> setScannerEnabled(bool value) async {
    _isScannerEnabled = value;
    notifyListeners();
    await _storage.writeScannerEnabled(value);
  }

  Future<void> refreshHistory({Duration delay = const Duration(milliseconds: 500)}) async {
    _isLoadingHistory = true;
    notifyListeners();
    if (delay > Duration.zero) {
      await Future.delayed(delay);
    }
    final all = await _transactionRepository.getAll();
    all.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    _history = all;
    _isLoadingHistory = false;
    notifyListeners();
  }

  /// Retourne `null` en cas de succès, ou une clé i18n décrivant l'erreur.
  Future<String?> pay({required String merchantCode, required String rawAmount}) {
    return _executeOperation(
      type: TransactionType.payment,
      counterparty: merchantCode,
      rawAmount: rawAmount,
      validator: _paymentValidator,
    );
  }

  Future<String?> transfer({required String beneficiaryPhone, required String rawAmount}) {
    return _executeOperation(
      type: TransactionType.transfer,
      counterparty: beneficiaryPhone,
      rawAmount: rawAmount,
      validator: _transferValidator,
    );
  }

  Future<String?> _executeOperation({
    required TransactionType type,
    required String counterparty,
    required String rawAmount,
    required OperationValidator validator,
  }) async {
    final user = _auth.currentUser;
    if (user == null) return 'error_amount';

    final amount = double.tryParse(rawAmount.trim().replaceAll(',', '.')) ?? -1;
    final error = validator.validate(
      counterparty: counterparty,
      amount: amount,
      balance: user.balance,
      currentUserPhone: user.phone,
    );
    if (error != null) return error;

    final transaction = TransactionFactory.create(
      type: type,
      counterparty: counterparty,
      amount: amount,
    );
    await _transactionRepository.add(transaction);

    final updatedUser = user.copyWith(balance: user.balance - amount);
    await _userRepository.updateBalance(updatedUser.balance);
    _auth.updateUser(updatedUser);

    await refreshHistory(delay: Duration.zero);
    return null;
  }
}
