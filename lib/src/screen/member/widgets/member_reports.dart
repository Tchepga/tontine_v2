import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../localization/l10n.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/models/member.dart';
import '../../../providers/models/member_report.dart';
import '../../../providers/tontine_provider.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/submit_guard.dart';
import '../../../widgets/app_card.dart';
import '../../services/dto/member_report_dto.dart';

const _noteStyle = TextStyle(fontSize: 14, color: AppColors.textSecondary);

/// Qui lira le signalement : dit avant d'écrire. Une exclusion est toujours
/// grave.
String _note(BuildContext context, ReportReason? reason, bool excluded) =>
    context.read<TontineProvider>().memberReportsShared &&
            (excluded || reason == null || reason.isSerious)
        ? l10n.reportsSharedNote
        : l10n.reportsVisibleToCommitteeOnly;

Future<void> _showSheet(BuildContext context, Widget child) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (context) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
            16, 0, 16, 24 + MediaQuery.viewInsetsOf(context).bottom),
        child: child,
      ),
    );

/// Signalements en cours : ceux de [member], ou tous, anciens membres compris.
Future<void> showMemberReports(BuildContext context, {Member? member}) =>
    _showSheet(context, _ReportList(member));

Future<void> showMemberReportForm(BuildContext context, Member member) =>
    _showSheet(context, _ReportForm(member));

/// Motif et explication, communs au signalement et à l'exclusion.
class _ReasonFields extends StatelessWidget {
  final ReportReason? reason;
  final TextEditingController description;
  final ValueChanged<ReportReason?> onReason;
  final bool excluded;
  const _ReasonFields(this.reason, this.description, this.onReason,
      {this.excluded = false});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          DropdownButtonFormField<ReportReason>(
            initialValue: reason,
            isExpanded: true,
            decoration: InputDecoration(labelText: l10n.reportReason),
            items: [
              for (final r in ReportReason.values)
                if (r != ReportReason.SANCTION)
                  DropdownMenuItem(value: r, child: Text(r.displayName)),
            ],
            onChanged: onReason,
            validator: (value) => value == null ? l10n.chooseAReason : null,
          ),
          TextFormField(
            controller: description,
            maxLength: 500,
            minLines: 2,
            maxLines: 4,
            decoration: InputDecoration(labelText: l10n.reportExplanation),
            validator: (text) => reason == ReportReason.OTHER &&
                    (text ?? '').trim().isEmpty
                ? l10n.explainTheReason
                : null,
          ),
          Text(_note(context, reason, excluded), style: _noteStyle),
        ],
      );
}

class _ReportForm extends StatefulWidget {
  final Member member;
  const _ReportForm(this.member);

  @override
  State<_ReportForm> createState() => _ReportFormState();
}

class _ReportFormState extends State<_ReportForm> {
  final _formKey = GlobalKey<FormState>();
  final _guard = SubmitGuard();
  final _description = TextEditingController();
  ReportReason? _reason;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() => _guard.run(() async {
        if (!_formKey.currentState!.validate()) return;
        final messenger = ScaffoldMessenger.of(context);
        final navigator = Navigator.of(context);
        setState(() {
          _saving = true;
          _error = null;
        });
        try {
          await context.read<TontineProvider>().reportMember(
                widget.member.id!,
                MemberReportDto(
                    reason: _reason!, description: _description.text),
              );
          if (!mounted) return;
          navigator.pop();
          messenger.showSnackBar(SnackBar(
            content: Text(l10n.memberReportSaved),
            backgroundColor: AppColors.success,
          ));
        } catch (e) {
          if (mounted) setState(() => _error = errorText(e));
        } finally {
          if (mounted) setState(() => _saving = false);
        }
      });

  @override
  Widget build(BuildContext context) => Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            CardTitle(l10n.reportMemberNamed(memberName(widget.member))),
            _ReasonFields(_reason, _description,
                (value) => setState(() => _reason = value)),
            if (_error != null)
              Text(_error!, style: const TextStyle(color: AppColors.error)),
            FilledButton(
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48)),
              child: Text(l10n.saveReport),
            ),
          ],
        ),
      );
}

class _ReportList extends StatefulWidget {
  final Member? member;
  const _ReportList(this.member);

  @override
  State<_ReportList> createState() => _ReportListState();
}

class _ReportListState extends State<_ReportList> {
  String? _error;

  Future<void> _withdraw(MemberReport report) async {
    final provider = context.read<TontineProvider>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        content: Text(l10n.withdrawReportQuestion(memberName(report.member))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(l10n.keep),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(l10n.withdrawReport),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _decide(() => provider.withdrawMemberReport(report.id));
  }

  Future<void> _decide(Future<void> Function() action) async {
    setState(() => _error = null);
    try {
      await action();
    } catch (e) {
      if (mounted) setState(() => _error = errorText(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TontineProvider>();
    final me = context.watch<AuthProvider>().currentUser?.id;
    final member = widget.member;
    final canWrite = provider.canWriteToCurrentTontine;
    final reports = [
      for (final r in provider.memberReports ?? const <MemberReport>[])
        if (member == null || r.member.id == member.id) r,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CardTitle(member == null ? l10n.memberReports : memberName(member)),
        const SizedBox(height: 4),
        Text(
            provider.memberReportsShared
                ? l10n.seriousReportsSharedNote
                : l10n.reportsVisibleToCommitteeOnly,
            style: _noteStyle),
        const SizedBox(height: 8),
        if (reports.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(l10n.noMemberReports),
          ),
        for (final r in reports) ...[
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(member == null
                ? '${memberName(r.member)} : ${r.reason.displayName}'
                : r.reason.displayName),
            subtitle: Text([
              ?r.description,
              l10n.reportedByOn(memberName(r.author), formatDate(r.createdAt)),
              if (r.excluded) l10n.removedFromTheTontine,
              if (r.contestation != null) l10n.contestedBy(r.contestation!),
              if (r.maintained) l10n.reportMaintained,
            ].join('\n')),
            // Possible aussi sur une tontine clôturée, pas pour soi-même.
            trailing: r.member.id != me
                ? IconButton(
                    tooltip: l10n.withdrawReport,
                    onPressed: () => _withdraw(r),
                    icon: const Icon(Icons.undo),
                  )
                : null,
          ),
          if (r.contestation != null && !r.maintained && r.member.id != me)
            if (r.author.id == me)
              Text(l10n.anotherCommitteeMemberMustAnswer, style: _noteStyle)
            else
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton(
                onPressed: () =>
                    _decide(() => provider.maintainMemberReport(r.id)),
                child: Text(l10n.maintainReport),
              ),
            ),
        ],
        if (_error != null)
          Text(_error!, style: const TextStyle(color: AppColors.error)),
        if (member != null && member.id != me && canWrite)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: FilledButton(
              onPressed: () => showMemberReportForm(context, member),
              style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48)),
              child: Text(l10n.reportAgain),
            ),
          ),
      ],
    );
  }
}

/// Sous le nom du membre : « Signaler », ou le nombre de signalements.
class MemberReportButton extends StatelessWidget {
  final Member member;
  const MemberReportButton(this.member, {super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TontineProvider>();
    final me = context.watch<AuthProvider>().currentUser?.id;
    final reports = provider.memberReports;
    if (reports == null) return const SizedBox.shrink();
    final count = reports.where((r) => r.member.id == member.id).length;
    if (count == 0 &&
        (member.id == me || !provider.canWriteToCurrentTontine)) {
      return const SizedBox.shrink();
    }
    return TextButton.icon(
      onPressed: () => count == 0
          ? showMemberReportForm(context, member)
          : showMemberReports(context, member: member),
      style: TextButton.styleFrom(
        padding: EdgeInsets.zero,
        alignment: Alignment.centerLeft,
        foregroundColor:
            count == 0 ? AppColors.textSecondary : AppColors.error,
      ),
      icon: Icon(count == 0 ? Icons.outlined_flag : Icons.flag, size: 18),
      label: Text(count == 0 ? l10n.reportMember : l10n.reportCount(count)),
    );
  }
}

/// Confirmation du retrait d'un membre, avec un signalement facultatif.
/// Renvoie `true` si le membre a été retiré.
class RemoveMemberDialog extends StatefulWidget {
  final Member member;
  final int tontineId;
  const RemoveMemberDialog(this.member, this.tontineId, {super.key});

  @override
  State<RemoveMemberDialog> createState() => _RemoveMemberDialogState();
}

class _RemoveMemberDialogState extends State<RemoveMemberDialog> {
  final _formKey = GlobalKey<FormState>();
  final _guard = SubmitGuard();
  final _description = TextEditingController();
  ReportReason? _reason;
  bool _report = false;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  Future<void> _remove() => _guard.run(() async {
        if (_report && !_formKey.currentState!.validate()) return;
        final navigator = Navigator.of(context);
        setState(() {
          _saving = true;
          _error = null;
        });
        try {
          await context.read<TontineProvider>().removeMemberFromTontine(
                widget.tontineId,
                widget.member.id!,
                report: _report
                    ? MemberReportDto(
                        reason: _reason!, description: _description.text)
                    : null,
              );
          if (mounted) navigator.pop(true);
        } catch (e) {
          if (mounted) setState(() => _error = errorText(e));
        } finally {
          if (mounted) setState(() => _saving = false);
        }
      });

  @override
  Widget build(BuildContext context) {
    final me = context.read<AuthProvider>().currentUser?.id;
    final canReport = widget.member.id != me &&
        context.read<TontineProvider>().memberReports != null;
    return AlertDialog(
      title: Text(l10n.confirmation),
      scrollable: true,
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Text(l10n.doYouReallyWantToRemove(
                widget.member.firstname ?? '', widget.member.lastname ?? '')),
            if (canReport)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: _report,
                onChanged: _saving
                    ? null
                    : (value) => setState(() => _report = value ?? false),
                title: Text(l10n.reportAsProblematic),
              ),
            if (_report)
              _ReasonFields(_reason, _description,
                  (value) => setState(() => _reason = value),
                  excluded: true),
            if (_error != null)
              Text(_error!, style: const TextStyle(color: AppColors.error)),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _saving ? null : _remove,
          style: FilledButton.styleFrom(backgroundColor: AppColors.error),
          child: Text(l10n.deleteLabel),
        ),
      ],
    );
  }
}
