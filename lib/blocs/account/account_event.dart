import '../../data/models/account.dart';

abstract class AccountEvent {}

class CreateAccount extends AccountEvent {
  final Account account;

  CreateAccount({
    required this.account,
  });
}

class CreateAccounts extends AccountEvent {
  final List<Account> accounts;

  CreateAccounts({
    required this.accounts,
  });
}

class LoadAccounts extends AccountEvent {
  final List<String> filterAccountIds;

  LoadAccounts({
    this.filterAccountIds = const [],
  });
}

class UpdateAccount extends AccountEvent {
  final Account account;

  /// Kontostand vor der Änderung. Zusammen mit [balanceAdjustmentTitle] gesetzt, wird für die
  /// Differenz zum neuen Kontostand eine Buchung erstellt und dem Konto zugeordnet.
  final double? previousBalance;
  final String? balanceAdjustmentTitle;

  UpdateAccount({
    required this.account,
    this.previousBalance,
    this.balanceAdjustmentTitle,
  });
}

class DeleteAccount extends AccountEvent {
  final String accountId;
  final Account? transferAccount;

  DeleteAccount({
    required this.accountId,
    this.transferAccount,
  });
}
