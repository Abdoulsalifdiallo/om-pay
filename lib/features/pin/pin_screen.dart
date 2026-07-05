import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/auth/auth_controller.dart';
import '../../core/i18n/locale_controller.dart';
import '../../core/theme/app_theme.dart';
import 'pin_keypad.dart';

const int _pinLength = 4;

class PinScreen extends StatefulWidget {
  const PinScreen({super.key});

  @override
  State<PinScreen> createState() => _PinScreenState();
}

class _PinScreenState extends State<PinScreen> {
  final List<int> _enteredDigits = [];
  late List<int> _digitOrder;

  @override
  void initState() {
    super.initState();
    _reshuffle();
  }

  void _reshuffle() {
    _digitOrder = List.generate(10, (i) => i)..shuffle();
  }

  void _onDigit(int digit) {
    if (_enteredDigits.length >= _pinLength) return;
    setState(() => _enteredDigits.add(digit));
  }

  void _onBackspace() {
    if (_enteredDigits.isEmpty) return;
    setState(() => _enteredDigits.removeLast());
  }

  Future<void> _onValidate(AuthController auth, LocaleController locale) async {
    final pin = _enteredDigits.join();
    final success = await auth.verifyPin(pin);
    if (!mounted) return;

    if (success) {
      Navigator.of(context).popUntil((route) => route.isFirst);
      return;
    }

    if (auth.attemptsExceeded) {
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(locale.t('pin_error')),
          content: Text(locale.t('pin_locked')),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(locale.t('close')),
            ),
          ],
        ),
      );
      if (!mounted) return;
      Navigator.of(context).popUntil((route) => route.isFirst);
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(locale.t('pin_error'))),
    );
    setState(() {
      _enteredDigits.clear();
      _reshuffle();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final locale = context.watch<LocaleController>();
    final t = locale.t;

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.topLeft,
              child: TextButton.icon(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close, color: Colors.white70),
                label: Text(t('close'), style: const TextStyle(color: Colors.white70)),
              ),
            ),
            Icon(Icons.account_balance_wallet_rounded, color: AppColors.orange, size: 40),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                children: [
                  Text(
                    t('pin_title'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    t('pin_subtitle'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white60),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_pinLength, (index) {
                final isFilled = index < _enteredDigits.length;
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isFilled ? AppColors.orange : Colors.transparent,
                    border: Border.all(color: AppColors.orange, width: 2),
                  ),
                );
              }),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: PinKeypad(
                digitOrder: _digitOrder,
                canValidate: _enteredDigits.length == _pinLength,
                onDigit: _onDigit,
                onBackspace: _onBackspace,
                onValidate: () => _onValidate(auth, locale),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
