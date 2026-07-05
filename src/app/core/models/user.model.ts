/** Utilisateur connecté (mock, pas de backend réel — voir SPEC.md §2 et §6). */
export interface User {
  id: string;
  firstName: string;
  lastName: string;
  phone: string;
  countryCode: string;
  /** Donnée de démo uniquement, jamais stockée en clair côté "production". */
  pinCode: string;
  balance: number;
}
