import 'package:flutter/material.dart';

import '../../../../../core/consts/route_consts.dart';
import '../../../../../l10n/app_localizations.dart';

/// Zeigt einen Hinweis, wenn der Link zum Zurücksetzen des Passworts abgelaufen
/// oder ungültig ist (Supabase error_code=otp_expired), und bietet an, direkt
/// einen neuen Link anzufordern.
Future<void> showPasswordResetLinkExpiredDialog(BuildContext context) async {
  final t = AppLocalizations.of(context);
  final bool? requestNewLink = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(t.translate('auth_password_reset_link_expired_title')),
      content: Text(t.translate('auth_password_reset_link_expired_description')),
      actions: [
        TextButton(
          style: TextButton.styleFrom(foregroundColor: Colors.grey),
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(t.translate('cancel')),
        ),
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(t.translate('auth_password_reset_request_new_link')),
        ),
      ],
    ),
  );
  if (requestNewLink == true && context.mounted) {
    Navigator.of(context).pushNamed(forgotPasswordRoute);
  }
}
