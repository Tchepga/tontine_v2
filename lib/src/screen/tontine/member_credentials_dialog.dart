import '../../localization/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../utils/dialog_utils.dart';

/// Affiche une seule fois les identifiants d'un membre qui vient d'être créé.
Future<void> showMemberCredentialsDialog(
  BuildContext context, {
  required String username,
  required String password,
}) async {
  await showAppDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) {
      return AlertDialog(
        title: Text(l10n.temporarySignInDetails),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.giveTheseDetailsToTheMemberIn,
            ),
            const SizedBox(height: 16),
            SelectableText(l10n.user(username)),
            const SizedBox(height: 8),
            SelectableText(l10n.password3(password)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Clipboard.setData(
                ClipboardData(
                  text: l10n.userPassword(username, password),
                ),
              );
              showAppSnackBar(
                ctx,
                message: l10n.signInDetailsCopied,
              );
            },
            child: Text(l10n.copy),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('OK'),
          ),
        ],
      );
    },
  );
}
