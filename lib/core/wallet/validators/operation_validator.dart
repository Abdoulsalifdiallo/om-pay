/// Stratégie de validation d'une opération (Payer ou Transférer).
/// Chaque implémentation applique ses propres règles métier et retourne
/// une clé i18n d'erreur, ou `null` si l'opération est valide.
abstract class OperationValidator {
  String? validate({
    required String counterparty,
    required double amount,
    required double balance,
    required String currentUserPhone,
  });
}
