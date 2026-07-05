import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/i18n/locale_controller.dart';
import '../../core/models/user.dart';

class QrDialog extends StatelessWidget {
  const QrDialog({super.key, required this.user, required this.locale});

  final User user;
  final LocaleController locale;

  static Future<void> show(BuildContext context, User user, LocaleController locale) {
    return showDialog<void>(
      context: context,
      builder: (context) => QrDialog(user: user, locale: locale),
    );
  }

  @override
  Widget build(BuildContext context) {
    final phoneData = '${user.countryCode}${user.phone}';
    return AlertDialog(
      title: Text(locale.t('qr_dialog_title')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          QrImageView(data: phoneData, size: 200),
          const SizedBox(height: 12),
          Text(phoneData, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(locale.t('close')),
        ),
      ],
    );
  }
}
