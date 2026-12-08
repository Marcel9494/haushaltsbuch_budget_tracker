import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/account.dart';
import '../../data/models/category.dart';
import '../../data/repositories/account_repository.dart';
import '../../data/repositories/category_repository.dart';
import '../../data/repositories/dashboard_element_repository.dart';
import '../../data/repositories/user_repository.dart';
import 'on_boarding_event.dart';
import 'on_boarding_state.dart';

class OnboardingBloc extends Bloc<OnboardingEvent, OnboardingState> {
  final CategoryRepository categoryRepository;
  final AccountRepository accountRepository;
  final DashboardElementRepository dashboardRepository;
  final UserRepository userRepository;

  OnboardingBloc({
    required this.categoryRepository,
    required this.accountRepository,
    required this.dashboardRepository,
    required this.userRepository,
  }) : super(OnboardingState(step: 0, totalSteps: 3, finished: false, message: 'categories_are_created')) {
    on<RunOnboarding>(_onRunOnboarding);
  }

  Future<void> _onRunOnboarding(
    RunOnboarding event,
    Emitter<OnboardingState> emit,
  ) async {
    final userId = userRepository.loadCurrentUserId()!;

    final startCategories = event.onboardingCategories
        .where((category) => category.isSelected)
        .map(
          (category) => Category(
            userId: userId,
            categoryName: category.categoryName,
            categoryType: category.categoryType,
          ),
        )
        .toList();

    final startAccounts = event.onboardingAccounts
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

    await Future.delayed(const Duration(milliseconds: 400));

    await categoryRepository.createCategories(startCategories);
    emit(state.copyWith(step: 1, message: 'accounts_are_created'));

    await Future.delayed(const Duration(milliseconds: 1200));

    await accountRepository.createAccounts(startAccounts);
    emit(state.copyWith(step: 2, message: 'dashboard_elements_are_configured'));

    await Future.delayed(const Duration(milliseconds: 1200));

    await dashboardRepository.createDashboardElements(event.startDashboardElements);
    await userRepository.updateUserHasOnboardingCompleted(userId, true);

    emit(state.copyWith(step: 3, finished: true, message: 'you_are_ready_to_go'));
  }
}
