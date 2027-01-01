import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../localization/l10n.dart';
import '../../../providers/models/member_report.dart';
import '../../../providers/tontine_provider.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/app_card.dart';

/// Signalements qui visent la personne connectée. Rien s'il n'y en a pas.
class MyReportsSection extends StatefulWidget {
  const MyReportsSection({super.key});

  @override
  State<MyReportsSection> createState() => _MyReportsSectionState();
}

class _MyReportsSectionState extends State<MyReportsSection> {
  List<MyReport> _reports = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final reports = await context.read<TontineProvider>().myReports();
    if (mounted) setState(() => _reports = reports);
  }

  Future<void> _contest(MyReport report) async {
    final sent = await showDialog<bool>(
      context: context,
      builder: (_) => _ContestDialog(report.id),
    );
    if (sent == true) await _load();
  }

  String _status(MyReport r) {
    if (r.contested && !r.maintained) return l10n.contestationPending;
    final shared = l10n.reportSharedBetween(
        formatDate(r.shareFrom), formatDate(r.shareUntil));
    return r.maintained ? '${l10n.reportMaintained}\n$shared' : shared;
  }

  @override
  Widget build(BuildContext context) {
    if (_reports.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CardTitle(l10n.reportsAboutYou),
            for (final r in _reports) ...[
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('${r.tontineTitle} : ${r.reason.displayName}'),
                subtitle: Text([
                  ?r.description,
                  formatDate(r.createdAt),
                  _status(r),
                ].join('\n')),
              ),
              if (!r.contested)
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton(
                    onPressed: () => _contest(r),
                    child: Text(l10n.contestReport),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ContestDialog extends StatefulWidget {
  final int reportId;
  const _ContestDialog(this.reportId);

  @override
  State<_ContestDialog> createState() => _ContestDialogState();
}

class _ContestDialogState extends State<_ContestDialog> {
  final _message = TextEditingController();
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final message = _message.text.trim();
    if (message.isEmpty) {
      setState(() => _error = l10n.thisFieldIsRequired);
      return;
    }
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await context
          .read<TontineProvider>()
          .contestReport(widget.reportId, message);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _sending = false;
          _error = errorText(e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(l10n.contestReport),
        scrollable: true,
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Text(l10n.contestationNote),
            TextField(
              controller: _message,
              maxLength: 500,
              minLines: 2,
              maxLines: 5,
              enabled: !_sending,
              decoration: InputDecoration(
                labelText: l10n.reportExplanation,
                errorText: _error,
                errorStyle: const TextStyle(color: AppColors.error),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: _sending ? null : () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: _sending ? null : _send,
            child: Text(l10n.sendContestation),
          ),
        ],
      );
}
