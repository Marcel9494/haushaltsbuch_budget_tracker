import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../enums/account_type.dart';
import '../models/onboarding_account.dart';

class OnboardingAccountRepository {
  /// Feste Startkonten. Nur ausgewählte Konten werden beim Abschluss des Onboardings angelegt.
  List<OnboardingAccount> loadOnboardingAccounts(BuildContext context) {
    final t = AppLocalizations.of(context);
    return [
      // Onboarding Startkonten
      OnboardingAccount(accountName: t.translate('checking_account'), accountType: AccountType.account, balance: 0.0, isSelected: true),
      OnboardingAccount(accountName: t.translate('savings_account'), accountType: AccountType.account, balance: 0.0, isSelected: true),
      OnboardingAccount(accountName: t.translate('building_society_contract'), accountType: AccountType.account, balance: 0.0, isSelected: false),
      OnboardingAccount(accountName: t.translate('stock_portfolio'), accountType: AccountType.capitalInvestment, balance: 0.0, isSelected: true),
      OnboardingAccount(accountName: t.translate('wallet'), accountType: AccountType.cash, balance: 0.0, isSelected: true),
      OnboardingAccount(accountName: t.translate('visa_credit_card'), accountType: AccountType.card, balance: 0.0, isSelected: false),
      OnboardingAccount(accountName: t.translate('mastercard_credit_card'), accountType: AccountType.card, balance: 0.0, isSelected: false),
      OnboardingAccount(accountName: t.translate('insurance_account'), accountType: AccountType.insurance, balance: 0.0, isSelected: false),
      OnboardingAccount(accountName: t.translate('credit'), accountType: AccountType.credit, balance: 0.0, isSelected: false),
      OnboardingAccount(accountName: t.translate('other'), accountType: AccountType.other, balance: 0.0, isSelected: true),
    ];
  }
}
