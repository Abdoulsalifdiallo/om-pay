import 'package:flutter/material.dart';

import '../../core/i18n/locale_controller.dart';
import '../../core/models/transaction.dart';
import '../../core/theme/app_theme.dart';

String _formatDate(DateTime date) {
  String pad(int value) => value.toString().padLeft(2, '0');
  return '${pad(date.day)}/${pad(date.month)} ${pad(date.hour)}:${pad(date.minute)}';
}

class HistoryList extends StatelessWidget {
  const HistoryList({
    super.key,
    required this.transactions,
    required this.locale,
    required this.isLoading,
    required this.onRefresh,
  });

  final List<Transaction> transactions;
  final LocaleController locale;
  final bool isLoading;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              locale.t('history'),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            IconButton(
              onPressed: isLoading ? null : onRefresh,
              icon: isLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.refresh_rounded),
            ),
          ],
        ),
        if (transactions.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(locale.t('history_empty'), style: Theme.of(context).textTheme.bodyMedium),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: transactions.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final tx = transactions[index];
              final isTransfer = tx.type == TransactionType.transfer;
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: AppColors.orange.withValues(alpha: 0.15),
                  child: Icon(
                    isTransfer ? Icons.arrow_upward_rounded : Icons.storefront_rounded,
                    color: AppColors.orange,
                  ),
                ),
                title: Text(locale.t(isTransfer ? 'transfer_label' : 'payment_label')),
                subtitle: Text('${tx.counterparty} · ${_formatDate(tx.createdAt)}'),
                trailing: Text(
                  '- ${tx.amount.toStringAsFixed(0)} CFA',
                  style: const TextStyle(color: AppColors.danger, fontWeight: FontWeight.bold),
                ),
              );
            },
          ),
      ],
    );
  }
}
