import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

import '../../../../blocs/onboarding_category/onboarding_category_bloc.dart';
import '../../../../core/consts/animation_consts.dart';
import '../../../../core/consts/route_consts.dart';
import '../../../../core/utils/app_flushbar.dart';
import '../../../../core/utils/dialogs/show_add_category_dialog.dart';
import '../../../../data/enums/category_type.dart';
import '../../../../data/enums/onboarding_progressbar_type.dart';
import '../../../../data/models/onboarding_category.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../shared/presentation/widgets/deco/circular_loading_indicator.dart';
import '../../../shared/presentation/widgets/deco/error_text.dart';
import '../widgets/cards/onboarding_category_section_card.dart';
import '../widgets/cards/onboarding_info_card.dart';
import '../widgets/deco/onboarding_progress_bar.dart';
import '../widgets/navigation/onboarding_navigation.dart';

/// Erster Onboarding-Schritt: Auswahl der Ausgaben- und Einnahmekategorien über Chips.
class CategoryOnboardingPage extends StatefulWidget {
  const CategoryOnboardingPage({super.key});

  @override
  State<CategoryOnboardingPage> createState() => _CategoryOnboardingPageState();
}

class _CategoryOnboardingPageState extends State<CategoryOnboardingPage> {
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

  /// Scrollt nach dem Hinzufügen zum Ende der passenden Chip-Liste, damit die neue Kategorie sichtbar ist.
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
          body: AnimationLimiter(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(12.0, 4.0, 12.0, 12.0),
              children: AnimationConfiguration.toStaggeredList(
                duration: const Duration(milliseconds: listAnimationDurationInMs),
                childAnimationBuilder: (child) => SlideAnimation(
                  verticalOffset: 40.0,
                  child: FadeInAnimation(child: child),
                ),
                children: [
                  OnboardingInfoCard(
                    description: t.translate('select_categories_description'),
                    hint: t.translate('change_categories_later'),
                  ),
                  OnboardingCategorySectionCard(
                    title: t.translate('expenses'),
                    icon: Icons.remove_rounded,
                    categories: expenseOnboardingCategories,
                    onCategoryPressed: (category) => _selectCategory(onboardingCategories, category),
                    addLabel: t.translate('onboarding_add_category'),
                    addChipKey: _expenseAddChipKey,
                    onAddPressed: () => _addCategory(onboardingCategories, CategoryType.expense),
                  ),
                  OnboardingCategorySectionCard(
                    title: t.translate('revenue'),
                    icon: Icons.add_rounded,
                    categories: incomeOnboardingCategories,
                    onCategoryPressed: (category) => _selectCategory(onboardingCategories, category),
                    addLabel: t.translate('onboarding_add_category'),
                    addChipKey: _incomeAddChipKey,
                    onAddPressed: () => _addCategory(onboardingCategories, CategoryType.income),
                  ),
                ],
              ),
            ),
          ),
          bottomNavigationBar: const OnboardingNavigation(
            nextRoute: dashboardOnboardingRoute,
            nextButtonText: 'continue',
          ),
        );
      },
    );
  }
}
