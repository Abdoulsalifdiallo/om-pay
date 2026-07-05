export type TransactionType = "payment" | "transfer";

export interface Transaction {
  id: string;
  type: TransactionType;
  label: string;
  counterparty: string;
  amount: number;
  createdAt: string;
}

export interface User {
  id: string;
  firstName: string;
  lastName: string;
  phone: string;
  pinCode: string;
  balance: number;
}
