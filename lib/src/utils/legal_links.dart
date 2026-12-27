import '../localization/l10n.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Pages légales publiques, déclarées aussi dans App Store Connect et la
/// Play Console : garder les mêmes adresses partout.
class LegalLinks {
  LegalLinks._();

  static final Uri privacyPolicy =
      Uri.parse('https://devcoorp.net/thoua/confidentialite.html');

  static Future<void> openPrivacyPolicy(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    var opened = false;
    try {
      opened = await launchUrl(
        privacyPolicy,
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      opened = false;
    }
    if (!opened) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.pageAvailableAt(privacyPolicy))),
      );
    }
  }
}
