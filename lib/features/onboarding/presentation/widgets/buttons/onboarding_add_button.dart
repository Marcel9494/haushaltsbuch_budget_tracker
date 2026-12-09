import 'package:flutter/material.dart';

import '../../../../../core/consts/onboarding_style_consts.dart';

/// Breiter Button zum Anlegen eines weiteren Eintrags (z. B. eines Kontos) im Onboarding.
class OnboardingAddButton extends StatelessWidget {
  static const double _height = 48.0;

  final String text;
  final VoidCallback? onPressed;

  const OnboardingAddButton({
    super.key,
    required this.text,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: _height,
      child: TextButton.icon(
        onPressed: onPressed,
        icon: const Icon(Icons.add_rounded, size: 20.0),
        label: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        style: TextButton.styleFrom(
          foregroundColor: Colors.cyanAccent,
          backgroundColor: Colors.cyanAccent.withAlpha(15),
          textStyle: const TextStyle(fontSize: 15.0, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(onboardingControlRadius),
            side: BorderSide(color: Colors.cyanAccent.withAlpha(80)),
          ),
        ),
      ),
    );
  }
}
