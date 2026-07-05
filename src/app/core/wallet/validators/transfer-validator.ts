import { Injectable } from '@angular/core';
import { OperationValidator, ValidationResult } from './operation-validator';

const SENEGAL_PHONE_PATTERN = /^7[0-9]{8}$/;

/** STRATEGY concrète : validation de l'opération "Transférer" (numéro bénéficiaire). */
@Injectable({ providedIn: 'root' })
export class TransferValidator implements OperationValidator {
  validate(beneficiaryPhone: string, amount: number, balance: number, userPhone: string): ValidationResult {
    if (!SENEGAL_PHONE_PATTERN.test(beneficiaryPhone)) {
      return { valid: false, errorKey: 'home.errorBeneficiary' };
    }
    if (beneficiaryPhone === userPhone) {
      return { valid: false, errorKey: 'home.errorSelf' };
    }
    if (!Number.isFinite(amount) || amount <= 0 || amount > balance) {
      return { valid: false, errorKey: 'home.errorAmount' };
    }
    return { valid: true };
  }
}
