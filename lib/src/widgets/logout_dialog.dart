import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/event_provider.dart';
import '../providers/loan_provider.dart';
import '../providers/notification_provider.dart';
import '../providers/tontine_provider.dart';
import '../screen/login_view.dart';
import '../theme/app_theme.dart';

/// Demande confirmation, puis ferme la session et revient à la connexion.
Future<void> confirmLogout(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Se déconnecter ?'),
      content: const Text(
        'Vous devrez saisir votre mot de passe pour revenir.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Annuler'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          style: FilledButton.styleFrom(backgroundColor: AppColors.error),
          child: const Text('Se déconnecter'),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;

  context.read<TontineProvider>().clearCurrentTontineSelection(
        eventProvider: context.read<EventProvider>(),
        loanProvider: context.read<LoanProvider>(),
        notificationProvider: context.read<NotificationProvider>(),
      );
  context.read<AuthProvider>().logout();
  Navigator.of(context).pushNamedAndRemoveUntil(
    LoginView.routeName,
    (route) => false,
  );
}
