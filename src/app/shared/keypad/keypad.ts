import { Component, input, output } from '@angular/core';

/**
 * Clavier numérique présentation pur : reçoit l'ordre des chiffres déjà mélangé
 * (le mélange Fisher-Yates est de la responsabilité de l'écran appelant, qui
 * connaît le moment où l'affichage a lieu / doit être réinitialisé).
 */
@Component({
  selector: 'app-keypad',
  templateUrl: './keypad.html',
  styleUrl: './keypad.scss',
})
export class Keypad {
  /** 10 chiffres (0-9) dans un ordre mélangé. */
  readonly digits = input.required<number[]>();
  readonly canConfirm = input(false);

  readonly digitPress = output<number>();
  readonly backspace = output<void>();
  readonly confirm = output<void>();

  get gridDigits(): number[] {
    return this.digits().slice(0, 9);
  }

  get lastDigit(): number | undefined {
    return this.digits()[9];
  }
}
