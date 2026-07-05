import { TranslationKey } from '../../services/i18n.service';

/** Résultat de validation : soit valide, soit porteur d'une clé i18n d'erreur. */
export type ValidationResult = { valid: true } | { valid: false; errorKey: TranslationKey };

/**
 * STRATEGY : contrat commun aux validations d'opération (Payer / Transférer),
 * pour rester interchangeable depuis WalletService.
 */
export interface OperationValidator {
  validate(counterparty: string, amount: number, balance: number, userPhone: string): ValidationResult;
}
