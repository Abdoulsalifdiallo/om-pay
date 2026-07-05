import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/auth/auth_controller.dart';
import '../../core/i18n/locale_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/wallet/wallet_controller.dart';
import 'history_list.dart';
import 'qr_dialog.dart';
import 'scan_dialog.dart';

enum _OperationTab { pay, transfer }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _counterpartyController = TextEditingController();
  final _amountController = TextEditingController();
  _OperationTab _tab = _OperationTab.pay;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WalletController>().init();
    });
  }

  @override
  void dispose() {
    _counterpartyController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  int get _counterpartyMaxLength => _tab == _OperationTab.pay ? 8 : 9;

  Future<void> _openScanDialog(LocaleController locale) async {
    final result = await ScanDialog.show(context, locale);
    if (result == null || !mounted) return;
    setState(() {
      _tab = _OperationTab.pay;
      _counterpartyController.text = result;
    });
  }

  Future<void> _submit(WalletController wallet, LocaleController locale) async {
    setState(() => _isSubmitting = true);
    final counterparty = _counterpartyController.text.trim();
    final rawAmount = _amountController.text.trim();

    final error = _tab == _OperationTab.pay
        ? await wallet.pay(merchantCode: counterparty, rawAmount: rawAmount)
        : await wallet.transfer(beneficiaryPhone: counterparty, rawAmount: rawAmount);

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    final messenger = ScaffoldMessenger.of(context);
    if (error == null) {
      _counterpartyController.clear();
      _amountController.clear();
      messenger.showSnackBar(SnackBar(content: Text(locale.t('success_operation'))));
    } else {
      messenger.showSnackBar(SnackBar(content: Text(locale.t(error))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final wallet = context.watch<WalletController>();
    final locale = context.watch<LocaleController>();
    final t = locale.t;
    final user = auth.currentUser;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: wallet.refreshHistory,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pushNamed('/profile'),
                    icon: const Icon(Icons.menu_rounded),
                  ),
                  Expanded(
                    child: Text(
                      '${t('hello')} ${user?.firstName ?? ''}',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                  IconButton(
                    onPressed: user == null ? null : () => QrDialog.show(context, user, locale),
                    icon: const Icon(Icons.qr_code_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Text(
                    wallet.isBalanceVisible
                        ? '${wallet.balance.toStringAsFixed(0)} FCFA'
                        : t('balance_hidden'),
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    onPressed: wallet.toggleBalanceVisibility,
                    icon: Icon(
                      wallet.isBalanceVisible
                          ? Icons.visibility_off_rounded
                          : Icons.visibility_rounded,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surfaceDark,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: SegmentedButton<_OperationTab>(
                            segments: [
                              ButtonSegment(value: _OperationTab.pay, label: Text(t('pay'))),
                              ButtonSegment(
                                  value: _OperationTab.transfer, label: Text(t('transfer'))),
                            ],
                            selected: {_tab},
                            onSelectionChanged: (selection) {
                              setState(() {
                                _tab = selection.first;
                                _counterpartyController.clear();
                              });
                            },
                          ),
                        ),
                        if (wallet.isScannerEnabled)
                          IconButton(
                            onPressed: () => _openScanDialog(locale),
                            icon: const Icon(Icons.qr_code_scanner_rounded, color: Colors.white),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _counterpartyController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: Colors.white),
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(_counterpartyMaxLength),
                      ],
                      decoration: InputDecoration(
                        hintText: t(_tab == _OperationTab.pay
                            ? 'merchant_code'
                            : 'beneficiary_number'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _amountController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: Colors.white),
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: InputDecoration(hintText: t('amount')),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _isSubmitting ? null : () => _submit(wallet, locale),
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(t('validate')),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(t('max_it_message'))),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.orange.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.asset(
                          'assets/images/icon-maxit.png',
                          width: 28,
                          height: 28,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Text(t('max_it_banner'))),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              HistoryList(
                transactions: wallet.history,
                locale: locale,
                isLoading: wallet.isLoadingHistory,
                onRefresh: wallet.refreshHistory,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
