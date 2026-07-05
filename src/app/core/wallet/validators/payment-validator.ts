import { Injectable } from '@angular/core';
import { OperationValidator, ValidationResult } from './operation-validator';

const MERCHANT_CODE_PATTERN = /^[0-9]{4,8}$/;

/** STRATEGY concrète : validation de l'opération "Payer" (code marchand). */
@Injectable({ providedIn: 'root' })
export class PaymentValidator implements OperationValidator {
  validate(merchantCode: string, amount: number, balance: number): ValidationResult {
    if (!MERCHANT_CODE_PATTERN.test(merchantCode)) {
      return { valid: false, errorKey: 'home.errorMerchant' };
    }
    if (!Number.isFinite(amount) || amount <= 0 || amount > balance) {
      return { valid: false, errorKey: 'home.errorAmount' };
    }
    return { valid: true };
  }
}
