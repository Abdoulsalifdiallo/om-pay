import { Injectable, inject } from '@angular/core';
import { StorageService } from '../services/storage.service';
import { User } from '../models/user.model';

/**
 * Donnée de démo. `MOCK_PIN` n'a rien de secret : c'est un code fictif utilisé
 * uniquement pour les besoins de cet examen, jamais un vrai mécanisme de sécurité.
 */
export const MOCK_PIN = '1234';

const STORAGE_KEY = 'user-balance';

const SEED_USER: User = {
  id: 'user-1',
  firstName: 'Birane',
  lastName: 'Baila Wane',
  phone: '777669595',
  countryCode: '+221',
  pinCode: MOCK_PIN,
  balance: 125430,
};

/**
 * REPOSITORY : abstrait l'accès aux données utilisateur. Implémentation locale
 * (mock, persistée via StorageService pour le solde) aujourd'hui, remplaçable
 * demain par un appel HTTP sans changer les consommateurs (AuthService, etc.).
 */
@Injectable({ providedIn: 'root' })
export class UserRepository {
  private readonly storage = inject(StorageService);
  private user: User = {
    ...SEED_USER,
    balance: this.storage.get<number>(STORAGE_KEY) ?? SEED_USER.balance,
  };

  getCurrentUser(): User {
    return { ...this.user };
  }

  updateBalance(newBalance: number): User {
    this.user = { ...this.user, balance: newBalance };
    this.storage.set(STORAGE_KEY, newBalance);
    return this.getCurrentUser();
  }
}
