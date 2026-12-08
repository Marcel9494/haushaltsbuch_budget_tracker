import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../../blocs/dashboard_element/dashboard_element_bloc.dart';
import '../../../../blocs/dashboard_element/dashboard_element_state.dart';
import '../../../../core/consts/route_consts.dart';
import '../../../../core/utils/icon_helper.dart';
import '../../../../data/enums/dashboard_element_type.dart';
import '../../../../data/enums/onboarding_progressbar_type.dart';
import '../../../../data/models/onboarding_dashboard_elements.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../dashboard/presentation/widgets/cards/home_grid_item_card.dart';
import '../../../shared/presentation/widgets/deco/circular_loading_indicator.dart';
import '../../../shared/presentation/widgets/deco/error_text.dart';
import '../widgets/deco/onboarding_header.dart';
import '../widgets/deco/onboarding_progress_bar.dart';
import '../widgets/layout/onboarding_scaffold.dart';
import '../widgets/navigation/onboarding_navigation.dart';
import '../widgets/navigation/onboarding_tab.dart';
import '../widgets/navigation/onboarding_tab_bar.dart';

/// Auswahl der Start-Dashboard-Elemente im Onboarding.
///
/// Der [DashboardElementBloc] wird beim Aufruf der Route in `main.dart` bereitgestellt.
class DashboardOnboardingPage extends StatefulWidget {
  const DashboardOnboardingPage({super.key});

  @override
  State<DashboardOnboardingPage> createState() => _DashboardOnboardingPageState();
}

class _DashboardOnboardingPageState extends State<DashboardOnboardingPage> with SingleTickerProviderStateMixin {
  static const double _horizontalPadding = OnboardingScaffold.horizontalPadding;

  late DashboardElementType _selectedDashboardElementType = DashboardElementType.general;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.index = 0;
    _tabController.addListener(() {
      if (_tabController.indexIsChanging == false) {
        _onTabChanged();
      }
    });
  }

  void _onTabChanged() {
    setState(() {
      if (_tabController.index == 0) {
        _selectedDashboardElementType = DashboardElementType.general;
      } else if (_tabController.index == 1) {
        _selectedDashboardElementType = DashboardElementType.month;
      } else {
        _selectedDashboardElementType = DashboardElementType.year;
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return OnboardingScaffold(
      child: DefaultTabController(
        initialIndex: 0,
        length: 3,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(_horizontalPadding, 16.0, _horizontalPadding, 0.0),
              child: OnboardingProgressBar(
                progressBar1State: OnboardingProgressbarType.completed,
                progressBar2State: OnboardingProgressbarType.active,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(_horizontalPadding, 24.0, _horizontalPadding, 16.0),
              child: OnboardingHeader(
                title: t.translate('configure_dashboard'),
                description: t.translate('configure_dashboard_description'),
                hint: t.translate('configure_dashboard_later'),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: _horizontalPadding),
              child: OnboardingTabBar(
                controller: _tabController,
                onTap: (index) {
                  _onTabChanged();
                },
                tabs: <Widget>[
                  OnboardingTab(
                    icon: const FaIcon(FontAwesomeIcons.barsStaggered, size: 14.0),
                    label: t.translate(DashboardElementType.general.name),
                  ),
                  OnboardingTab(
                    icon: const FaIcon(FontAwesomeIcons.calendarDays, size: 14.0),
                    label: t.translate(DashboardElementType.month.name),
                  ),
                  OnboardingTab(
                    icon: const FaIcon(FontAwesomeIcons.calendar, size: 14.0),
                    label: t.translate(DashboardElementType.year.name),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16.0),
            Expanded(
              child: BlocBuilder<DashboardElementBloc, DashboardElementState>(
                builder: (context, state) {
                  if (state is DashboardElementLoading) {
                    return const CircularLoadingIndicator();
                  } else if (state is DashboardElementsLoaded) {
                    selectedOnboardingDashboardElements = state.dashboardElements.where((element) => element.isSelected == true).toList();
                    final filteredDashboardElementList =
                        state.dashboardElements.where((element) => element.dashboardElementType == _selectedDashboardElementType).toList();
                    filteredDashboardElementList.sort((a, b) => a.defaultOrder.compareTo(b.defaultOrder));
                    return GridView.builder(
                      itemCount: filteredDashboardElementList.length,
                      shrinkWrap: true,
                      // Gleicher Abstand wie auf dem Dashboard, damit die Karten identisch aussehen.
                      padding: const EdgeInsets.fromLTRB(6.0, 0.0, 6.0, 8.0),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 16,
                        crossAxisSpacing: 6,
                        childAspectRatio: 1.6,
                      ),
                      itemBuilder: (context, index) {
                        final dashboardElement = filteredDashboardElementList[index];
                        return HomeGridItemCard(
                          icon: FaIcon(getDashboardElementIcon(dashboardElement.icon), size: 20.0),
                          title: dashboardElement.title,
                          stat: dashboardElement.showValue,
                          subtitle: dashboardElement.shortDescription,
                          isSelected: dashboardElement.isSelected,
                          isSelectable: true,
                          onTap: () {
                            setState(() {
                              dashboardElement.isSelected = !dashboardElement.isSelected;
                              if (dashboardElement.isSelected == true) {
                                selectedOnboardingDashboardElements.add(dashboardElement);
                              } else {
                                selectedOnboardingDashboardElements.removeWhere((element) => element.id == dashboardElement.id);
                              }
                            });
                          },
                        );
                      },
                    );
                  } else if (state is DashboardElementError) {
                    return ErrorText(errorMessage: state.message);
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(_horizontalPadding, 8.0, _horizontalPadding, 16.0),
              child: OnboardingNavigation(
                nextRoute: completedOnboardingRoute,
                nextButtonText: 'complete',
                showBackRoute: true,
                backRoute: dashboardOnboardingRoute,
                backButtonText: 'back',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
