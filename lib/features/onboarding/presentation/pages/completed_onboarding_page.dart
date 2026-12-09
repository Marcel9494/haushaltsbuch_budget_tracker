import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';

import '../../../../blocs/on_boarding/on_boarding_bloc.dart';
import '../../../../blocs/on_boarding/on_boarding_event.dart';
import '../../../../blocs/on_boarding/on_boarding_state.dart';
import '../../../../blocs/onboarding_account/onboarding_account_bloc.dart';
import '../../../../blocs/onboarding_category/onboarding_category_bloc.dart';
import '../../../../core/consts/onboarding_style_consts.dart';
import '../../../../core/consts/route_consts.dart';
import '../../../../core/page_arguments/home_page_arguments.dart';
import '../../../../core/utils/app_icon.dart';
import '../../../../core/widgets/accent_glow_background.dart';
import '../../../../data/enums/category_type.dart';
import '../../../../data/models/dashboard_element.dart';
import '../../../../data/models/onboarding_dashboard_elements.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../shared/presentation/widgets/deco/circular_loading_indicator.dart';
import '../../../shared/presentation/widgets/deco/error_text.dart';
import '../widgets/buttons/onboarding_primary_button.dart';
import '../widgets/cards/onboarding_steps_card.dart';

/// Letzter Onboarding-Schritt: legt die Auswahl an und zeigt den Fortschritt der einzelnen Schritte.
///
/// Zur Startseite geht es erst, wenn der Benutzer nach Abschluss auf den Button tippt.
class CompletedOnboardingPage extends StatefulWidget {
  const CompletedOnboardingPage({super.key});

  @override
  State<CompletedOnboardingPage> createState() => _CompletedOnboardingPageState();
}

class _CompletedOnboardingPageState extends State<CompletedOnboardingPage> {
  static const double _indicatorRadius = 88.0;
  static const double _appIconSize = 112.0;
  static const double _successBadgeSize = 36.0;
  static const double _maxContentWidth = 480.0;
  static const Duration _transitionDuration = Duration(milliseconds: 300);

  final List<DashboardElement> startDashboardElements = [];
  bool _onboardingStarted = false;

  @override
  void initState() {
    super.initState();

    startDashboardElements.addAll(
      selectedOnboardingDashboardElements.map(
        (startDashboardElement) => DashboardElement(
          id: startDashboardElement.id,
          title: startDashboardElement.title,
          showValue: startDashboardElement.showValue,
          shortDescription: startDashboardElement.shortDescription,
          icon: startDashboardElement.icon,
          dashboardElementType: startDashboardElement.dashboardElementType,
          isSelected: startDashboardElement.isSelected,
        ),
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    context.read<OnboardingAccountBloc>().add(LoadOnboardingAccounts(context: context));
  }

  void _startOnboarding(OnboardingCategoriesLoaded categoryState, OnboardingAccountsLoaded accountState) {
    if (_onboardingStarted) {
      return;
    }

    _onboardingStarted = true;

    // Die Umwandlung in Konten und Kategorien des angemeldeten Benutzers übernimmt der OnboardingBloc.
    context.read<OnboardingBloc>().add(
          RunOnboarding(
            onboardingCategories: categoryState.onboardingCategories,
            onboardingAccounts: accountState.onboardingAccounts,
            startDashboardElements: startDashboardElements,
          ),
        );
  }

  void _goToHome() {
    Navigator.of(context).pushNamedAndRemoveUntil(
      homeRoute,
      (route) => false,
      arguments: HomePageArguments(0),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OnboardingCategoryBloc, OnboardingCategoryState>(
      builder: (context, categoryState) {
        if (categoryState is OnboardingCategoryError) {
          return Scaffold(body: ErrorText(errorMessage: categoryState.message));
        }
        return BlocBuilder<OnboardingAccountBloc, OnboardingAccountState>(
          builder: (context, accountState) {
            if (accountState is OnboardingAccountError) {
              return Scaffold(body: ErrorText(errorMessage: accountState.message));
            }
            if (categoryState is OnboardingCategoriesLoaded && accountState is OnboardingAccountsLoaded) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!mounted) {
                  return;
                }
                _startOnboarding(
                  categoryState,
                  accountState,
                );
              });
              return BlocBuilder<OnboardingBloc, OnboardingState>(
                builder: (context, state) {
                  final t = AppLocalizations.of(context);
                  return Scaffold(
                    // Leichter Cyan-Verlauf im Hintergrund wie auf den Authentifizierungsseiten.
                    body: Stack(
                      children: [
                        const AccentGlowBackground(),
                        SafeArea(
                          child: _buildProgress(context, state, categoryState),
                        ),
                      ],
                    ),
                    bottomNavigationBar: OnboardingPrimaryButton(
                      text: state.finished ? t.translate('onboarding_go_to_app') : t.translate('onboarding_setting_up'),
                      trailingIcon: Icons.arrow_forward_rounded,
                      isLoading: state.finished == false,
                      // Erst nach Abschluss aller Schritte aktiv.
                      onPressed: state.finished ? _goToHome : null,
                    ),
                  );
                },
              );
            }
            return const Scaffold(
              body: Stack(
                children: [
                  AccentGlowBackground(),
                  CircularLoadingIndicator(),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildProgress(
    BuildContext context,
    OnboardingState state,
    OnboardingCategoriesLoaded categoryState,
  ) {
    final t = AppLocalizations.of(context);
    int selectedCategoriesOfType(CategoryType categoryType) => categoryState.onboardingCategories
        .where((category) => category.isSelected && category.categoryType.name == categoryType.name)
        .length;

    String selectedCountText(int count) => t.translate('onboarding_selected_count').replaceAll('{count}', '$count');

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxContentWidth),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildProgressIndicator(state),
              const SizedBox(height: 24.0),
              AnimatedSwitcher(
                duration: _transitionDuration,
                transitionBuilder: (child, animation) => FadeTransition(opacity: animation, child: child),
                child: Text(
                  t.translate(state.message),
                  key: ValueKey(state.message),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 22.0, fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(height: 8.0),
              AnimatedSwitcher(
                duration: _transitionDuration,
                transitionBuilder: (child, animation) => FadeTransition(opacity: animation, child: child),
                child: Text(
                  state.finished ? t.translate('onboarding_completed_description') : t.translate('onboarding_running_description'),
                  key: ValueKey(state.finished),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white54, height: 1.4),
                ),
              ),
              const SizedBox(height: 24.0),
              OnboardingStepsCard(
                steps: [
                  (
                    title: t.translate('onboarding_expense_categories_created'),
                    subtitle: selectedCountText(selectedCategoriesOfType(CategoryType.expense)),
                    status: state.statusOfStep(0),
                  ),
                  (
                    title: t.translate('onboarding_income_categories_created'),
                    subtitle: selectedCountText(selectedCategoriesOfType(CategoryType.income)),
                    status: state.statusOfStep(1),
                  ),
                  (
                    title: t.translate('onboarding_dashboard_set_up'),
                    subtitle: selectedCountText(startDashboardElements.length),
                    status: state.statusOfStep(2),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Fortschrittskreis mit App-Icon in der Akzentfarbe. Nach Abschluss erscheint zusätzlich ein Haken.
  Widget _buildProgressIndicator(OnboardingState state) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        CircularPercentIndicator(
          radius: _indicatorRadius,
          lineWidth: 10.0,
          animation: true,
          percent: state.progress.clamp(0.0, 1.0).toDouble(),
          animateFromLastPercent: true,
          center: const AppIcon(width: _appIconSize, height: _appIconSize),
          circularStrokeCap: CircularStrokeCap.round,
          progressColor: Colors.cyanAccent,
          backgroundColor: onboardingBorderColor,
        ),
        Positioned(
          right: 8.0,
          bottom: 8.0,
          child: AnimatedScale(
            scale: state.finished ? 1.0 : 0.0,
            duration: _transitionDuration,
            curve: Curves.easeOutBack,
            child: Container(
              width: _successBadgeSize,
              height: _successBadgeSize,
              decoration: BoxDecoration(
                color: Colors.cyanAccent,
                shape: BoxShape.circle,
                border: Border.all(color: Theme.of(context).scaffoldBackgroundColor, width: 3.0),
              ),
              child: const Icon(Icons.check_rounded, color: Colors.black87, size: 20.0),
            ),
          ),
        ),
      ],
    );
  }
}
