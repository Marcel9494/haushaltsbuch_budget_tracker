import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../blocs/onboarding_category/onboarding_category_bloc.dart';
import '../../../../core/consts/route_consts.dart';
import '../../../../core/utils/app_flushbar.dart';
import '../../../../core/utils/dialogs/show_add_category_dialog.dart';
import '../../../../data/enums/category_type.dart';
import '../../../../data/enums/onboarding_progressbar_type.dart';
import '../../../../data/models/onboarding_category.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../shared/presentation/widgets/deco/circular_loading_indicator.dart';
import '../../../shared/presentation/widgets/deco/error_text.dart';
import '../widgets/cards/onboarding_info_card.dart';
import '../widgets/chips/onboarding_category_chip_wrap.dart';
import '../widgets/deco/onboarding_progress_bar.dart';
import '../widgets/navigation/onboarding_navigation.dart';
import '../widgets/navigation/onboarding_tab.dart';

/// Erster Onboarding-Schritt: Auswahl der Ausgaben- und Einnahmekategorien.
///
/// Ausgaben und Einnahmen liegen in eigenen Tabs, die Kategorien sind als Chips auswählbar.
class CategoryOnboardingPage extends StatefulWidget {
  const CategoryOnboardingPage({super.key});

  @override
  State<CategoryOnboardingPage> createState() => _CategoryOnboardingPageState();
}

class _CategoryOnboardingPageState extends State<CategoryOnboardingPage> with SingleTickerProviderStateMixin {
  late final TabController _tabController = TabController(length: 2, vsync: this);
  final TextEditingController _categorieNameController = TextEditingController();
  final GlobalKey _expenseAddChipKey = GlobalKey();
  final GlobalKey _incomeAddChipKey = GlobalKey();

  /// Zuletzt geladene Kategorien. Damit bleibt die Seite beim Hinzufügen und bei Fehlern sichtbar.
  List<OnboardingCategory>? _onboardingCategories;

  @override
  void initState() {
    super.initState();
    context.read<OnboardingCategoryBloc>().add(LoadOnboardingCategories(context: context));
  }

  @override
  void dispose() {
    _tabController.dispose();
    _categorieNameController.dispose();
    super.dispose();
  }

  /// Scrollt nach dem Hinzufügen zum Ende der Chip-Liste, damit die neue Kategorie sichtbar ist.
  void _scrollToAddChip(GlobalKey addChipKey) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final targetContext = addChipKey.currentContext;
      if (!mounted || targetContext == null) {
        return;
      }
      Scrollable.ensureVisible(
        targetContext,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOut,
        alignment: 0.5,
      );
    });
  }

  void _selectCategory(List<OnboardingCategory> onboardingCategories, OnboardingCategory onboardingCategory) {
    context.read<OnboardingCategoryBloc>().add(SelectOnboardingCategory(
          onboardingCategories: onboardingCategories,
          updatingOnboardingCategory: onboardingCategory,
        ));
  }

  void _addCategory(List<OnboardingCategory> onboardingCategories, CategoryType categoryType) {
    final addChipKey = categoryType == CategoryType.expense ? _expenseAddChipKey : _incomeAddChipKey;
    showAddCategoryDialog(
      context,
      _categorieNameController,
      (name) async {
        context.read<OnboardingCategoryBloc>().add(AddOnboardingCategory(
              onboardingCategories: onboardingCategories,
              onboardingCategory: OnboardingCategory(categoryName: name, categoryType: categoryType, isSelected: true),
            ));
        _scrollToAddChip(addChipKey);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return BlocConsumer<OnboardingCategoryBloc, OnboardingCategoryState>(
      listener: (context, state) {
        // Fehler beim Hinzufügen oder Auswählen (z. B. doppelte Kategorie) als Hinweis anzeigen,
        // die Auswahl bleibt dabei bearbeitbar.
        if (state is OnboardingCategoryError && _onboardingCategories != null) {
          AppFlushbar.show(context, message: t.translate(state.message));
        }
      },
      builder: (context, state) {
        if (state is OnboardingCategoriesLoaded) {
          _onboardingCategories = state.onboardingCategories;
        }
        final onboardingCategories = _onboardingCategories;
        if (onboardingCategories == null) {
          if (state is OnboardingCategoryError) {
            return Scaffold(body: ErrorText(errorMessage: state.message));
          }
          return const Scaffold(body: CircularLoadingIndicator());
        }

        final List<OnboardingCategory> expenseOnboardingCategories =
            onboardingCategories.where((onboardingCategory) => onboardingCategory.categoryType.name == CategoryType.expense.name).toList();
        final List<OnboardingCategory> incomeOnboardingCategories =
            onboardingCategories.where((onboardingCategory) => onboardingCategory.categoryType.name == CategoryType.income.name).toList();

        return Scaffold(
          appBar: AppBar(
            // Erster Onboarding-Schritt: hier gibt es kein Zurück.
            automaticallyImplyLeading: false,
            title: Text(t.translate('select_categories')),
            bottom: const OnboardingProgressBar(
              progressBar1State: OnboardingProgressbarType.active,
              progressBar2State: OnboardingProgressbarType.notCompleted,
            ),
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12.0, 4.0, 12.0, 4.0),
                child: OnboardingInfoCard(
                  description: t.translate('select_categories_description'),
                  hint: t.translate('change_categories_later'),
                ),
              ),
              TabBar(
                controller: _tabController,
                tabs: <Widget>[
                  OnboardingTab(
                    icon: const Icon(Icons.remove_rounded, size: 20.0),
                    label: t.translate('expenses'),
                  ),
                  OnboardingTab(
                    icon: const Icon(Icons.add_rounded, size: 20.0),
                    label: t.translate('revenue'),
                  ),
                ],
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: <Widget>[
                    _buildCategoryTab(
                      onboardingCategories: onboardingCategories,
                      categories: expenseOnboardingCategories,
                      categoryType: CategoryType.expense,
                      addChipKey: _expenseAddChipKey,
                    ),
                    _buildCategoryTab(
                      onboardingCategories: onboardingCategories,
                      categories: incomeOnboardingCategories,
                      categoryType: CategoryType.income,
                      addChipKey: _incomeAddChipKey,
                    ),
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: const OnboardingNavigation(
            nextRoute: dashboardOnboardingRoute,
            nextButtonText: 'continue',
          ),
        );
      },
    );
  }

  Widget _buildCategoryTab({
    required List<OnboardingCategory> onboardingCategories,
    required List<OnboardingCategory> categories,
    required CategoryType categoryType,
    required GlobalKey addChipKey,
  }) {
    final t = AppLocalizations.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 24.0),
      child: OnboardingCategoryChipWrap(
        categories: categories,
        onCategoryPressed: (category) => _selectCategory(onboardingCategories, category),
        addLabel: t.translate('onboarding_add_category'),
        addChipKey: addChipKey,
        onAddPressed: () => _addCategory(onboardingCategories, categoryType),
      ),
    );
  }
}
