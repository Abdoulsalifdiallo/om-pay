import { Injectable, inject, signal } from '@angular/core';
import { StorageService } from './storage.service';

export type Lang = 'fr' | 'en';

const STORAGE_KEY = 'lang';

/** Dictionnaire i18n minimal FR/EN — pas de librairie externe, juste une table de clés. */
const DICTIONARY = {
  fr: {
    'login.welcome': 'Bienvenue sur OM Pay !',
    'login.subtitle': 'Connectez-vous avec votre numéro de téléphone',
    'login.phonePlaceholder': 'Numéro de téléphone',
    'login.submit': 'Se connecter',
    'login.smsSent': 'Code envoyé par SMS',
    'login.errorPhone': 'Numéro sénégalais invalide (9 chiffres commençant par 7)',
    'login.errorCountryUnsupported': 'Cet indicatif n’est pas encore pris en charge dans cette démo (Sénégal +221 uniquement)',
    'login.slide1.title': 'Transférer de l’argent',
    'login.slide1.desc': 'Envoyez de l’argent à vos proches en toute simplicité.',
    'login.slide2.title': 'Payer vos factures',
    'login.slide2.desc': 'Réglez eau, électricité et plus, sans vous déplacer.',
    'login.slide3.title': 'Payer un marchand',
    'login.slide3.desc': 'Scannez ou saisissez un code marchand pour payer.',
    'login.footer': '© {{year}} OM Pay — Projet pédagogique',
    'pin.title': 'SMS d’authentification vérifié !',
    'pin.subtitle': 'Veuillez saisir votre code secret Orange Money !',
    'pin.close': 'Fermer',
    'pin.errorWrong': 'Code secret incorrect',
    'pin.attemptsLeft': 'Tentative(s) restante(s) : {{count}}',
    'pin.tooManyAttempts': 'Trop de tentatives, veuillez vous reconnecter',
    'home.hello': 'Bonjour {{name}}',
    'home.pay': 'Payer',
    'home.transfer': 'Transférer',
    'home.merchantCode': 'Code marchand',
    'home.beneficiaryPhone': 'Numéro du bénéficiaire',
    'home.amount': 'Montant',
    'home.validate': 'Valider',
    'home.balanceHidden': '••••••• FCFA',
    'home.maxit': 'Pour toute autre opération → Accéder à Max it',
    'home.maxitUnavailable': 'Fonctionnalité non disponible dans cette démo',
    'home.history': 'Historique',
    'home.historyEmpty': 'Aucune transaction pour le moment',
    'home.transferLabel': 'Transfert d’argent',
    'home.paymentLabel': 'Paiement marchand',
    'home.scan': 'Scanner',
    'home.scanSimulated': 'Code marchand simulé récupéré depuis le scan',
    'home.qrTitle': 'Mon QR code',
    'home.qrSubtitle': 'Faites scanner ce code pour recevoir un paiement',
    'home.successPay': 'Paiement effectué avec succès',
    'home.successTransfer': 'Transfert effectué avec succès',
    'home.errorAmount': 'Montant invalide ou supérieur au solde',
    'home.errorMerchant': 'Code marchand invalide (4 à 8 chiffres)',
    'home.errorBeneficiary': 'Numéro de bénéficiaire invalide',
    'home.errorSelf': 'Vous ne pouvez pas vous transférer de l’argent à vous-même',
    'profile.dark': 'Sombre',
    'profile.scanner': 'Scanner',
    'profile.language': 'Français',
    'profile.logout': 'Se déconnecter',
    'profile.logoutConfirm': 'Voulez-vous vraiment vous déconnecter ?',
    'profile.version': 'OM PAY Version — 1.0.0',
    'common.cancel': 'Annuler',
    'common.confirm': 'Confirmer',
    'common.close': 'Fermer',
    'common.refresh': 'Actualiser',
  },
  en: {
    'login.welcome': 'Welcome to OM Pay!',
    'login.subtitle': 'Sign in with your phone number',
    'login.phonePlaceholder': 'Phone number',
    'login.submit': 'Sign in',
    'login.smsSent': 'Code sent by SMS',
    'login.errorPhone': 'Invalid Senegalese number (9 digits starting with 7)',
    'login.errorCountryUnsupported': 'This country code is not supported yet in this demo (Senegal +221 only)',
    'login.slide1.title': 'Send money',
    'login.slide1.desc': 'Send money to your relatives with ease.',
    'login.slide2.title': 'Pay your bills',
    'login.slide2.desc': 'Pay water, electricity and more without moving.',
    'login.slide3.title': 'Pay a merchant',
    'login.slide3.desc': 'Scan or enter a merchant code to pay.',
    'login.footer': '© {{year}} OM Pay — Academic project',
    'pin.title': 'Authentication SMS verified!',
    'pin.subtitle': 'Please enter your Orange Money secret code!',
    'pin.close': 'Close',
    'pin.errorWrong': 'Wrong secret code',
    'pin.attemptsLeft': 'Attempt(s) left: {{count}}',
    'pin.tooManyAttempts': 'Too many attempts, please sign in again',
    'home.hello': 'Hello {{name}}',
    'home.pay': 'Pay',
    'home.transfer': 'Transfer',
    'home.merchantCode': 'Merchant code',
    'home.beneficiaryPhone': 'Beneficiary number',
    'home.amount': 'Amount',
    'home.validate': 'Confirm',
    'home.balanceHidden': '••••••• FCFA',
    'home.maxit': 'For any other operation → Go to Max it',
    'home.maxitUnavailable': 'Feature not available in this demo',
    'home.history': 'History',
    'home.historyEmpty': 'No transaction yet',
    'home.transferLabel': 'Money transfer',
    'home.paymentLabel': 'Merchant payment',
    'home.scan': 'Scanner',
    'home.scanSimulated': 'Merchant code retrieved from simulated scan',
    'home.qrTitle': 'My QR code',
    'home.qrSubtitle': 'Have this code scanned to receive a payment',
    'home.successPay': 'Payment successful',
    'home.successTransfer': 'Transfer successful',
    'home.errorAmount': 'Invalid amount or higher than balance',
    'home.errorMerchant': 'Invalid merchant code (4 to 8 digits)',
    'home.errorBeneficiary': 'Invalid beneficiary number',
    'home.errorSelf': 'You cannot transfer money to yourself',
    'profile.dark': 'Dark',
    'profile.scanner': 'Scanner',
    'profile.language': 'English',
    'profile.logout': 'Log out',
    'profile.logoutConfirm': 'Do you really want to log out?',
    'profile.version': 'OM PAY Version — 1.0.0',
    'common.cancel': 'Cancel',
    'common.confirm': 'Confirm',
    'common.close': 'Close',
    'common.refresh': 'Refresh',
  },
} as const;

export type TranslationKey = keyof (typeof DICTIONARY)['fr'];

const STORAGE_TARGET = STORAGE_KEY;

@Injectable({ providedIn: 'root' })
export class I18nService {
  private readonly storage = inject(StorageService);

  readonly lang = signal<Lang>(this.storage.get<Lang>(STORAGE_TARGET) ?? 'fr');

  setLang(lang: Lang): void {
    this.lang.set(lang);
    this.storage.set(STORAGE_TARGET, lang);
  }

  /** Traduit une clé, avec interpolation optionnelle de type `{{param}}`. */
  t(key: TranslationKey, params?: Record<string, string | number>): string {
    const template = DICTIONARY[this.lang()][key] ?? key;
    if (!params) {
      return template;
    }
    return Object.entries(params).reduce(
      (text, [name, value]) => text.replace(`{{${name}}}`, String(value)),
      template as string,
    );
  }
}
