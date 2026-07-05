import { Component, input, model } from '@angular/core';

interface CountryOption {
  code: string;
  flag: string;
  label: string;
}

/** Liste fixe des indicatifs proposés (SPEC.md §1.1). Seul le Sénégal a un format validé. */
const COUNTRIES: CountryOption[] = [
  { code: '+221', flag: '🇸🇳', label: 'Sénégal' },
  { code: '+225', flag: '🇨🇮', label: "Côte d'Ivoire" },
  { code: '+223', flag: '🇲🇱', label: 'Mali' },
];

@Component({
  selector: 'app-phone-input',
  templateUrl: './phone-input.html',
  styleUrl: './phone-input.scss',
})
export class PhoneInput {
  readonly placeholder = input('Numéro de téléphone');

  readonly countryCode = model('+221');
  readonly phone = model('');

  readonly countries = COUNTRIES;

  onCodeChange(event: Event): void {
    this.countryCode.set((event.target as HTMLSelectElement).value);
  }

  onPhoneChange(event: Event): void {
    const digitsOnly = (event.target as HTMLInputElement).value.replace(/\D/g, '');
    this.phone.set(digitsOnly);
  }
}
