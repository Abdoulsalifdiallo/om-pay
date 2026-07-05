import 'operation_validator.dart';

/// Règles de validation pour l'onglet "Transférer" : numéro sénégalais
/// (9 chiffres commençant par 7), différent du numéro de l'utilisateur
/// connecté, et montant compris entre 0 (exclu) et le solde courant.
class TransferValidator implements OperationValidator {
  static final RegExp _phonePattern = RegExp(r'^7[0-9]{8}$');

  @override
  String? validate({
    required String counterparty,
    required double amount,
    required double balance,
    required String currentUserPhone,
  }) {
    if (!_phonePattern.hasMatch(counterparty)) {
      return 'error_beneficiary';
    }
    if (counterparty == currentUserPhone) {
      return 'error_beneficiary_self';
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
