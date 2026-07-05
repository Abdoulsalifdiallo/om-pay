/**
 * OBSERVER
 *
 * Problème : quand le solde ou l'historique changent, tous les écrans qui les
 * affichent doivent se mettre à jour automatiquement, sans que le code métier
 * connaisse l'existence de ces écrans.
 *
 * Ici, une implémentation minimale et indépendante de tout framework, pour prouver
 * la compréhension du pattern lui-même. Dans les applications réelles, ce rôle est
 * tenu par le mécanisme réactif natif de chaque framework :
 *  - Angular : les `Signals` (`signal`, `computed`, `effect`) exposés en lecture
 *    seule par `WalletService` (src/app/core/wallet/wallet.service.ts).
 *  - Flutter : `ChangeNotifier` + `Consumer`/`context.watch` via `Provider`
 *    (lib/core/wallet/wallet_controller.dart).
 */
export type Listener<T> = (value: T) => void;

export class Observable<T> {
  private listeners: Listener<T>[] = [];

  constructor(private value: T) {}

  get(): T {
    return this.value;
  }

  subscribe(listener: Listener<T>): () => void {
    this.listeners.push(listener);
    listener(this.value);
    return () => {
      this.listeners = this.listeners.filter((l) => l !== listener);
    };
  }

  set(value: T): void {
    this.value = value;
    this.listeners.forEach((listener) => listener(value));
  }
}
