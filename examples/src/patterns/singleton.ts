import { User } from "../domain/transaction";

/**
 * SINGLETON
 *
 * Problème : l'état de session (utilisateur connecté) doit être unique et partagé
 * par tout l'écran de l'application — deux instances divergentes mèneraient à des
 * incohérences (ex. un écran croit l'utilisateur connecté, un autre non).
 *
 * Équivalent réel :
 *  - Angular : `AuthService` avec `providedIn: 'root'` (Angular DI garantit une seule
 *    instance pour toute l'application).
 *  - Flutter : `AuthController` instancié une seule fois et fourni à la racine de
 *    l'arbre de widgets via `Provider` (`ChangeNotifierProvider`).
 */
export class SessionManager {
  private static instance: SessionManager;
  private currentUser: User | null = null;

  private constructor() {}

  static getInstance(): SessionManager {
    if (!SessionManager.instance) {
      SessionManager.instance = new SessionManager();
    }
    return SessionManager.instance;
  }

  login(user: User): void {
    this.currentUser = user;
  }

  logout(): void {
    this.currentUser = null;
  }

  getCurrentUser(): User | null {
    return this.currentUser;
  }

  isAuthenticated(): boolean {
    return this.currentUser !== null;
  }
}
