import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

import '../../../../../core/consts/animation_consts.dart';
import '../../../../../data/models/onboarding_category.dart';
import '../../../../../l10n/app_localizations.dart';
import 'onboarding_add_chip.dart';
import 'onboarding_category_chip.dart';

/// Alle Kategorien einer Kategorieart (Ausgaben oder Einnahmen) als auswählbare Chips.
///
/// Darüber steht, wie viele Kategorien ausgewählt sind. Der letzte Chip legt
/// eine eigene Kategorie dieser Art an.
class OnboardingCategoryChipWrap extends StatelessWidget {
  final List<OnboardingCategory> categories;
  final ValueChanged<OnboardingCategory> onCategoryPressed;
  final String addLabel;
  final VoidCallback onAddPressed;

  /// Key des Hinzufügen-Chips, damit die Seite nach dem Hinzufügen dorthin scrollen kann.
  final Key? addChipKey;

  const OnboardingCategoryChipWrap({
    super.key,
    required this.categories,
    required this.onCategoryPressed,
    required this.addLabel,
    required this.onAddPressed,
    this.addChipKey,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final int selectedCount = categories.where((category) => category.isSelected).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          t
              .translate('onboarding_selected_of_total')
              .replaceAll('{selected}', '$selectedCount')
              .replaceAll('{total}', '${categories.length}'),
          style: const TextStyle(color: Colors.white54, fontSize: 13.0, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 12.0),
        AnimationLimiter(
          child: Wrap(
            spacing: 8.0,
            runSpacing: 8.0,
            children: AnimationConfiguration.toStaggeredList(
              duration: const Duration(milliseconds: listAnimationDurationInMs),
              childAnimationBuilder: (child) => ScaleAnimation(
                scale: 0.9,
                child: FadeInAnimation(child: child),
              ),
              children: [
                for (final category in categories)
                  OnboardingCategoryChip(
                    key: ValueKey('${category.categoryType.name}_${category.categoryName}'),
                    label: category.categoryName,
                    isSelected: category.isSelected,
                    onPressed: () => onCategoryPressed(category),
                  ),
                OnboardingAddChip(
                  key: addChipKey,
                  label: addLabel,
                  onPressed: onAddPressed,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
