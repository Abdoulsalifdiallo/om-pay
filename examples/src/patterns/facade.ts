import { Transaction, TransactionType, User } from "../domain/transaction";
import { TransactionRepository } from "./repository";
import { TransactionFactory } from "./factory";
import { OperationValidator, ValidationResult } from "./strategy";
import { Observable } from "./observer";

/**
 * FACADE
 *
 * Problème : exécuter une opération (Payer/Transférer) implique de coordonner
 * plusieurs briques (validation via une Strategy, création via une Factory,
 * persistance via un Repository, notification via un Observable). Un écran ne
 * devrait pas orchestrer tout ça lui-même.
 *
 * `WalletFacade` expose une API minimale (`execute`, `history`, `balance`) qui
 * cache cette orchestration.
 *
 * Équivalent réel :
 *  - Angular : `WalletService` (src/app/core/wallet/wallet.service.ts).
 *  - Flutter : `WalletController` (lib/core/wallet/wallet_controller.dart).
 */
export class WalletFacade {
  readonly balance: Observable<number>;
  readonly history: Observable<Transaction[]>;

  constructor(
    private user: User,
    private repository: TransactionRepository,
    private validators: Record<TransactionType, OperationValidator>
  ) {
    this.balance = new Observable<number>(user.balance);
    this.history = new Observable<Transaction[]>(repository.findAll());
  }

  execute(type: TransactionType, counterparty: string, amount: number): ValidationResult {
    const result = this.validators[type].validate(counterparty, amount, this.balance.get());
    if (!result.valid) {
      return result;
    }

    const transaction = TransactionFactory.create(type, counterparty, amount);
    this.repository.save(transaction);

    this.balance.set(this.balance.get() - amount);
    this.history.set(this.repository.findAll());

    return { valid: true };
  }
}
