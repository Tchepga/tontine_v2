import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../localization/l10n.dart';
import '../../providers/models/enum/currency.dart';
import '../../providers/models/savings_challenge.dart';
import '../../providers/tontine_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/currency_utils.dart';
import '../../utils/money_utils.dart';
import '../../utils/submit_guard.dart';
import '../../widgets/app_card.dart';
import '../services/dto/savings_challenge_dto.dart';

const _noteStyle = TextStyle(fontSize: 14, color: AppColors.textSecondary);

Future<void> showSavingsChallengeForm(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => const _SavingsChallengeForm(),
    );

class _SavingsChallengeForm extends StatefulWidget {
  const _SavingsChallengeForm();

  @override
  State<_SavingsChallengeForm> createState() => _SavingsChallengeFormState();
}

class _SavingsChallengeFormState extends State<_SavingsChallengeForm> {
  final _formKey = GlobalKey<FormState>();
  final _guard = SubmitGuard();
  final _title = TextEditingController(text: l10n.savingsChallenge);
  final _first = TextEditingController();
  final _increment = TextEditingController(text: '0');
  final _count = TextEditingController(text: '52');
  late final int _tontineId;
  late final Currency _currency;
  SavingsRhythm _rhythm = SavingsRhythm.WEEKLY;
  DateTime _start = DateUtils.dateOnly(DateTime.now());
  bool _saving = false;
  String? _error;

  bool get _decimals => _currency != Currency.FCFA;
  double? _amount(TextEditingController c) =>
      MoneyUtils.parseToApiAmount(c.text, allowDecimals: _decimals);

  /// Zéro est permis : le montant reste alors le même.
  double? get _incrementValue =>
      double.tryParse(_increment.text.trim().replaceAll(',', '.')) == 0 ||
              _increment.text.trim().isEmpty
          ? 0
          : _amount(_increment);

  int? get _countValue {
    final count = int.tryParse(_count.text.trim());
    return count != null && count >= 2 && count <= 52 ? count : null;
  }

  @override
  void initState() {
    super.initState();
    final tontine = context.read<TontineProvider>().currentTontine!;
    _tontineId = tontine.id;
    _currency = tontine.cashFlow.currency;
  }

  @override
  void dispose() {
    for (final c in [_title, _first, _increment, _count]) {
      c.dispose();
    }
    super.dispose();
  }

  CreateSavingsChallengeDto? get _dto {
    final first = _amount(_first);
    final increment = _incrementValue;
    final count = _countValue;
    if (first == null || increment == null || count == null) return null;
    return CreateSavingsChallengeDto(
      title: _title.text,
      firstAmount: first,
      increment: increment,
      stepCount: count,
      rhythm: _rhythm,
      startDate: _start,
    );
  }

  /// Ex. « Dernière étape : 26 000 FCFA. Objectif de chacun : 689 000 FCFA. »
  String? get _preview {
    final dto = _dto;
    if (dto == null) return null;
    final challenge = SavingsChallenge(
      id: 0,
      title: '',
      firstAmount: dto.firstAmount,
      increment: dto.increment,
      stepCount: dto.stepCount,
      rhythm: dto.rhythm,
      startDate: dto.startDate,
      currency: _currency,
    );
    String money(double amount) =>
        CurrencyUtils.formatAmountForCard(amount, _currency);
    return l10n.challengePreview(
        money(challenge.amountOf(dto.stepCount)), money(challenge.goal));
  }

  Future<void> _pickDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _start,
      firstDate: DateTime(today.year - 1, today.month, today.day),
      lastDate: DateTime(today.year + 1, today.month, today.day),
      helpText: l10n.startDate,
      cancelText: l10n.cancel,
      confirmText: 'OK',
    );
    if (picked != null && mounted) setState(() => _start = picked);
  }

  Future<void> _save() => _guard.run(() async {
        if (!_formKey.currentState!.validate()) return;
        final navigator = Navigator.of(context);
        setState(() {
          _saving = true;
          _error = null;
        });
        try {
          await context
              .read<TontineProvider>()
              .createSavingsChallenge(_tontineId, _dto!);
          if (mounted) navigator.pop();
        } catch (e) {
          if (mounted) setState(() => _error = errorText(e));
        } finally {
          if (mounted) setState(() => _saving = false);
        }
      });

  @override
  Widget build(BuildContext context) {
    final weekly = _rhythm == SavingsRhythm.WEEKLY;
    const number = TextInputType.numberWithOptions(decimal: true);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
          16, 0, 16, 24 + MediaQuery.viewInsetsOf(context).bottom),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            CardTitle(l10n.startAChallenge),
            TextFormField(
              controller: _title,
              maxLength: 80,
              decoration: InputDecoration(labelText: l10n.challengeName),
              validator: (text) =>
                  (text ?? '').trim().isEmpty ? l10n.challengeNameNeeded : null,
            ),
            SegmentedButton<SavingsRhythm>(
              segments: [
                ButtonSegment(
                    value: SavingsRhythm.WEEKLY, label: Text(l10n.everyWeek)),
                ButtonSegment(
                    value: SavingsRhythm.MONTHLY, label: Text(l10n.everyMonth)),
              ],
              selected: {_rhythm},
              onSelectionChanged: (choice) => setState(() {
                _rhythm = choice.first;
                _count.text = _rhythm == SavingsRhythm.WEEKLY ? '52' : '12';
              }),
            ),
            TextFormField(
              controller: _first,
              keyboardType: number,
              decoration: InputDecoration(
                labelText:
                    weekly ? l10n.firstWeekAmount : l10n.firstMonthAmount,
                suffixText: _currency.displayName,
              ),
              validator: (text) => MoneyUtils.validateAmountInput(text,
                  allowDecimals: _decimals),
              onChanged: (_) => setState(() {}),
            ),
            TextFormField(
              controller: _increment,
              keyboardType: number,
              decoration: InputDecoration(
                labelText: weekly ? l10n.addedEachWeek : l10n.addedEachMonth,
                helperText: l10n.zeroKeepsTheSameAmount,
                helperMaxLines: 2,
                suffixText: _currency.displayName,
              ),
              validator: (text) => _incrementValue != null
                  ? null
                  : MoneyUtils.validateAmountInput(text,
                      allowDecimals: _decimals),
              onChanged: (_) => setState(() {}),
            ),
            TextFormField(
              controller: _count,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                  labelText: weekly ? l10n.numberOfWeeks : l10n.numberOfMonths),
              validator: (_) =>
                  _countValue == null ? l10n.between2And52 : null,
              onChanged: (_) => setState(() {}),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.startDate),
              subtitle: Text(formatDate(_start)),
              trailing: const Icon(Icons.calendar_today_outlined),
              onTap: _pickDate,
            ),
            if (_preview case final preview?)
              Text(preview,
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w600)),
            Text(l10n.savingsStayWithMembers, style: _noteStyle),
            if (_error != null)
              Text(_error!, style: const TextStyle(color: AppColors.error)),
            FilledButton(
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48)),
              child: Text(l10n.startTheChallenge),
            ),
          ],
        ),
      ),
    );
  }
}
