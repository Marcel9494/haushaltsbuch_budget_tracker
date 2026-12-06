// Ein bereits vorhandenes Konto, dessen Kontostand beim Moneybook Import durch den Moneybook-Kontostand ersetzt wird.
class AccountBalanceUpdate {
  final String accountId;
  final String accountName;
  final double? previousBalance;
  final double newBalance;

  const AccountBalanceUpdate({
    required this.accountId,
    required this.accountName,
    required this.previousBalance,
    required this.newBalance,
  });
}
