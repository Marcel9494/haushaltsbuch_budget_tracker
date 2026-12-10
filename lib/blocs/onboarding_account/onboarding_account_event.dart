part of 'onboarding_account_bloc.dart';

sealed class OnboardingAccountEvent {}

class LoadOnboardingAccounts extends OnboardingAccountEvent {
  BuildContext context;

  LoadOnboardingAccounts({
    required this.context,
  });
}
