import '../../data/models/dashboard_element.dart';
import '../../data/models/onboarding_account.dart';
import '../../data/models/onboarding_category.dart';

abstract class OnboardingEvent {}

/// Legt die im Onboarding ausgewählten Kategorien, Konten und Dashboard Elemente für den angemeldeten Benutzer an.
class RunOnboarding extends OnboardingEvent {
  final List<OnboardingCategory> onboardingCategories;
  final List<OnboardingAccount> onboardingAccounts;
  final List<DashboardElement> startDashboardElements;

  RunOnboarding({
    required this.onboardingCategories,
    required this.onboardingAccounts,
    required this.startDashboardElements,
  });
}
