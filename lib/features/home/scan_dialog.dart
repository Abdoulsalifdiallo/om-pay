import 'package:flutter/material.dart';

import '../../core/i18n/locale_controller.dart';

/// Simulation d'un scan de QR code : aucune caméra réelle n'est utilisée
/// (hors périmètre de l'examen), la modale se contente de retourner un
/// code marchand factice qui pré-remplit le formulaire de paiement.
class ScanDialog extends StatelessWidget {
  const ScanDialog({super.key, required this.locale});

  final LocaleController locale;

  static Future<String?> show(BuildContext context, LocaleController locale) {
    return showDialog<String>(
      context: context,
      builder: (context) => ScanDialog(locale: locale),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(locale.t('scan_dialog_title')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.qr_code_scanner_rounded, size: 72),
          const SizedBox(height: 12),
          Text(locale.t('scan_dialog_message'), textAlign: TextAlign.center),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(locale.t('cancel')),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop('2233'),
          child: Text(locale.t('scan_dialog_action')),
        ),
      ],
    );
  }
}
