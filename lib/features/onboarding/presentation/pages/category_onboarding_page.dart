import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

import '../../../../blocs/onboarding_category/onboarding_category_bloc.dart';
import '../../../../core/consts/animation_consts.dart';
import '../../../../core/consts/route_consts.dart';
import '../../../../core/utils/dialogs/show_add_category_dialog.dart';
import '../../../../data/enums/category_type.dart';
import '../../../../data/enums/onboarding_progressbar_type.dart';
import '../../../../data/models/onboarding_category.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../shared/presentation/widgets/deco/circular_loading_indicator.dart';
import '../../../shared/presentation/widgets/deco/error_text.dart';
import '../widgets/buttons/onboarding_add_button.dart';
import '../widgets/cards/selectable_onboarding_card.dart';
import '../widgets/deco/onboarding_header.dart';
import '../widgets/deco/onboarding_progress_bar.dart';
import '../widgets/layout/onboarding_scaffold.dart';
import '../widgets/navigation/onboarding_navigation.dart';
import '../widgets/navigation/onboarding_tab.dart';
import '../widgets/navigation/onboarding_tab_bar.dart';

class CategoryOnboardingPage extends StatefulWidget {
  const CategoryOnboardingPage({super.key});

  @override
  State<CategoryOnboardingPage> createState() => _CategoryOnboardingPageState();
}

class _CategoryOnboardingPageState extends State<CategoryOnboardingPage> with SingleTickerProviderStateMixin {
  static const double _horizontalPadding = OnboardingScaffold.horizontalPadding;

  late CategoryType _selectedCategoryType = CategoryType.expense;
  late TabController _tabController;
  final TextEditingController _categorieNameController = TextEditingController();
  final ScrollController _expensesScrollController = ScrollController();
  final ScrollController _incomeScrollController = ScrollController();
  List<OnboardingCategory> expensesStartCategories = [];
  List<OnboardingCategory> revenueStartCategories = [];

  @override
  void initState() {
    super.initState();
    context.read<OnboardingCategoryBloc>().add(LoadOnboardingCategories(context: context));
    _tabController = TabController(length: 2, vsync: this);
    _tabController.index = 0;
    _tabController.addListener(() {
      if (_tabController.indexIsChanging == false) {
        setState(() {
          if (_tabController.index == 0) {
            _selectedCategoryType = CategoryType.expense;
          } else {
            _selectedCategoryType = CategoryType.income;
          }
        });
      }
    });
  }

  void _scrollToListEnd() {
    final controller = _selectedCategoryType == CategoryType.expense ? _expensesScrollController : _incomeScrollController;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.animateTo(
        controller.position.maxScrollExtent,
        duration: const Duration(milliseconds: 1500),
        curve: Curves.easeOut,
      );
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
    return BlocBuilder<OnboardingCategoryBloc, OnboardingCategoryState>(
      builder: (context, state) {
        if (state is OnboardingCategoryLoading) {
          return const OnboardingScaffold(child: CircularLoadingIndicator());
        } else if (state is OnboardingCategoriesLoaded) {
          List<OnboardingCategory> expenseOnboardingCategories =
              state.onboardingCategories.where((onboardingCategory) => onboardingCategory.categoryType.name == CategoryType.expense.name).toList();
          List<OnboardingCategory> incomeOnboardingCategories =
              state.onboardingCategories.where((onboardingCategory) => onboardingCategory.categoryType.name == CategoryType.income.name).toList();
          return OnboardingScaffold(
            child: DefaultTabController(
              initialIndex: 0,
              length: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(_horizontalPadding, 16.0, _horizontalPadding, 0.0),
                    child: OnboardingProgressBar(
                      progressBar1State: OnboardingProgressbarType.active,
                      progressBar2State: OnboardingProgressbarType.notCompleted,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(_horizontalPadding, 24.0, _horizontalPadding, 16.0),
                    child: OnboardingHeader(
                      title: t.translate('select_categories'),
                      description: t.translate('select_categories_description'),
                      hint: t.translate('change_categories_later'),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: _horizontalPadding),
                    child: OnboardingTabBar(
                      controller: _tabController,
                      onTap: (index) {
                        setState(() {
                          _selectedCategoryType = index == 0 ? CategoryType.expense : CategoryType.income;
                        });
                      },
                      tabs: <Widget>[
                        OnboardingTab(
                          icon: const Icon(Icons.remove_rounded, size: 18.0),
                          label: t.translate('expenses'),
                        ),
                        OnboardingTab(
                          icon: const Icon(Icons.add_rounded, size: 18.0),
                          label: t.translate('revenue'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8.0),
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: <Widget>[
                        _buildCategoryList(
                          state: state,
                          categories: expenseOnboardingCategories,
                          scrollController: _expensesScrollController,
                        ),
                        _buildCategoryList(
                          state: state,
                          categories: incomeOnboardingCategories,
                          scrollController: _incomeScrollController,
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(_horizontalPadding, 8.0, _horizontalPadding, 16.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        OnboardingAddButton(
                          text: t.translate('create_additional_category'),
                          onPressed: () => showAddCategoryDialog(
                            context,
                            _categorieNameController,
                            (name) async {
                              context.read<OnboardingCategoryBloc>().add(AddOnboardingCategory(
                                    onboardingCategories: state.onboardingCategories,
                                    onboardingCategory: OnboardingCategory(categoryName: name, categoryType: _selectedCategoryType, isSelected: true),
                                  ));
                              _scrollToListEnd();
                            },
                          ),
                        ),
                        const SizedBox(height: 12.0),
                        const OnboardingNavigation(
                          nextRoute: dashboardOnboardingRoute,
                          nextButtonText: 'continue',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        } else if (state is OnboardingCategoryError) {
          return OnboardingScaffold(child: ErrorText(errorMessage: state.message));
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildCategoryList({
    required OnboardingCategoriesLoaded state,
    required List<OnboardingCategory> categories,
    required ScrollController scrollController,
  }) {
    return AnimationLimiter(
      child: ListView.builder(
        controller: scrollController,
        itemCount: categories.length,
        shrinkWrap: true,
        padding: const EdgeInsets.symmetric(horizontal: _horizontalPadding, vertical: 4.0),
        itemBuilder: (context, index) {
          return AnimationConfiguration.staggeredList(
            position: index,
            duration: const Duration(milliseconds: listAnimationDurationInMs),
            child: SlideAnimation(
              verticalOffset: 40.0,
              child: FadeInAnimation(
                child: SelectableOnboardingCard(
                  title: categories[index].categoryName,
                  isSelected: categories[index].isSelected,
                  onPressed: () => context.read<OnboardingCategoryBloc>().add(SelectOnboardingCategory(
                        onboardingCategories: state.onboardingCategories,
                        updatingOnboardingCategory: categories[index],
                      )),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
