/**
 * STRATEGY
 *
 * Problème : valider une opération "Payer" (code marchand 4-8 chiffres) ou
 * "Transférer" (numéro sénégalais à 9 chiffres, différent du numéro de l'utilisateur)
 * suit des règles différentes, mais les deux doivent être interchangeables derrière
 * une interface commune consommée par l'écran Home sans `if/else` sur le type.
 *
 * Équivalent réel :
 *  - Angular : `OperationValidator` + `PaymentValidator` / `TransferValidator`
 *    (src/app/core/wallet/validators/*.ts), sélectionnée selon l'onglet actif.
 *  - Flutter : `OperationValidator` + `PaymentValidator` / `TransferValidator`
 *    (lib/core/wallet/validators/*.dart).
 */
export interface ValidationResult {
  valid: boolean;
  error?: string;
}

export interface OperationValidator {
  validate(recipient: string, amount: number, balance: number): ValidationResult;
}

export class PaymentValidator implements OperationValidator {
  validate(merchantCode: string, amount: number, balance: number): ValidationResult {
    if (!/^[0-9]{4,8}$/.test(merchantCode)) {
      return { valid: false, error: "Code marchand invalide (4 à 8 chiffres)." };
    }
    if (!(amount > 0) || amount > balance) {
      return { valid: false, error: "Montant invalide ou solde insuffisant." };
    }
    return { valid: true };
  }
}

export class TransferValidator implements OperationValidator {
  constructor(private readonly ownerPhone: string) {}

  validate(recipientPhone: string, amount: number, balance: number): ValidationResult {
    if (!/^7[0-9]{8}$/.test(recipientPhone)) {
      return { valid: false, error: "Numéro bénéficiaire invalide." };
    }
    if (recipientPhone === this.ownerPhone) {
      return { valid: false, error: "Impossible de se transférer de l'argent à soi-même." };
    }
    if (!(amount > 0) || amount > balance) {
      return { valid: false, error: "Montant invalide ou solde insuffisant." };
    }
    return { valid: true };
  }
}
