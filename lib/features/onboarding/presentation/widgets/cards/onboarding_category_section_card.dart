import 'package:flutter/material.dart';

import '../../../../../data/models/onboarding_category.dart';
import '../../../../../l10n/app_localizations.dart';
import '../chips/onboarding_add_chip.dart';
import '../chips/onboarding_category_chip.dart';

/// Karte mit allen Kategorien einer Kategorieart (Ausgaben oder Einnahmen) als auswählbare Chips.
///
/// Im Kopf steht, wie viele Kategorien ausgewählt sind. Über den letzten Chip
/// lässt sich eine eigene Kategorie dieser Art hinzufügen.
class OnboardingCategorySectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<OnboardingCategory> categories;
  final ValueChanged<OnboardingCategory> onCategoryPressed;
  final String addLabel;
  final VoidCallback onAddPressed;

  /// Key des Hinzufügen-Chips, damit die Seite nach dem Hinzufügen dorthin scrollen kann.
  final Key? addChipKey;

  const OnboardingCategorySectionCard({
    super.key,
    required this.title,
    required this.icon,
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

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16.0, 14.0, 16.0, 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.cyanAccent),
                const SizedBox(width: 8.0),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 8.0),
                Text(
                  t
                      .translate('onboarding_selected_of_total')
                      .replaceAll('{selected}', '$selectedCount')
                      .replaceAll('{total}', '${categories.length}'),
                  style: const TextStyle(color: Colors.white54, fontSize: 13.0),
                ),
              ],
            ),
            const SizedBox(height: 12.0),
            Wrap(
              spacing: 8.0,
              runSpacing: 4.0,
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
          ],
        ),
      ),
    );
  }
}
