import 'package:flutter/material.dart';

/// Inhalt eines Tabs in der [OnboardingTabBar]: Icon und Beschriftung nebeneinander.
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
      padding: const EdgeInsets.symmetric(vertical: 10.0),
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
