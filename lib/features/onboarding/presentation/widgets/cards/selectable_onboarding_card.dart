import 'package:flutter/material.dart';

import '../../../../../core/consts/animation_consts.dart';
import '../../../../../core/styles/onboarding_style_consts.dart';

/// Auswählbare Karte (z. B. für Konten) im Onboarding.
///
/// Ausgewählte Karten werden in der Akzentfarbe getönt und umrandet, der Wechsel ist animiert.
class SelectableOnboardingCard extends StatelessWidget {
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
    final borderRadius = BorderRadius.circular(16.0);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Semantics(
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
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
                child: Row(
                  children: [
                    AnimatedSwitcher(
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
                              size: 22.0,
                            )
                          : const Icon(
                              Icons.radio_button_unchecked_rounded,
                              key: ValueKey('unchecked'),
                              color: Colors.white38,
                              size: 22.0,
                            ),
                    ),
                    const SizedBox(width: 12.0),
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          fontSize: 15.0,
                          fontWeight: FontWeight.w500,
                          color: isSelected ? Colors.white : Colors.white70,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
