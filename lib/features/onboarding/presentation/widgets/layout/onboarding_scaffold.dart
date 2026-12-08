import 'package:flutter/material.dart';

import '../../../../../core/consts/animation_consts.dart';
import '../../../../../core/widgets/accent_glow_background.dart';

/// Gemeinsames Grundgerüst der Onboardingseiten im Stil der Authentifizierungsseiten.
///
/// - dezenter Farbverlauf im Hintergrund
/// - Inhalt in der Breite begrenzt, damit er auch auf Tablets gut lesbar bleibt
/// - sanftes Einblenden beim Öffnen der Seite
class OnboardingScaffold extends StatefulWidget {
  /// Seitlicher Abstand, den alle Bereiche der Onboardingseiten einhalten.
  static const double horizontalPadding = 20.0;

  final Widget child;

  const OnboardingScaffold({
    super.key,
    required this.child,
  });

  @override
  State<OnboardingScaffold> createState() => _OnboardingScaffoldState();
}

class _OnboardingScaffoldState extends State<OnboardingScaffold> with SingleTickerProviderStateMixin {
  static const double _maxContentWidth = 560.0;

  late final AnimationController _entranceController;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: fadeInAnimationDurationInMs),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeOut,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0.0, 0.02),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: Curves.easeOutCubic,
      ),
    );

    Future.delayed(const Duration(milliseconds: fadeInAnimationDelayInMs), () {
      if (mounted) {
        _entranceController.forward();
      }
    });
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const AccentGlowBackground(),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _maxContentWidth),
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: widget.child,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
