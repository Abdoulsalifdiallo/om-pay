import { Injectable, computed, inject, signal } from '@angular/core';
import { StorageService } from '../services/storage.service';
import { UserRepository } from '../data/user.repository';
import { User } from '../models/user.model';

const SESSION_KEY = 'session';
export const MAX_PIN_ATTEMPTS = 3;

/**
 * SINGLETON (providedIn: 'root') : source unique de vérité de la session et de
 * l'utilisateur courant. Toute l'app (guard, header, profil...) lit le même signal.
 */
@Injectable({ providedIn: 'root' })
export class AuthService {
  private readonly storage = inject(StorageService);
  private readonly userRepository = inject(UserRepository);

  private readonly currentUserSignal = signal<User | null>(
    this.storage.get<boolean>(SESSION_KEY) ? this.userRepository.getCurrentUser() : null,
  );
  /** Numéro saisi à l'écran de connexion, en attente de vérification du PIN. */
  private readonly pendingPhoneSignal = signal<string | null>(null);
  private readonly attemptsLeftSignal = signal(MAX_PIN_ATTEMPTS);

  readonly currentUser = this.currentUserSignal.asReadonly();
  readonly isAuthenticated = computed(() => this.currentUserSignal() !== null);
  readonly pendingPhone = this.pendingPhoneSignal.asReadonly();
  readonly attemptsLeft = this.attemptsLeftSignal.asReadonly();

  /** Simule l'envoi du SMS de vérification et mémorise le numéro pour l'étape PIN. */
  requestSmsCode(phone: string): void {
    this.pendingPhoneSignal.set(phone);
    this.attemptsLeftSignal.set(MAX_PIN_ATTEMPTS);
  }

  /** Vérifie le code PIN saisi contre le code mock de l'utilisateur. */
  verifyPin(pin: string): boolean {
    const user = this.userRepository.getCurrentUser();
    if (pin === user.pinCode) {
      this.currentUserSignal.set(user);
      this.storage.set(SESSION_KEY, true);
      this.pendingPhoneSignal.set(null);
      this.attemptsLeftSignal.set(MAX_PIN_ATTEMPTS);
      return true;
    }
    this.attemptsLeftSignal.update((n) => Math.max(0, n - 1));
    return false;
  }

  hasAttemptsLeft(): boolean {
    return this.attemptsLeftSignal() > 0;
  }

  /** Annule la vérification en cours (bouton "Fermer" de l'écran PIN). */
  cancelPendingLogin(): void {
    this.pendingPhoneSignal.set(null);
    this.attemptsLeftSignal.set(MAX_PIN_ATTEMPTS);
  }

  /** Recharge l'utilisateur courant depuis le repository (ex. après une opération). */
  refreshUser(): void {
    if (this.isAuthenticated()) {
      this.currentUserSignal.set(this.userRepository.getCurrentUser());
    }
  }

  logout(): void {
    this.currentUserSignal.set(null);
    this.pendingPhoneSignal.set(null);
    this.storage.remove(SESSION_KEY);
  }
}
