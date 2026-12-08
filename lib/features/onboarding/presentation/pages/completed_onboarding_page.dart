import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';

import '../../../../blocs/on_boarding/on_boarding_bloc.dart';
import '../../../../blocs/on_boarding/on_boarding_event.dart';
import '../../../../blocs/on_boarding/on_boarding_state.dart';
import '../../../../blocs/onboarding_account/onboarding_account_bloc.dart';
import '../../../../blocs/onboarding_category/onboarding_category_bloc.dart';
import '../../../../core/consts/route_consts.dart';
import '../../../../core/page_arguments/home_page_arguments.dart';
import '../../../../core/utils/app_icon.dart';
import '../../../../data/models/dashboard_element.dart';
import '../../../../data/models/onboarding_dashboard_elements.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../shared/presentation/widgets/deco/circular_loading_indicator.dart';
import '../../../shared/presentation/widgets/deco/error_text.dart';
import '../widgets/cards/onboarding_steps_card.dart';

class CompletedOnboardingPage extends StatefulWidget {
  const CompletedOnboardingPage({super.key});

  @override
  State<CompletedOnboardingPage> createState() => _CompletedOnboardingPageState();
}

class _CompletedOnboardingPageState extends State<CompletedOnboardingPage> {
  static const double _indicatorRadius = 88.0;
  static const double _appIconSize = 112.0;
  static const double _maxContentWidth = 480.0;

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
              return BlocConsumer<OnboardingBloc, OnboardingState>(
                listener: (context, state) async {
                  if (state.finished) {
                    await Future.delayed(
                      const Duration(milliseconds: 1500),
                    );

                    if (!context.mounted) {
                      return;
                    }

                    Navigator.of(context).pushNamedAndRemoveUntil(
                      homeRoute,
                      (route) => false,
                      arguments: HomePageArguments(0),
                    );
                  }
                },
                builder: (context, state) {
                  return Scaffold(
                    body: SafeArea(
                      child: _buildProgress(context, state, categoryState, accountState),
                    ),
                  );
                },
              );
            }
            return const Scaffold(body: CircularLoadingIndicator());
          },
        );
      },
    );
  }

  Widget _buildProgress(
    BuildContext context,
    OnboardingState state,
    OnboardingCategoriesLoaded categoryState,
    OnboardingAccountsLoaded accountState,
  ) {
    final t = AppLocalizations.of(context);
    final int selectedCategories = categoryState.onboardingCategories.where((category) => category.isSelected).length;
    final int selectedAccounts = accountState.onboardingAccounts.where((account) => account.isSelected).length;

    String selectedCountText(int count) => t.translate('onboarding_selected_count').replaceAll('{count}', '$count');

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxContentWidth),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularPercentIndicator(
                radius: _indicatorRadius,
                lineWidth: 10.0,
                animation: true,
                percent: state.progress.clamp(0.0, 1.0).toDouble(),
                animateFromLastPercent: true,
                center: const AppIcon(width: _appIconSize, height: _appIconSize),
                circularStrokeCap: CircularStrokeCap.round,
                progressColor: Colors.cyanAccent.shade700,
              ),
              const SizedBox(height: 24.0),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, animation) => FadeTransition(opacity: animation, child: child),
                child: Text(
                  t.translate(state.message),
                  key: ValueKey(state.message),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 22.0),
                ),
              ),
              const SizedBox(height: 24.0),
              OnboardingStepsCard(
                steps: [
                  (
                    title: t.translate('onboarding_step_categories'),
                    subtitle: selectedCountText(selectedCategories),
                    status: state.statusOfStep(0),
                  ),
                  (
                    title: t.translate('onboarding_step_accounts'),
                    subtitle: selectedCountText(selectedAccounts),
                    status: state.statusOfStep(1),
                  ),
                  (
                    title: t.translate('onboarding_step_dashboard'),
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
}
