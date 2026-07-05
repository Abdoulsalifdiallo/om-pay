import { Component, effect, input, output, signal } from '@angular/core';
import { toDataURL } from 'qrcode';

/** Modale générique affichant un QR code généré localement à partir d'une valeur texte. */
@Component({
  selector: 'app-qr-modal',
  templateUrl: './qr-modal.html',
  styleUrl: './qr-modal.scss',
})
export class QrModal {
  readonly value = input.required<string>();
  readonly title = input('');
  readonly subtitle = input('');
  readonly closeLabel = input('Fermer');

  readonly close = output<void>();

  protected readonly qrDataUrl = signal<string | null>(null);

  constructor() {
    effect(() => {
      const text = this.value();
      toDataURL(text, { margin: 1, width: 220, color: { dark: '#1a1a1e', light: '#ffffff' } })
        .then((url) => this.qrDataUrl.set(url))
        .catch(() => this.qrDataUrl.set(null));
    });
  }
}
