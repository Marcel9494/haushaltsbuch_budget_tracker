import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/enums/category_type.dart';
import '../../data/models/account.dart';
import '../../data/models/category.dart';
import '../../data/repositories/account_repository.dart';
import '../../data/repositories/category_repository.dart';
import '../../data/repositories/dashboard_element_repository.dart';
import '../../data/repositories/onboarding_account_repository.dart';
import '../../data/repositories/user_repository.dart';
import 'on_boarding_event.dart';
import 'on_boarding_state.dart';

class OnboardingBloc extends Bloc<OnboardingEvent, OnboardingState> {
  final CategoryRepository categoryRepository;
  final AccountRepository accountRepository;
  final DashboardElementRepository dashboardRepository;
  final OnboardingAccountRepository onboardingAccountRepository;
  final UserRepository userRepository;

  OnboardingBloc({
    required this.categoryRepository,
    required this.accountRepository,
    required this.dashboardRepository,
    required this.onboardingAccountRepository,
    required this.userRepository,
  }) : super(OnboardingState(step: 0, totalSteps: 3, finished: false, message: 'onboarding_expense_categories_are_created')) {
    on<RunOnboarding>(_onRunOnboarding);
  }

  Future<void> _onRunOnboarding(
    RunOnboarding event,
    Emitter<OnboardingState> emit,
  ) async {
    final userId = userRepository.loadCurrentUserId()!;

    List<Category> selectedCategoriesOfType(CategoryType categoryType) => event.onboardingCategories
        .where((category) => category.isSelected && category.categoryType.name == categoryType.name)
        .map(
          (category) => Category(
            userId: userId,
            categoryName: category.categoryName,
            categoryType: category.categoryType,
          ),
        )
        .toList();

    final startExpenseCategories = selectedCategoriesOfType(CategoryType.expense);
    final startIncomeCategories = selectedCategoriesOfType(CategoryType.income);

    // Feste Startkonten, wie bisher werden nur die vorausgewählten angelegt.
    final startAccounts = onboardingAccountRepository
        .loadOnboardingAccounts(event.localizations)
        .where((account) => account.isSelected)
        .map(
          (account) => Account(
            userId: userId,
            name: account.accountName,
            accountType: account.accountType,
            balance: account.balance,
          ),
        )
        .toList();

    // Schritt 1: Ausgabekategorien anlegen
    await Future.delayed(const Duration(milliseconds: 400));
    if (startExpenseCategories.isNotEmpty) {
      await categoryRepository.createCategories(startExpenseCategories);
    }
    emit(state.copyWith(step: 1, message: 'onboarding_income_categories_are_created'));

    // Schritt 2: Einnahmekategorien anlegen
    await Future.delayed(const Duration(milliseconds: 1200));
    if (startIncomeCategories.isNotEmpty) {
      await categoryRepository.createCategories(startIncomeCategories);
    }
    emit(state.copyWith(step: 2, message: 'dashboard_elements_are_configured'));

    // Schritt 3: Dashboard einrichten. Die Startkonten werden dabei ebenfalls angelegt,
    // sie werden auf der Abschlussseite aber nicht als eigener Schritt angezeigt.
    await Future.delayed(const Duration(milliseconds: 1200));
    await accountRepository.createAccounts(startAccounts);
    await dashboardRepository.createDashboardElements(event.startDashboardElements);
    await userRepository.updateUserHasOnboardingCompleted(userId, true);

    emit(state.copyWith(step: 3, finished: true, message: 'you_are_ready_to_go'));
  }
}
