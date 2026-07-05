import { Injectable, inject } from '@angular/core';
import { StorageService } from '../services/storage.service';
import { Transaction } from '../models/transaction.model';

const STORAGE_KEY = 'transactions';

/** 3 transactions de départ : 2 transferts, 1 paiement (voir SPEC.md §2). */
function seedTransactions(): Transaction[] {
  const now = Date.now();
  const day = 24 * 60 * 60 * 1000;
  return [
    {
      id: 'txn-seed-1',
      type: 'transfer',
      counterparty: '776543210',
      amount: 15000,
      createdAt: new Date(now - 1 * day).toISOString(),
    },
    {
      id: 'txn-seed-2',
      type: 'payment',
      counterparty: '4521',
      amount: 5000,
      createdAt: new Date(now - 2 * day).toISOString(),
    },
    {
      id: 'txn-seed-3',
      type: 'transfer',
      counterparty: '781122334',
      amount: 25000,
      createdAt: new Date(now - 4 * day).toISOString(),
    },
  ];
}

/**
 * REPOSITORY : CRUD mock des transactions, persistées via StorageService.
 * Implémentation locale remplaçable par une API réelle sans impacter WalletService.
 */
@Injectable({ providedIn: 'root' })
export class TransactionRepository {
  private readonly storage = inject(StorageService);

  getAll(): Transaction[] {
    const stored = this.storage.get<Transaction[]>(STORAGE_KEY);
    if (stored === null) {
      const seeded = seedTransactions();
      this.storage.set(STORAGE_KEY, seeded);
      return seeded;
    }
    return stored;
  }

  add(transaction: Transaction): Transaction[] {
    const all = [transaction, ...this.getAll()];
    this.storage.set(STORAGE_KEY, all);
    return all;
  }
}
