import 'package:flutter/material.dart';

// Gemeinsame Gestaltungswerte der Onboarding-Komponenten.
// Abgestimmt auf das dunkle Theme der App mit Cyan als Akzentfarbe.

/// Eckenradius für Karten und größere Flächen.
const double onboardingCardRadius = 16.0;

/// Eckenradius für Chips und Buttons.
const double onboardingControlRadius = 12.0;

/// Dauer für Farb- und Zustandswechsel (z. B. beim Auswählen).
const Duration onboardingStateChangeDuration = Duration(milliseconds: 200);

/// Hintergrund einer neutralen Fläche (Weiß mit 6 % Deckkraft).
const Color onboardingSurfaceColor = Color(0x0FFFFFFF);

/// Rahmen einer neutralen Fläche (Weiß mit 12 % Deckkraft).
const Color onboardingBorderColor = Color(0x1FFFFFFF);

/// Hintergrund einer ausgewählten Fläche (Cyan mit 14 % Deckkraft).
const Color onboardingSelectedSurfaceColor = Color(0x2418FFFF);

/// Rahmen einer ausgewählten Fläche (Cyan mit 80 % Deckkraft).
const Color onboardingSelectedBorderColor = Color(0xCC18FFFF);
