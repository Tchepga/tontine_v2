import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../localization/l10n.dart';
import '../../../providers/models/enum/currency.dart';
import '../../../providers/models/pot_distribution.dart';
import '../../../providers/models/tontine.dart';
import '../../../providers/tontine_provider.dart';
import '../../../screen/services/dto/pot_distribution_dto.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/currency_utils.dart';
import '../../../utils/money_utils.dart';
import '../../../utils/pot_utils.dart';
import '../../../utils/submit_guard.dart';
import '../../../widgets/app_card.dart';

const _noteStyle = TextStyle(fontSize: 14, color: AppColors.textSecondary);

/// Formulaire de remise du pot pour ce passage.
Future<void> showPotHandoverForm(BuildContext context, PartOrder part) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (_) => _PotHandoverForm(part),
  );
}

class _PotHandoverForm extends StatefulWidget {
  final PartOrder part;
  const _PotHandoverForm(this.part);

  @override
  State<_PotHandoverForm> createState() => _PotHandoverFormState();
}

class _PotHandoverFormState extends State<_PotHandoverForm> {
  final _formKey = GlobalKey<FormState>();
  final _guard = SubmitGuard();
  late final Tontine _tontine;
  late final PotSuggestion? _suggestion;
  late final TextEditingController _amount;
  bool _saving = false;

  /// Affiché ici : un message en bas de page serait caché par ce panneau.
  String? _error;

  Currency get _currency => _tontine.cashFlow.currency;
  bool get _decimals => _currency != Currency.FCFA;
  double? get _value =>
      MoneyUtils.parseToApiAmount(_amount.text, allowDecimals: _decimals);
  String _money(double amount) =>
      CurrencyUtils.formatAmountForCard(amount, _currency);

  @override
  void initState() {
    super.initState();
    final provider = context.read<TontineProvider>();
    _tontine = provider.currentTontine!;
    _suggestion = suggestPot(
        widget.part, _tontine, provider.homeDeposits, DateTime.now());
    final amount = _suggestion?.amount;
    _amount = TextEditingController(
      text: amount == null
          ? ''
          : amount == amount.roundToDouble()
              ? '${amount.round()}'
              : '$amount',
    );
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save() => _guard.run(() async {
        if (!_formKey.currentState!.validate()) return;
        final provider = context.read<TontineProvider>();
        final messenger = ScaffoldMessenger.of(context);
        final navigator = Navigator.of(context);
        setState(() {
          _saving = true;
          _error = null;
        });
        try {
          await provider.createDistribution(
            _tontine.id,
            CreatePotDistributionDto(
              recipientId: widget.part.memberId!,
              amount: _value!,
              period: widget.part.period!.toIso8601String(),
            ),
          );
          if (!mounted) return;
          navigator.pop();
          messenger.showSnackBar(SnackBar(
            content: Text(l10n.thePotPayoutHasBeenRecorded),
            backgroundColor: AppColors.success,
          ));
        } catch (e) {
          if (mounted) setState(() => _error = errorText(e));
        } finally {
          if (mounted) setState(() => _saving = false);
        }
      });

  @override
  Widget build(BuildContext context) {
    final balance = _tontine.cashFlow.amount;
    final value = _value;
    final deducted = _suggestion?.deducted ?? 0;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
          16, 0, 16, 24 + MediaQuery.viewInsetsOf(context).bottom),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            CardTitle(l10n.potHandedTo(memberName(widget.part.member))),
            TextFormField(
              controller: _amount,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: l10n.amount,
                suffixText: _currency.displayName,
              ),
              validator: (text) =>
                  MoneyUtils.validateAmountInput(text,
                      allowDecimals: _decimals) ??
                  ((_value ?? 0) > balance ? l10n.potExceedsBalance : null),
              onChanged: (_) => setState(() {}),
            ),
            if (deducted > 0)
              Text(l10n.ownContributionDeducted(_money(deducted)),
                  style: _noteStyle),
            if (value != null && value <= balance)
              Text(l10n.balanceAfterHandover(_money(balance - value)),
                  style: _noteStyle),
            Text(l10n.onlyPotsStillInBalance, style: _noteStyle),
            if (_error != null)
              Text(_error!, style: const TextStyle(color: AppColors.error)),
            FilledButton(
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48)),
              child: Text(l10n.recordHandover),
            ),
          ],
        ),
      ),
    );
  }
}

/// Demande au bénéficiaire de confirmer qu'il a reçu son pot.
class PotReceiptCard extends StatefulWidget {
  final PotDistribution distribution;
  final int tontineId;
  const PotReceiptCard(this.distribution, this.tontineId, {super.key});

  @override
  State<PotReceiptCard> createState() => _PotReceiptCardState();
}

class _PotReceiptCardState extends State<PotReceiptCard> {
  bool _saving = false;

  Future<void> _confirm() async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      await context
          .read<TontineProvider>()
          .confirmDistribution(widget.tontineId, widget.distribution.id);
    } catch (e) {
      messenger.showSnackBar(SnackBar(
          content: Text(errorText(e)), backgroundColor: AppColors.error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            CardTitle(l10n.didYouReceiveThePot(_amountOf(widget.distribution))),
            FilledButton(
              onPressed: _saving ? null : _confirm,
              style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48)),
              child: Text(l10n.confirmReceipt),
            ),
          ],
        ),
      );
}

/// Pots remis, avec annulation pour le bureau.
class PotHandoverList extends StatelessWidget {
  final List<PotDistribution> distributions;
  final int tontineId;
  final bool canCancel;
  const PotHandoverList({
    super.key,
    required this.distributions,
    required this.tontineId,
    required this.canCancel,
  });

  Future<void> _cancel(BuildContext context, PotDistribution d) async {
    final provider = context.read<TontineProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        content: Text(l10n.cancelHandoverQuestion(
            _amountOf(d), memberName(d.recipient))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(l10n.keep),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            child: Text(l10n.cancelHandover),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await provider.deleteDistribution(tontineId, d.id);
    } catch (e) {
      messenger.showSnackBar(SnackBar(
          content: Text(errorText(e)), backgroundColor: AppColors.error));
    }
  }

  @override
  Widget build(BuildContext context) => AppCard(
        padding: const EdgeInsets.fromLTRB(16, 14, 4, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CardTitle(l10n.potHandover),
            for (final d in distributions)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('${memberName(d.recipient)}, -${_amountOf(d)}'),
                subtitle: Text(
                  '${l10n.handedOverOn(formatDayInText(d.distributedAt))}\n'
                  '${d.confirmedAt == null ? l10n.awaitingConfirmation : l10n.receiptConfirmed}',
                ),
                trailing: canCancel
                    ? IconButton(
                        tooltip: l10n.cancelHandover,
                        onPressed: () => _cancel(context, d),
                        icon: const Icon(Icons.undo),
                      )
                    : null,
              ),
          ],
        ),
      );
}

String _amountOf(PotDistribution d) => CurrencyUtils.formatAmountForCard(
    d.amount, currencyFromString(d.currency));
