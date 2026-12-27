import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../localization/l10n.dart';
import '../../../providers/models/deposit.dart';
import '../../../providers/models/enum/status_deposit.dart';
import '../../../providers/tontine_provider.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/currency_utils.dart';
import '../../../utils/deposit_kind.dart';
import '../../../widgets/app_card.dart';

/// Versements à valider ou rejeter. Se ferme quand il n'en reste plus.
Future<void> showPendingDeposits(BuildContext context, int tontineId) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      maxChildSize: 1,
      builder: (_, controller) => _PendingDeposits(tontineId, controller),
    ),
  );
}

class _PendingDeposits extends StatefulWidget {
  final int tontineId;
  final ScrollController controller;
  const _PendingDeposits(this.tontineId, this.controller);

  @override
  State<_PendingDeposits> createState() => _PendingDepositsState();
}

class _PendingDepositsState extends State<_PendingDeposits> {
  int? _busy;

  /// Affiché ici : un message en bas de page serait caché par ce panneau.
  String? _error;

  Future<void> _decide(Deposit deposit, StatusDeposit status) async {
    final provider = context.read<TontineProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() {
      _busy = deposit.id;
      _error = null;
    });
    final approve = status == StatusDeposit.VALIDATED;
    try {
      await provider.validateDeposit(widget.tontineId, deposit.id, status);
      if (!mounted) return;
      if (provider.pendingDeposits.isEmpty) {
        navigator.pop();
        messenger.showSnackBar(SnackBar(
          content:
              Text(approve ? l10n.paymentApproved : l10n.paymentRejected),
          backgroundColor: AppColors.success,
        ));
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = approve
          ? l10n.unableToApproveThePayment(errorText(e))
          : l10n.unableToRejectThePayment(errorText(e)));
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pending = context.watch<TontineProvider>().pendingDeposits;
    return ListView(
      controller: widget.controller,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        CardTitle(l10n.paymentsToApprove(pending.length)),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child:
                Text(_error!, style: const TextStyle(color: AppColors.error)),
          ),
        const SizedBox(height: 12),
        for (final deposit in pending) ...[
          _row(deposit),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _row(Deposit deposit) {
    final author = deposit.author;
    final amount =
        CurrencyUtils.formatAmountForCard(deposit.amount, deposit.currency);
    final disabled = _busy != null;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${author == null ? '—' : memberName(author)}, $amount',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          Text(
            '${depositKindOf(deposit).label}, '
            '${formatDayInText(deposit.creationDate)}',
            style:
                const TextStyle(fontSize: 14, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: disabled
                      ? null
                      : () => _decide(deposit, StatusDeposit.REJECTED),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                    minimumSize: const Size.fromHeight(48),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: Text(l10n.reject),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: disabled
                      ? null
                      : () => _decide(deposit, StatusDeposit.VALIDATED),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: _busy == deposit.id
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l10n.approve),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
