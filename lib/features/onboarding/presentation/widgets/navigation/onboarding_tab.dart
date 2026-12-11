import 'package:flutter/material.dart';

/// Inhalt eines Tabs auf den Onboardingseiten: Icon und Beschriftung nebeneinander,
/// wie bei den Tabs der restlichen App.
class OnboardingTab extends StatelessWidget {
  final Widget icon;
  final String label;

  const OnboardingTab({
    super.key,
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          icon,
          const SizedBox(width: 8.0),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
