import { Injectable } from '@angular/core';
import { Transaction, TransactionType } from '../models/transaction.model';

/** FACTORY : construit une Transaction correctement typée/labellisée. */
@Injectable({ providedIn: 'root' })
export class TransactionFactory {
  create(type: TransactionType, counterparty: string, amount: number): Transaction {
    return {
      id: `txn-${Date.now()}-${Math.random().toString(36).slice(2, 8)}`,
      type,
      counterparty,
      amount,
      createdAt: new Date().toISOString(),
    };
  }
}
