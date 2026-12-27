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
        title: const Text('Identifiants temporaires'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Communiquez ces identifiants au membre de façon sécurisée. '
              'Ils ne seront plus réaffichés.',
            ),
            const SizedBox(height: 16),
            SelectableText('Utilisateur : $username'),
            const SizedBox(height: 8),
            SelectableText('Mot de passe : $password'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Clipboard.setData(
                ClipboardData(
                  text: 'Utilisateur : $username\nMot de passe : $password',
                ),
              );
              showAppSnackBar(
                ctx,
                message: 'Identifiants copiés',
              );
            },
            child: const Text('Copier'),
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
