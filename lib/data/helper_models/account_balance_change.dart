// Betrag, um den der Kontostand eines bereits vorhandenen Kontos beim Moneybook Import verändert wird.
class AccountBalanceChange {
  final String accountId;
  final String accountName;
  final double amount;

  const AccountBalanceChange({
    required this.accountId,
    required this.accountName,
    required this.amount,
  });
}
