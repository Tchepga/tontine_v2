import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../localization/l10n.dart';
import '../../../providers/models/member.dart';
import '../../../providers/tontine_provider.dart';
import '../../../widgets/app_card.dart';

/// Vrai si l'ajout peut continuer : membre non signalé ailleurs, ou président
/// averti qui confirme.
Future<bool> confirmReportedMember(BuildContext context, Member member) async {
  final username = member.user?.username;
  if (username == null) return true;
  final warning =
      await context.read<TontineProvider>().memberWarning(username);
  if (warning.isEmpty) return true;
  if (!context.mounted) return false;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      icon: const Icon(Icons.flag),
      title: Text(warning.limited
          ? l10n.profileNotChecked
          : l10n.memberReportedElsewhere(memberName(member))),
      scrollable: true,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Text([
            if (warning.reports > 0) l10n.reportCount(warning.reports),
            if (warning.excluded) l10n.excludedElsewhere,
            if (warning.sanctioned) l10n.sanctionedElsewhere,
            if (warning.limited) l10n.tooManyProfileChecks,
          ].join('\n')),
          if (!warning.limited) Text(l10n.warningNotVerified),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialog, true),
          child: Text(l10n.addAnyway),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialog, false),
          child: Text(l10n.doNotAdd),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
