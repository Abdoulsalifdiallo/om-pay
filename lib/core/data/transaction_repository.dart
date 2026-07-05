import '../models/transaction.dart';
import '../services/storage_service.dart';

/// CRUD mock des transactions, persistées via [StorageService].
/// Remplaçable par un accès API réel sans impacter [WalletController].
class TransactionRepository {
  TransactionRepository(this._storage);

  final StorageService _storage;

  List<Transaction> _seedTransactions() {
    final now = DateTime.now();
    return [
      Transaction(
        id: 't-1',
        type: TransactionType.transfer,
        counterparty: '776543210',
        amount: 15000,
        createdAt: now.subtract(const Duration(days: 1, hours: 3)),
      ),
      Transaction(
        id: 't-2',
        type: TransactionType.payment,
        counterparty: '2233',
        amount: 8500,
        createdAt: now.subtract(const Duration(days: 2, hours: 6)),
      ),
      Transaction(
        id: 't-3',
        type: TransactionType.transfer,
        counterparty: '778889900',
        amount: 25000,
        createdAt: now.subtract(const Duration(days: 4, hours: 1)),
      ),
    ];
  }

  Future<List<Transaction>> getAll() async {
    final stored = await _storage.readTransactions();
    if (stored == null) {
      final seed = _seedTransactions();
      await _persist(seed);
      return seed;
    }
    return stored.map(Transaction.fromJson).toList();
  }

  Future<void> add(Transaction transaction) async {
    final current = await getAll();
    final updated = [transaction, ...current];
    await _persist(updated);
  }

  Future<void> _persist(List<Transaction> transactions) async {
    await _storage.writeTransactions(transactions.map((t) => t.toJson()).toList());
  }
}
