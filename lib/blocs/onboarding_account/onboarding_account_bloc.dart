import 'package:bloc/bloc.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/onboarding_account.dart';
import '../../data/repositories/onboarding_account_repository.dart';

part 'onboarding_account_event.dart';
part 'onboarding_account_state.dart';

/// Lädt die festen Startkonten, die beim Abschluss des Onboardings für den Benutzer angelegt werden.
class OnboardingAccountBloc extends Bloc<OnboardingAccountEvent, OnboardingAccountState> {
  final OnboardingAccountRepository onboardingAccountRepository;

  OnboardingAccountBloc(this.onboardingAccountRepository) : super(OnboardingAccountInitial()) {
    on<LoadOnboardingAccounts>(_onLoadOnboardingAccounts);
  }

  Future<void> _onLoadOnboardingAccounts(LoadOnboardingAccounts event, Emitter<OnboardingAccountState> emit) async {
    emit(OnboardingAccountLoading());
    try {
      final onboardingAccounts = onboardingAccountRepository.loadOnboardingAccounts(event.context);
      emit(OnboardingAccountsLoaded(onboardingAccounts));
    } catch (e) {
      emit(OnboardingAccountError('load_onboarding_accounts_error'));
    }
  }
}
