import 'operation_validator.dart';

/// Règles de validation pour l'onglet "Payer" : code marchand de 4 à 8
/// chiffres et montant compris entre 0 (exclu) et le solde courant.
class PaymentValidator implements OperationValidator {
  static final RegExp _merchantCodePattern = RegExp(r'^[0-9]{4,8}$');

  @override
  String? validate({
    required String counterparty,
    required double amount,
    required double balance,
    required String currentUserPhone,
  }) {
    if (!_merchantCodePattern.hasMatch(counterparty)) {
      return 'error_merchant_code';
    }
    if (amount <= 0) {
      return 'error_amount';
    }
    if (amount > balance) {
      return 'error_amount_exceeds';
    }
    return null;
  }
}
