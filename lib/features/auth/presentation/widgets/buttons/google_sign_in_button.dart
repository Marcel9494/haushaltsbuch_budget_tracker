import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../../blocs/auth/auth_bloc.dart';
import '../../../../../blocs/auth/auth_event.dart';
import '../../../../../blocs/auth/auth_state.dart';
import '../../../../../core/utils/app_flushbar.dart';
import '../../../../../core/utils/app_theme_colors.dart';
import '../../../../../core/utils/dialogs/show_terms_of_use_dialog.dart';
import '../../../../../data/enums/auth_action_type.dart';
import '../../../../../l10n/app_localizations.dart';

/// Google-Button für die Authentifizierung.
///
/// Das Google-Logo steht immer ganz links, der Text bleibt mittig im Button.
/// Farben entsprechen dem sekundären AuthLoadingButton (z. B. "Weiter als Gast").
class GoogleSignInButton extends StatelessWidget {
  static const double _defaultHeight = 48.0;
  static const double _logoSize = 20.0;
  static const double _horizontalPadding = 16.0;
  static const String _googleLogoAsset = 'assets/icons/google_logo.svg';

  final String text;
  final bool upgradeAccount;

  /// Höhe des Buttons, der Button nimmt immer die volle Breite ein.
  final double? height;

  const GoogleSignInButton({
    super.key,
    required this.text,
    this.upgradeAccount = false,
    this.height,
  });

  AuthActionType get _action => upgradeAccount ? AuthActionType.googleIdentityLink : AuthActionType.googleSignIn;

  Future<void> _onPressed(BuildContext context) async {
    final authBloc = context.read<AuthBloc>();
    if (upgradeAccount) {
      authBloc.add(const AuthGoogleIdentityLinkRequested());
      return;
    }

    final accepted = await showTermsOfUseDialog(context);
    if (!accepted) {
      return;
    }
    authBloc.add(const AuthGoogleSignInRequested());
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    final theme = Theme.of(context);
    // Gleiche Farben wie der sekundäre AuthLoadingButton ("Weiter als Gast"), damit beide Buttons zusammenpassen.
    final backgroundColor = theme.isDark ? Colors.white.withValues(alpha: 0.08) : theme.colorScheme.surfaceContainerHighest;
    final foregroundColor = theme.colorScheme.onSurface;

    final button = SizedBox(
      width: double.infinity,
      height: height ?? _defaultHeight,
      child: OutlinedButton(
        onPressed: () => _onPressed(context),
        style: OutlinedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
          side: BorderSide.none,
          elevation: 0.0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
          padding: const EdgeInsets.symmetric(horizontal: _horizontalPadding),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: SvgPicture.asset(
                _googleLogoAsset,
                width: _logoSize,
                height: _logoSize,
              ),
            ),
            // Seitlicher Abstand, damit ein langer Text nie unter das Logo läuft.
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: _logoSize + 12.0),
              child: Text(
                text,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: foregroundColor,
                  fontSize: 16.0,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (previous, current) => current is AuthFailure && current.action == _action,
      listener: (context, state) {
        if (state is AuthFailure) {
          AppFlushbar.show(context, message: t.translate(state.message));
        }
      },
      child: button,
    );
  }
}
