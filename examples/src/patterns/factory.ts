import { Transaction, TransactionType } from "../domain/transaction";

/**
 * FACTORY
 *
 * Problème : créer une `Transaction` correctement labellisée dépend de son type
 * (Payer -> "Paiement marchand", Transférer -> "Transfert d'argent"). Sans usine
 * dédiée, cette logique de construction se disperserait dans chaque écran appelant.
 *
 * Équivalent réel :
 *  - Angular : `TransactionFactory` (src/app/core/wallet/transaction-factory.ts).
 *  - Flutter : `TransactionFactory` (lib/core/wallet/transaction_factory.dart).
 */
export class TransactionFactory {
  private static labels: Record<TransactionType, string> = {
    payment: "Paiement marchand",
    transfer: "Transfert d'argent",
  };

  static create(type: TransactionType, counterparty: string, amount: number): Transaction {
    return {
      id: crypto.randomUUID(),
      type,
      label: TransactionFactory.labels[type],
      counterparty,
      amount,
      createdAt: new Date().toISOString(),
    };
  }
}
