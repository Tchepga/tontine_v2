import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../localization/l10n.dart';

/// E-mail vers l'assistance, la même adresse que la politique de
/// confidentialité.
class SupportMail {
  SupportMail._();

  static const address = 'ptchepga@gmail.com';

  static Uri uri(String subject, String body) => Uri.parse(
    'mailto:$address?subject=${Uri.encodeComponent(subject)}'
    '&body=${Uri.encodeComponent(body)}',
  );

  /// Sans application de messagerie, affiche l'adresse et le message à copier.
  static Future<void> open(
    BuildContext context, {
    required String subject,
    String body = '',
  }) async {
    var opened = false;
    try {
      opened = await launchUrl(uri(subject, body));
    } catch (_) {
      opened = false;
    }
    if (opened || !context.mounted) return;

    final message = [subject, if (body.isNotEmpty) body].join('\n\n');
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.writeToUs),
        content: SingleChildScrollView(
          child: SelectableText(
            '${l10n.noMailAppWriteTo(address)}\n\n$message',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.closeWindow),
          ),
          FilledButton(
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              Navigator.pop(context);
              await Clipboard.setData(
                ClipboardData(text: '$address\n\n$message'),
              );
              messenger.showSnackBar(
                SnackBar(content: Text(l10n.messageCopied)),
              );
            },
            child: Text(l10n.copyTheMessage),
          ),
        ],
      ),
    );
  }
}
