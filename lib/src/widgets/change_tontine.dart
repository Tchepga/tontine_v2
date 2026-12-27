import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../localization/l10n.dart';
import '../providers/event_provider.dart';
import '../providers/loan_provider.dart';
import '../providers/notification_provider.dart';
import '../providers/tontine_provider.dart';
import '../screen/tontine/select_tontine_view.dart';
import '../theme/app_theme.dart';
import '../utils/role_permissions.dart';

/// Les réglages servent au bureau. Une tontine clôturée y montre son bilan,
/// utile à tous.
bool canOpenSettings(TontineProvider provider, int? memberId) =>
    provider.isCurrentTontineClosed ||
    canManageTreasury(provider.rolesInCurrentTontine(memberId));

/// Demande confirmation, puis ouvre le choix d'une autre tontine.
Future<void> changeTontine(BuildContext context) async {
  final provider = context.read<TontineProvider>();
  final current = provider.currentTontine;
  if (current != null) {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.switchTontine2),
        content: Text(l10n.youAreAboutToLeaveAndChoose(current.title)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            style:
                TextButton.styleFrom(foregroundColor: AppColors.textSecondary),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.confirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
  }
  provider.clearCurrentTontineSelection(
    eventProvider: context.read<EventProvider>(),
    loanProvider: context.read<LoanProvider>(),
    notificationProvider: context.read<NotificationProvider>(),
  );
  Navigator.of(context)
      .pushNamedAndRemoveUntil(SelectTontineView.routeName, (route) => false);
}
