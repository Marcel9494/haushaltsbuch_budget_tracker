import 'package:flutter/material.dart';

/// Auswählbare Karte (z. B. für Konten) im Stil der Listenkarten der restlichen App.
///
/// Ausgewählte Karten bekommen wie die Dashboard-Kacheln einen Rahmen in der Akzentfarbe.
class SelectableOnboardingCard extends StatelessWidget {
  static const double _borderRadius = 12.0;

  final String title;
  final bool isSelected;
  final VoidCallback onPressed;

  const SelectableOnboardingCard({
    super.key,
    required this.title,
    required this.isSelected,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_borderRadius),
        side: BorderSide(
          color: isSelected ? Colors.cyanAccent : Colors.transparent,
          width: 1.2,
        ),
      ),
      child: ListTile(
        onTap: onPressed,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(_borderRadius)),
        title: Text(title),
        leading: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          transitionBuilder: (child, animation) {
            return FadeTransition(
              opacity: animation,
              child: ScaleTransition(
                scale: CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeOutBack,
                ),
                child: child,
              ),
            );
          },
          child: isSelected
              ? const Icon(
                  Icons.check_circle_rounded,
                  key: ValueKey('check'),
                  color: Colors.cyanAccent,
                )
              : const Icon(
                  Icons.radio_button_unchecked_rounded,
                  key: ValueKey('unchecked'),
                  color: Colors.white38,
                ),
        ),
      ),
    );
  }
}
