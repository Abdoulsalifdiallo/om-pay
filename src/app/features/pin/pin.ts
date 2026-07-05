import { Component, OnInit, computed, inject, signal } from '@angular/core';
import { Router } from '@angular/router';
import { Keypad } from '../../shared/keypad/keypad';
import { AuthService } from '../../core/auth/auth.service';
import { I18nService } from '../../core/services/i18n.service';

const PIN_LENGTH = 4;
const FORCED_LOGOUT_DELAY_MS = 1200;

/** Fisher-Yates : garantit un mélange uniforme des 10 chiffres à chaque affichage. */
function shuffledDigits(): number[] {
  const digits = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9];
  for (let i = digits.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1));
    [digits[i], digits[j]] = [digits[j], digits[i]];
  }
  return digits;
}

@Component({
  selector: 'app-pin',
  imports: [Keypad],
  templateUrl: './pin.html',
  styleUrl: './pin.scss',
})
export class Pin implements OnInit {
  private readonly router = inject(Router);
  private readonly auth = inject(AuthService);
  protected readonly i18n = inject(I18nService);

  protected readonly digits = signal<number[]>(shuffledDigits());
  protected readonly enteredDigits = signal<number[]>([]);
  protected readonly errorMessage = signal<string | null>(null);
  protected readonly isLocked = signal(false);

  protected readonly indicators = computed(() =>
    Array.from({ length: PIN_LENGTH }, (_, i) => i < this.enteredDigits().length),
  );
  protected readonly canConfirm = computed(() => this.enteredDigits().length === PIN_LENGTH);

  ngOnInit(): void {
    if (!this.auth.pendingPhone()) {
      this.router.navigateByUrl('/login');
    }
  }

  pressDigit(digit: number): void {
    if (this.isLocked() || this.enteredDigits().length >= PIN_LENGTH) {
      return;
    }
    this.errorMessage.set(null);
    this.enteredDigits.update((digits) => [...digits, digit]);
  }

  backspace(): void {
    if (this.isLocked()) {
      return;
    }
    this.enteredDigits.update((digits) => digits.slice(0, -1));
  }

  confirm(): void {
    if (this.isLocked() || !this.canConfirm()) {
      return;
    }

    const pin = this.enteredDigits().join('');
    if (this.auth.verifyPin(pin)) {
      this.router.navigateByUrl('/home');
      return;
    }

    this.enteredDigits.set([]);
    this.digits.set(shuffledDigits());

    if (this.auth.hasAttemptsLeft()) {
      this.errorMessage.set(
        `${this.i18n.t('pin.errorWrong')} — ${this.i18n.t('pin.attemptsLeft', { count: this.auth.attemptsLeft() })}`,
      );
      return;
    }

    this.isLocked.set(true);
    this.errorMessage.set(this.i18n.t('pin.tooManyAttempts'));
    setTimeout(() => {
      this.auth.cancelPendingLogin();
      this.router.navigateByUrl('/login');
    }, FORCED_LOGOUT_DELAY_MS);
  }

  close(): void {
    this.auth.cancelPendingLogin();
    this.router.navigateByUrl('/login');
  }
}
