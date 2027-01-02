import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../localization/l10n.dart';
import '../../../providers/models/enum/currency.dart';
import '../../../providers/models/opening_history.dart';
import '../../../providers/models/tontine.dart';
import '../../../providers/tontine_provider.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/currency_utils.dart';
import '../../../utils/money_utils.dart';
import '../../../utils/submit_guard.dart';
import '../../../widgets/app_card.dart';

const _noteStyle = TextStyle(fontSize: 14, color: AppColors.textSecondary);

/// Total d'avant les retraits, chaque retrait, puis le départ.
class OpeningHistoryCard extends StatelessWidget {
  final Tontine tontine;
  final bool canEdit;
  const OpeningHistoryCard({
    super.key,
    required this.tontine,
    this.canEdit = false,
  });

  @override
  Widget build(BuildContext context) {
    final history = tontine.openingHistory;
    String money(double amount) =>
        CurrencyUtils.formatAmountDetailed(amount, tontine.cashFlow.currency);
    Widget row(String label, String value, {bool bold = false}) {
      final style = TextStyle(
        fontSize: 15,
        fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
        color: AppColors.textPrimary,
      );
      return Row(
        spacing: 12,
        children: [
          Expanded(child: Text(label, style: style)),
          Text(value, style: style),
        ],
      );
    }

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          CardTitle(l10n.beforeTheStart),
          if (history != null) ...[
            row(l10n.totalBeforeWithdrawals, money(history.total)),
            for (final w in history.withdrawals)
              row(l10n.withdrawalOf(w.name), '-${money(w.amount)}'),
            const Divider(height: 1, color: AppColors.border),
            row(l10n.startingAmount, money(history.remaining), bold: true),
          ] else
            Text(l10n.beforeTheStartExplanation, style: _noteStyle),
          if (canEdit)
            OutlinedButton(
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                showDragHandle: true,
                useSafeArea: true,
                builder: (_) => _OpeningHistoryForm(tontine),
              ),
              child: Text(history == null ? l10n.add : l10n.edit),
            ),
        ],
      ),
    );
  }
}

class _Line {
  final TextEditingController name;
  final TextEditingController amount;
  _Line([String name = '', String amount = ''])
      : name = TextEditingController(text: name),
        amount = TextEditingController(text: amount);

  void dispose() {
    name.dispose();
    amount.dispose();
  }
}

class _OpeningHistoryForm extends StatefulWidget {
  final Tontine tontine;
  const _OpeningHistoryForm(this.tontine);

  @override
  State<_OpeningHistoryForm> createState() => _OpeningHistoryFormState();
}

class _OpeningHistoryFormState extends State<_OpeningHistoryForm> {
  final _formKey = GlobalKey<FormState>();
  final _guard = SubmitGuard();
  late final TextEditingController _total;
  late final List<_Line> _lines;
  bool _saving = false;
  String? _error;

  Currency get _currency => widget.tontine.cashFlow.currency;
  bool get _decimals => _currency != Currency.FCFA;
  double? _parse(TextEditingController text) =>
      MoneyUtils.parseToApiAmount(text.text, allowDecimals: _decimals);
  static String _text(double amount) => amount == amount.roundToDouble()
      ? '${amount.round()}'
      : amount.toStringAsFixed(2);

  /// Ce qui est saisi, `null` tant que le total manque.
  OpeningHistory? get _history {
    final total = _parse(_total);
    if (total == null) return null;
    return OpeningHistory(total: total, withdrawals: [
      for (final line in _lines)
        OpeningWithdrawal(line.name.text.trim(), _parse(line.amount) ?? 0),
    ]);
  }

  @override
  void initState() {
    super.initState();
    final history = widget.tontine.openingHistory;
    _total = TextEditingController(
        text: history == null ? '' : _text(history.total));
    _lines = [
      for (final w in history?.withdrawals ?? const <OpeningWithdrawal>[])
        _Line(w.name, _text(w.amount)),
    ];
    if (_lines.isEmpty) _lines.add(_Line());
  }

  @override
  void dispose() {
    _total.dispose();
    for (final line in _lines) {
      line.dispose();
    }
    super.dispose();
  }

  Future<void> _send(OpeningHistory? history) => _guard.run(() async {
        final provider = context.read<TontineProvider>();
        final messenger = ScaffoldMessenger.of(context);
        final navigator = Navigator.of(context);
        setState(() {
          _saving = true;
          _error = null;
        });
        try {
          await provider.saveOpeningHistory(widget.tontine.id, history);
          if (!mounted) return;
          navigator.pop();
          messenger.showSnackBar(SnackBar(
            content: Text(l10n.changesSaved),
            backgroundColor: AppColors.success,
          ));
        } catch (e) {
          if (mounted) setState(() => _error = errorText(e));
        } finally {
          if (mounted) setState(() => _saving = false);
        }
      });

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final history = _history!;
    if (history.remaining < 0) {
      setState(() => _error = l10n.withdrawalsExceedTotal);
      return;
    }
    await _send(history);
  }

  Widget _amountField(TextEditingController controller, String label) =>
      TextFormField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: label,
          suffixText: _currency.displayName,
        ),
        validator: (text) =>
            MoneyUtils.validateAmountInput(text, allowDecimals: _decimals),
        onChanged: (_) => setState(() {}),
      );

  @override
  Widget build(BuildContext context) {
    final history = _history;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
          16, 0, 16, 24 + MediaQuery.viewInsetsOf(context).bottom),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            CardTitle(l10n.beforeTheStart),
            Text(l10n.beforeTheStartExplanation, style: _noteStyle),
            _amountField(_total, l10n.totalBeforeWithdrawals),
            for (final line in _lines)
              Row(
                key: ObjectKey(line),
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: line.name,
                      maxLength: 80,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(
                          labelText: l10n.withdrawnBy, counterText: ''),
                      validator: (text) => (text ?? '').trim().isEmpty
                          ? l10n.thisFieldIsRequired
                          : null,
                    ),
                  ),
                  Expanded(child: _amountField(line.amount, l10n.amount)),
                  IconButton(
                    tooltip: l10n.removeThisWithdrawal,
                    onPressed: () {
                      setState(() => _lines.remove(line));
                      // Les champs sont encore à l'écran pendant cette image.
                      WidgetsBinding.instance
                          .addPostFrameCallback((_) => line.dispose());
                    },
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            TextButton.icon(
              onPressed: _lines.length < 50
                  ? () => setState(() => _lines.add(_Line()))
                  : null,
              icon: const Icon(Icons.add),
              label: Text(l10n.addAWithdrawal),
            ),
            if (history != null)
              Text(
                '${l10n.startingAmount} : '
                '${CurrencyUtils.formatAmountDetailed(history.remaining, _currency)}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            if (_error != null)
              Text(_error!, style: const TextStyle(color: AppColors.error)),
            FilledButton(
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48)),
              child: Text(l10n.save),
            ),
            if (widget.tontine.openingHistory != null)
              TextButton(
                onPressed: _saving ? null : () => _send(null),
                style: TextButton.styleFrom(foregroundColor: AppColors.error),
                child: Text(l10n.eraseThisHistory),
              ),
          ],
        ),
      ),
    );
  }
}
