import 'package:flutter/material.dart';

import '../../../../../core/consts/animation_consts.dart';
import '../../../../../core/styles/onboarding_style_consts.dart';

/// Auswählbarer Chip für eine Kategorie im Onboarding.
///
/// Der Chip ist im ausgewählten und nicht ausgewählten Zustand exakt gleich breit:
/// Das Icon ist immer vorhanden (leerer Kreis bzw. Haken), Schriftstärke und Rahmenbreite
/// bleiben gleich, es wechseln nur die Farben. So bleiben alle Chips beim Antippen an ihrer Position.
class OnboardingCategoryChip extends StatelessWidget {
  static const double _iconSize = 18.0;

  final String label;
  final bool isSelected;
  final VoidCallback onPressed;

  const OnboardingCategoryChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(12.0);

    return Semantics(
      button: true,
      selected: isSelected,
      child: AnimatedContainer(
        duration: Duration(milliseconds: onboardingStateChangeDuration),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: isSelected ? onboardingSelectedSurfaceColor : onboardingSurfaceColor,
          borderRadius: borderRadius,
          border: Border.all(color: isSelected ? onboardingSelectedBorderColor : onboardingBorderColor),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onPressed,
            borderRadius: borderRadius,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 9.0),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox.square(
                    dimension: _iconSize,
                    child: AnimatedSwitcher(
                      duration: Duration(milliseconds: onboardingStateChangeDuration),
                      transitionBuilder: (child, animation) => ScaleTransition(scale: animation, child: child),
                      child: isSelected
                          ? const Icon(
                              Icons.check_circle_rounded,
                              key: ValueKey('selected'),
                              color: Colors.cyanAccent,
                              size: _iconSize,
                            )
                          : const Icon(
                              Icons.radio_button_unchecked_rounded,
                              key: ValueKey('unselected'),
                              color: Colors.white38,
                              size: _iconSize,
                            ),
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  AnimatedDefaultTextStyle(
                    duration: Duration(milliseconds: onboardingStateChangeDuration),
                    style: TextStyle(
                      fontSize: 14.0,
                      fontWeight: FontWeight.w500,
                      color: isSelected ? Colors.white : Colors.white70,
                    ),
                    child: Text(label),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
