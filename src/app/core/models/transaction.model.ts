export type TransactionType = 'transfer' | 'payment';

export interface Transaction {
  id: string;
  type: TransactionType;
  /** Numéro du bénéficiaire (transfert) ou code marchand (paiement). */
  counterparty: string;
  /** Toujours positif, affiché en débit dans l'UI. */
  amount: number;
  /** Date ISO 8601. */
  createdAt: string;
}
