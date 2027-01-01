import 'package:flutter/material.dart';

import '../localization/l10n.dart';
import '../providers/models/member.dart';
import '../services/hidden_members.dart';
import '../theme/app_theme.dart';
import '../utils/support_mail.dart';
import 'app_card.dart';

/// « Signaler » et « Masquer », dans la fenêtre de détail d'un événement ou
/// d'un rapport.
class ContentActions extends StatelessWidget {
  /// Nom du type de contenu, par exemple « Événement ».
  final String type;
  final int contentId;
  final int? tontineId;
  final Member author;
  final int? accountId;

  const ContentActions({
    super.key,
    required this.type,
    required this.contentId,
    required this.tontineId,
    required this.author,
    required this.accountId,
  });

  Future<void> _report(BuildContext context) async {
    final reason = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(l10n.whyReportThisContent),
        children: [
          for (final reason in [
            l10n.reasonOffensive,
            l10n.reasonHarassment,
            l10n.reasonFalse,
            l10n.reasonOther,
          ])
            SimpleDialogOption(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              onPressed: () => Navigator.pop(context, reason),
              child: Text(reason),
            ),
        ],
      ),
    );
    if (reason == null || !context.mounted) return;
    await SupportMail.open(
      context,
      subject: l10n.reportMailSubject,
      body: l10n.reportMailBody(type, contentId, tontineId ?? '-', reason),
    );
  }

  Future<void> _hide(BuildContext context) async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final name = memberName(author);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.hideContentOf(name)),
        content: SingleChildScrollView(child: Text(l10n.hideContentDetails)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.hide),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    navigator.pop();
    await HiddenMembers.instance.hide(accountId!, author);
    messenger.showSnackBar(SnackBar(content: Text(l10n.contentHidden(name))));
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      children: [
        TextButton.icon(
          onPressed: () => _report(context),
          icon: const Icon(Icons.flag_outlined),
          label: Text(l10n.reportContent),
          style: TextButton.styleFrom(foregroundColor: AppColors.error),
        ),
        if (HiddenMembers.instance.canHide(accountId, author))
          TextButton.icon(
            onPressed: () => _hide(context),
            icon: const Icon(Icons.visibility_off_outlined),
            label: Text(l10n.hideThisMembersContent),
          ),
      ],
    );
  }
}
