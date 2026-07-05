import { Transaction } from "../domain/transaction";

/**
 * REPOSITORY
 *
 * Problème : les écrans ne doivent pas savoir *où* et *comment* les transactions sont
 * stockées (mémoire, localStorage, SharedPreferences, ou un jour une vraie API REST).
 * On isole l'accès aux données derrière une interface stable.
 *
 * Équivalent réel :
 *  - Angular : `TransactionRepository` (src/app/core/data/transaction.repository.ts),
 *    implémentation locale qui persiste via `StorageService` (localStorage).
 *  - Flutter : `TransactionRepository` (lib/core/data/transaction_repository.dart),
 *    implémentation locale qui persiste via `StorageService` (SharedPreferences).
 *
 * Remplacer le stockage local par un vrai backend ne demanderait de modifier QUE
 * l'implémentation ci-dessous, aucun code appelant.
 */
export interface TransactionRepository {
  findAll(): Transaction[];
  save(transaction: Transaction): void;
}

export class InMemoryTransactionRepository implements TransactionRepository {
  private transactions: Transaction[] = [];

  constructor(seed: Transaction[] = []) {
    this.transactions = [...seed];
  }

  findAll(): Transaction[] {
    return [...this.transactions].sort(
      (a, b) => new Date(b.createdAt).getTime() - new Date(a.createdAt).getTime()
    );
  }

  save(transaction: Transaction): void {
    this.transactions.push(transaction);
  }
}
