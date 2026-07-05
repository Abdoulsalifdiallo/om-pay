import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/auth/auth_controller.dart';
import '../../core/i18n/locale_controller.dart';
import 'onboarding_carousel.dart';

class _Country {
  const _Country(this.dialCode, this.labelKey, this.flag);

  final String dialCode;
  final String labelKey;
  final String flag;
}

const _countries = [
  _Country('+221', 'country_senegal', '🇸🇳'),
  _Country('+225', 'country_ivory_coast', '🇨🇮'),
  _Country('+223', 'country_mali', '🇲🇱'),
];

final RegExp _senegalesePhonePattern = RegExp(r'^7[0-9]{8}$');

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneController = TextEditingController();
  _Country _selectedCountry = _countries.first;
  String? _errorKey;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _submit(LocaleController locale, AuthController auth) async {
    if (_selectedCountry.dialCode != '+221') {
      setState(() => _errorKey = 'error_country_unsupported');
      return;
    }

    final phone = _phoneController.text.trim();
    if (!_senegalesePhonePattern.hasMatch(phone)) {
      setState(() => _errorKey = 'error_phone');
      return;
    }
    setState(() {
      _errorKey = null;
      _isSubmitting = true;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(locale.t('sms_sent'))),
    );
    await auth.prepareLogin();
    await Future.delayed(const Duration(milliseconds: 600));

    if (!mounted) return;
    setState(() => _isSubmitting = false);
    await Navigator.of(context).pushNamed('/pin');
  }

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleController>();
    final auth = context.read<AuthController>();
    final t = locale.t;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 16),
            Image.asset('assets/images/logo-orange-money.png', height: 26),
            Expanded(
              flex: 5,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset('assets/images/login-background.png', fit: BoxFit.cover),
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x59121214), Color(0xF2121214)],
                      ),
                    ),
                  ),
                  Theme(
                    data: Theme.of(context).copyWith(
                      textTheme: Theme.of(context)
                          .textTheme
                          .apply(bodyColor: Colors.white, displayColor: Colors.white),
                    ),
                    child: OnboardingCarousel(t: t),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 6,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t('welcome'),
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(t('welcome_subtitle'), style: Theme.of(context).textTheme.bodyMedium),
                      const SizedBox(height: 20),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          DropdownButtonHideUnderline(
                            child: DropdownButton<_Country>(
                              value: _selectedCountry,
                              onChanged: (value) {
                                if (value != null) setState(() => _selectedCountry = value);
                              },
                              items: _countries
                                  .map((country) => DropdownMenuItem(
                                        value: country,
                                        child: Text('${country.flag} ${country.dialCode}'),
                                      ))
                                  .toList(),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              controller: _phoneController,
                              keyboardType: TextInputType.phone,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(9),
                              ],
                              decoration: InputDecoration(
                                hintText: t('phone_hint'),
                                errorText: _errorKey == null ? null : t(_errorKey!),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isSubmitting ? null : () => _submit(locale, auth),
                          child: _isSubmitting
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(t('login_button')),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Center(
                        child: Text(
                          '© ${DateTime.now().year} OM Pay',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
