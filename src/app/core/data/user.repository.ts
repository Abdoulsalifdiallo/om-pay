import { Injectable } from '@angular/core';
import { User } from '../models/user.model';

/**
 * Donnée de démo. `MOCK_PIN` n'a rien de secret : c'est un code fictif utilisé
 * uniquement pour les besoins de cet examen, jamais un vrai mécanisme de sécurité.
 */
export const MOCK_PIN = '1234';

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
 * (mock, en mémoire) aujourd'hui, remplaçable demain par un appel HTTP sans
 * changer les consommateurs (AuthService, etc.).
 */
@Injectable({ providedIn: 'root' })
export class UserRepository {
  private user: User = { ...SEED_USER };

  getCurrentUser(): User {
    return { ...this.user };
  }

  updateBalance(newBalance: number): User {
    this.user = { ...this.user, balance: newBalance };
    return this.getCurrentUser();
  }
}
