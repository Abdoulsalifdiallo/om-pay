import 'package:flutter/material.dart';

import '../services/storage_service.dart';

enum AppLanguage { fr, en }

/// Dictionnaire i18n minimal : bascule effective des libellés de
/// l'interface entre français et anglais, persistée localement.
class LocaleController extends ChangeNotifier {
  LocaleController(this._storage);

  final StorageService _storage;

  AppLanguage _language = AppLanguage.fr;
  AppLanguage get language => _language;
  bool get isFrench => _language == AppLanguage.fr;

  static const Map<String, String> _fr = {
    'welcome': 'Bienvenue sur OM Pay !',
    'welcome_subtitle': 'Connectez-vous avec votre numéro de téléphone',
    'login_button': 'Se connecter',
    'phone_hint': 'Numéro de téléphone',
    'sms_sent': 'Code envoyé par SMS',
    'slide1_title': 'Transférer de l\'argent',
    'slide1_desc': 'Envoyez de l\'argent à vos proches en toute simplicité',
    'slide2_title': 'Payer vos factures',
    'slide2_desc': 'Réglez vos factures d\'eau, d\'électricité et plus encore',
    'slide3_title': 'Payer un marchand',
    'slide3_desc': 'Payez chez vos commerçants partenaires en un instant',
    'pin_title': 'SMS d\'authentification vérifié !',
    'pin_subtitle': 'Veuillez saisir votre code secret Orange Money !',
    'close': 'Fermer',
    'pin_error': 'Code secret incorrect',
    'pin_locked': 'Trop de tentatives, veuillez réessayer',
    'hello': 'Bonjour',
    'balance_hidden': '••••••• FCFA',
    'pay': 'Payer',
    'transfer': 'Transférer',
    'merchant_code': 'Code marchand',
    'beneficiary_number': 'Numéro du bénéficiaire',
    'amount': 'Montant',
    'validate': 'Valider',
    'max_it_banner': 'Pour toute autre opération → Accéder à Max it',
    'max_it_message': 'Fonctionnalité non disponible dans cette démo',
    'history': 'Historique',
    'history_empty': 'Aucune transaction pour le moment',
    'transfer_label': 'Transfert d\'argent',
    'payment_label': 'Paiement marchand',
    'scan_dialog_title': 'Scanner un QR code',
    'scan_dialog_message': 'Simulation de scan : code marchand pré-rempli',
    'scan_dialog_action': 'Simuler le scan',
    'qr_dialog_title': 'Mon QR code',
    'success_operation': 'Opération effectuée avec succès',
    'error_amount': 'Montant invalide',
    'error_amount_exceeds': 'Montant supérieur au solde',
    'error_merchant_code': 'Code marchand invalide (4 à 8 chiffres)',
    'error_beneficiary': 'Numéro bénéficiaire invalide',
    'error_beneficiary_self': 'Le bénéficiaire ne peut pas être vous-même',
    'profile_title': 'Profil',
    'dark_mode': 'Sombre',
    'scanner_setting': 'Scanner',
    'language_setting': 'Français',
    'logout': 'Se déconnecter',
    'logout_confirm_title': 'Déconnexion',
    'logout_confirm_message': 'Voulez-vous vraiment vous déconnecter ?',
    'cancel': 'Annuler',
    'confirm': 'Confirmer',
    'app_version': 'OM PAY Version — 1.0.0',
    'country_senegal': 'Sénégal',
    'country_ivory_coast': 'Côte d\'Ivoire',
    'country_mali': 'Mali',
    'error_phone': 'Numéro invalide (9 chiffres commençant par 7)',
    'error_country_unsupported':
        'Cet indicatif n\'est pas encore pris en charge dans cette démo (Sénégal +221 uniquement)',
  };

  static const Map<String, String> _en = {
    'welcome': 'Welcome to OM Pay!',
    'welcome_subtitle': 'Sign in with your phone number',
    'login_button': 'Sign in',
    'phone_hint': 'Phone number',
    'sms_sent': 'Code sent by SMS',
    'slide1_title': 'Transfer money',
    'slide1_desc': 'Send money to your relatives with ease',
    'slide2_title': 'Pay your bills',
    'slide2_desc': 'Pay your water, electricity bills and more',
    'slide3_title': 'Pay a merchant',
    'slide3_desc': 'Pay at partner merchants instantly',
    'pin_title': 'Authentication SMS verified!',
    'pin_subtitle': 'Please enter your Orange Money secret code!',
    'close': 'Close',
    'pin_error': 'Incorrect secret code',
    'pin_locked': 'Too many attempts, please try again',
    'hello': 'Hello',
    'balance_hidden': '••••••• FCFA',
    'pay': 'Pay',
    'transfer': 'Transfer',
    'merchant_code': 'Merchant code',
    'beneficiary_number': 'Beneficiary number',
    'amount': 'Amount',
    'validate': 'Validate',
    'max_it_banner': 'For any other operation → Go to Max it',
    'max_it_message': 'Feature not available in this demo',
    'history': 'History',
    'history_empty': 'No transactions yet',
    'transfer_label': 'Money transfer',
    'payment_label': 'Merchant payment',
    'scan_dialog_title': 'Scan a QR code',
    'scan_dialog_message': 'Scan simulation: merchant code prefilled',
    'scan_dialog_action': 'Simulate scan',
    'qr_dialog_title': 'My QR code',
    'success_operation': 'Operation completed successfully',
    'error_amount': 'Invalid amount',
    'error_amount_exceeds': 'Amount exceeds balance',
    'error_merchant_code': 'Invalid merchant code (4 to 8 digits)',
    'error_beneficiary': 'Invalid beneficiary number',
    'error_beneficiary_self': 'Beneficiary cannot be yourself',
    'profile_title': 'Profile',
    'dark_mode': 'Dark',
    'scanner_setting': 'Scanner',
    'language_setting': 'English',
    'logout': 'Sign out',
    'logout_confirm_title': 'Sign out',
    'logout_confirm_message': 'Do you really want to sign out?',
    'cancel': 'Cancel',
    'confirm': 'Confirm',
    'app_version': 'OM PAY Version — 1.0.0',
    'country_senegal': 'Senegal',
    'country_ivory_coast': 'Ivory Coast',
    'country_mali': 'Mali',
    'error_phone': 'Invalid number (9 digits starting with 7)',
    'error_country_unsupported':
        'This country code is not supported yet in this demo (Senegal +221 only)',
  };

  Future<void> load() async {
    final saved = await _storage.readLocale();
    _language = saved == 'en' ? AppLanguage.en : AppLanguage.fr;
    notifyListeners();
  }

  Future<void> setLanguage(AppLanguage language) async {
    _language = language;
    notifyListeners();
    await _storage.writeLocale(language == AppLanguage.en ? 'en' : 'fr');
  }

  String t(String key) {
    final dict = _language == AppLanguage.fr ? _fr : _en;
    return dict[key] ?? key;
  }
}
