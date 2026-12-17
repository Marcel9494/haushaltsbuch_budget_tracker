import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/app_localizations.dart';
import 'app_flushbar.dart';

const String homepageUrl = 'https://geirhos-software.de';

Future<void> openHomepage(BuildContext context) async {
  final t = AppLocalizations.of(context);
  bool launched = false;

  try {
    launched = await launchUrl(Uri.parse(homepageUrl), mode: LaunchMode.externalApplication);
  } catch (_) {
    launched = false;
  }

  if (!launched && context.mounted) {
    AppFlushbar.show(context, message: t.translate('settings_homepage_open_error'));
  }
}
