import '../models/transaction.dart';

/// Construit une [Transaction] correctement typée et identifiée, selon
/// qu'il s'agit d'un paiement marchand ou d'un transfert d'argent.
class TransactionFactory {
  static Transaction create({
    required TransactionType type,
    required String counterparty,
    required double amount,
  }) {
    return Transaction(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      type: type,
      counterparty: counterparty,
      amount: amount,
      createdAt: DateTime.now(),
    );
  }
}
