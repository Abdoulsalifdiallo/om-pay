import { Component, computed, inject, signal } from '@angular/core';
import { RouterLink } from '@angular/router';
import { AuthService } from '../../core/auth/auth.service';
import { I18nService } from '../../core/services/i18n.service';
import { SettingsService } from '../../core/services/settings.service';
import { WalletService } from '../../core/wallet/wallet.service';
import { Transaction } from '../../core/models/transaction.model';
import { QrModal } from '../../shared/qr-modal/qr-modal';

type OperationTab = 'payment' | 'transfer';

/** Code marchand factice pré-rempli par la simulation de scan (SPEC.md §1.3). */
const SIMULATED_SCAN_MERCHANT_CODE = '48213';

type ToastType = 'success' | 'error' | 'info';
interface Toast {
  text: string;
  type: ToastType;
}

@Component({
  selector: 'app-home',
  imports: [RouterLink, QrModal],
  templateUrl: './home.html',
  styleUrl: './home.scss',
})
export class Home {
  private readonly auth = inject(AuthService);
  protected readonly i18n = inject(I18nService);
  protected readonly settings = inject(SettingsService);
  protected readonly wallet = inject(WalletService);

  protected readonly user = this.auth.currentUser;
  protected readonly activeTab = signal<OperationTab>('payment');
  protected readonly counterpartyInput = signal('');
  protected readonly amountInput = signal('');
  protected readonly formError = signal<string | null>(null);
  protected readonly toast = signal<Toast | null>(null);
  protected readonly showQrModal = signal(false);
  protected readonly showScanModal = signal(false);

  protected readonly fullPhone = computed(() => {
    const user = this.user();
    return user ? `${user.countryCode}${user.phone}` : '';
  });

  protected readonly counterpartyLabel = computed(() =>
    this.i18n.t(this.activeTab() === 'payment' ? 'home.merchantCode' : 'home.beneficiaryPhone'),
  );

  private toastTimer?: ReturnType<typeof setTimeout>;

  selectTab(tab: OperationTab): void {
    this.activeTab.set(tab);
    this.formError.set(null);
  }

  toggleBalanceVisibility(): void {
    this.wallet.toggleBalanceVisibility();
  }

  openQrModal(): void {
    this.showQrModal.set(true);
  }

  closeQrModal(): void {
    this.showQrModal.set(false);
  }

  openScanModal(): void {
    this.showScanModal.set(true);
  }

  closeScanModal(): void {
    this.showScanModal.set(false);
  }

  simulateScan(): void {
    this.activeTab.set('payment');
    this.counterpartyInput.set(SIMULATED_SCAN_MERCHANT_CODE);
    this.showScanModal.set(false);
    this.showToast(this.i18n.t('home.scanSimulated'), 'info');
  }

  openMaxIt(): void {
    this.showToast(this.i18n.t('home.maxitUnavailable'), 'info');
  }

  refreshHistory(): void {
    void this.wallet.refreshHistory();
  }

  submit(): void {
    this.formError.set(null);
    const amount = Number(this.amountInput());
    const counterparty = this.counterpartyInput().trim();

    const outcome =
      this.activeTab() === 'payment' ? this.wallet.pay(counterparty, amount) : this.wallet.transfer(counterparty, amount);

    if (!outcome.success) {
      this.formError.set(this.i18n.t(outcome.errorKey));
      return;
    }

    this.counterpartyInput.set('');
    this.amountInput.set('');
    this.showToast(
      this.i18n.t(this.activeTab() === 'payment' ? 'home.successPay' : 'home.successTransfer'),
      'success',
    );
  }

  transactionLabel(transaction: Transaction): string {
    return this.i18n.t(transaction.type === 'payment' ? 'home.paymentLabel' : 'home.transferLabel');
  }

  formatAmount(amount: number): string {
    return amount.toLocaleString('fr-FR');
  }

  formatDate(iso: string): string {
    const date = new Date(iso);
    const pad = (n: number) => n.toString().padStart(2, '0');
    return `${pad(date.getDate())}/${pad(date.getMonth() + 1)} ${pad(date.getHours())}:${pad(date.getMinutes())}`;
  }

  private showToast(text: string, type: ToastType): void {
    clearTimeout(this.toastTimer);
    this.toast.set({ text, type });
    this.toastTimer = setTimeout(() => this.toast.set(null), 2500);
  }
}
