import 'package:flutter/material.dart';

/// Clavier numérique dont l'ordre des chiffres est fixé par [digitOrder],
/// mélangé une seule fois par affichage (voir [PinScreen.initState]) pour
/// limiter le risque de lecture des touches à distance.
class PinKeypad extends StatelessWidget {
  const PinKeypad({
    super.key,
    required this.digitOrder,
    required this.canValidate,
    required this.onDigit,
    required this.onBackspace,
    required this.onValidate,
  });

  final List<int> digitOrder;
  final bool canValidate;
  final ValueChanged<int> onDigit;
  final VoidCallback onBackspace;
  final VoidCallback onValidate;

  @override
  Widget build(BuildContext context) {
    final cells = <Widget>[];
    var digitIndex = 0;
    for (var row = 0; row < 4; row++) {
      for (var col = 0; col < 3; col++) {
        final isBackspaceSlot = row == 3 && col == 0;
        final isValidateSlot = row == 3 && col == 2;
        if (isBackspaceSlot) {
          cells.add(_KeyButton(
            onTap: onBackspace,
            child: const Icon(Icons.backspace_outlined),
          ));
        } else if (isValidateSlot) {
          cells.add(_KeyButton(
            onTap: canValidate ? onValidate : null,
            child: Icon(
              Icons.check_circle,
              color: canValidate ? Colors.green : Colors.transparent,
            ),
          ));
        } else {
          final digit = digitOrder[digitIndex++];
          cells.add(_KeyButton(
            onTap: () => onDigit(digit),
            child: Text('$digit', style: const TextStyle(fontSize: 24, color: Colors.white)),
          ));
        }
      }
    }

    return GridView.count(
      shrinkWrap: true,
      crossAxisCount: 3,
      childAspectRatio: 1.4,
      physics: const NeverScrollableScrollPhysics(),
      children: cells,
    );
  }
}

class _KeyButton extends StatelessWidget {
  const _KeyButton({required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(6),
      child: Material(
        color: Colors.white.withValues(alpha: 0.06),
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Center(child: child),
        ),
      ),
    );
  }
}
