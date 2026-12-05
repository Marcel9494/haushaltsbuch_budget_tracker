import 'package:flutter/material.dart';

import '../../../../../core/utils/currency_helper.dart';
import '../../../../../data/helper_models/account_balance_change.dart';
import '../../../../../data/helper_models/moneybook_import_plan.dart';
import '../../../../../data/models/account.dart';
import '../../../../../l10n/app_localizations.dart';

// Zeigt, welche Kontostände aus Moneybook übernommen werden:
// neue Konten mit ihrem Kontostand und vorhandene Konten mit dem Betrag, der addiert wird.
class ImportAccountBalancesCard extends StatelessWidget {
  final MoneybookImportPlan plan;

  const ImportAccountBalancesCard({
    super.key,
    required this.plan,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    if (plan.newAccounts.isEmpty && plan.accountBalanceChanges.isEmpty) {
      return const SizedBox.shrink();
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              t.translate('dataImportAccountBalancesTitle'),
              style: const TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6.0),
            for (final Account account in plan.newAccounts)
              _BalanceRow(
                accountName: account.name,
                subtitle: t.translate('dataImportNewAccountBalance'),
                amountText: CurrencyHelper.instance.formatCurrency(account.balance, context),
                amount: account.balance,
              ),
            for (final AccountBalanceChange balanceChange in plan.accountBalanceChanges)
              _BalanceRow(
                accountName: balanceChange.accountName,
                subtitle: t.translate('dataImportAddedToExistingBalance'),
                amountText: '${balanceChange.amount > 0 ? '+' : ''}${CurrencyHelper.instance.formatCurrency(balanceChange.amount, context)}',
                amount: balanceChange.amount,
              ),
          ],
        ),
      ),
    );
  }
}

class _BalanceRow extends StatelessWidget {
  final String accountName;
  final String subtitle;
  final String amountText;
  final double amount;

  const _BalanceRow({
    required this.accountName,
    required this.subtitle,
    required this.amountText,
    required this.amount,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(accountName),
                Text(subtitle, style: const TextStyle(fontSize: 12.0, color: Colors.grey)),
              ],
            ),
          ),
          const SizedBox(width: 12.0),
          Text(
            amountText,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: amount < 0 ? Colors.redAccent : Colors.green,
            ),
          ),
        ],
      ),
    );
  }
}
