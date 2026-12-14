import 'package:app_links/app_links.dart';

import '../consts/deep_link_consts.dart';

class DeepLinkHelper {
  DeepLinkHelper._();

  /// Prüft, ob die App zuletzt über den Passwort-Reset-Link geöffnet wurde.
  ///
  /// Supabase meldet einen abgelaufenen oder ungültigen Link nur als Fehler
  /// (error_code=otp_expired), ohne den Link selbst mitzugeben. Über den zuletzt
  /// empfangenen Deep Link lässt sich unterscheiden, ob der Fehler vom
  /// Passwort-Reset oder z. B. von der E-Mail Änderung stammt.
  static Future<bool> isLatestLinkPasswordReset() async {
    try {
      final AppLinks appLinks = AppLinks();
      final Uri? latestLink = await appLinks.getLatestLink() ?? await appLinks.getInitialLink();
      if (latestLink == null) {
        return false;
      }
      final Uri passwordResetUri = Uri.parse(passwordResetRedirectUrl);
      return latestLink.scheme == passwordResetUri.scheme && latestLink.host == passwordResetUri.host;
    } catch (_) {
      return false;
    }
  }
}
