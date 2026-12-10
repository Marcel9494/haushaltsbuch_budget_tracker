import '../../data/models/dashboard_element.dart';
import '../../data/models/onboarding_category.dart';
import '../../l10n/app_localizations.dart';

abstract class OnboardingEvent {}

/// Legt die im Onboarding ausgewählten Kategorien und Dashboard Elemente sowie die festen Startkonten für den angemeldeten Benutzer an.
class RunOnboarding extends OnboardingEvent {
  final List<OnboardingCategory> onboardingCategories;

  /// Übersetzungen, mit denen die Namen der Startkonten erzeugt werden.
  final AppLocalizations localizations;
  final List<DashboardElement> startDashboardElements;

  RunOnboarding({
    required this.onboardingCategories,
    required this.localizations,
    required this.startDashboardElements,
  });
}
