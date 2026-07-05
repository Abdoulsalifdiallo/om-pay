import { Injectable, computed, inject, signal } from '@angular/core';
import { AuthService } from '../auth/auth.service';
import { UserRepository } from '../data/user.repository';
import { TransactionRepository } from '../data/transaction.repository';
import { Transaction } from '../models/transaction.model';
import { TransactionFactory } from './transaction-factory';
import { PaymentValidator } from './validators/payment-validator';
import { TransferValidator } from './validators/transfer-validator';
import { OperationValidator } from './validators/operation-validator';
import { TranslationKey } from '../services/i18n.service';

export type OperationOutcome = { success: true } | { success: false; errorKey: TranslationKey };

/** Délai simulé (ms) pour le rafraîchissement de l'historique. */
const REFRESH_DELAY_MS = 500;

/**
 * FACADE : point d'entrée unique pour l'écran d'accueil. Masque l'orchestration
 * interne (repositories, factory, stratégies de validation) derrière une API
 * simple : pay(), transfer(), refreshHistory(), toggleBalanceVisibility().
 * Expose des signals en lecture seule (OBSERVER via Angular Signals).
 */
@Injectable({ providedIn: 'root' })
export class WalletService {
  private readonly auth = inject(AuthService);
  private readonly userRepository = inject(UserRepository);
  private readonly transactionRepository = inject(TransactionRepository);
  private readonly transactionFactory = inject(TransactionFactory);
  private readonly paymentValidator = inject(PaymentValidator);
  private readonly transferValidator = inject(TransferValidator);

  private readonly historySignal = signal<Transaction[]>(this.sortedHistory());
  /** Non persisté : masqué à chaque (re)lancement, par choix de confidentialité. */
  private readonly balanceVisibleSignal = signal(false);
  private readonly refreshingSignal = signal(false);

  readonly balance = computed(() => this.auth.currentUser()?.balance ?? 0);
  readonly history = this.historySignal.asReadonly();
  readonly isBalanceVisible = this.balanceVisibleSignal.asReadonly();
  readonly isRefreshing = this.refreshingSignal.asReadonly();

  toggleBalanceVisibility(): void {
    this.balanceVisibleSignal.update((visible) => !visible);
  }

  pay(merchantCode: string, amount: number): OperationOutcome {
    return this.executeOperation('payment', this.paymentValidator, merchantCode, amount);
  }

  transfer(beneficiaryPhone: string, amount: number): OperationOutcome {
    return this.executeOperation('transfer', this.transferValidator, beneficiaryPhone, amount);
  }

  async refreshHistory(): Promise<void> {
    this.refreshingSignal.set(true);
    await new Promise((resolve) => setTimeout(resolve, REFRESH_DELAY_MS));
    this.historySignal.set(this.sortedHistory());
    this.refreshingSignal.set(false);
  }

  private executeOperation(
    type: 'payment' | 'transfer',
    validator: OperationValidator,
    counterparty: string,
    amount: number,
  ): OperationOutcome {
    const userPhone = this.auth.currentUser()?.phone ?? '';
    const result = validator.validate(counterparty, amount, this.balance(), userPhone);
    if (!result.valid) {
      return { success: false, errorKey: result.errorKey };
    }

    this.userRepository.updateBalance(this.balance() - amount);
    this.auth.refreshUser();

    const transaction = this.transactionFactory.create(type, counterparty, amount);
    const updated = this.transactionRepository.add(transaction);
    this.historySignal.set(this.sortByDateDesc(updated));

    return { success: true };
  }

  private sortedHistory(): Transaction[] {
    return this.sortByDateDesc(this.transactionRepository.getAll());
  }

  private sortByDateDesc(transactions: Transaction[]): Transaction[] {
    return [...transactions].sort(
      (a, b) => new Date(b.createdAt).getTime() - new Date(a.createdAt).getTime(),
    );
  }
}
