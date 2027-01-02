import '../../localization/l10n.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/event_provider.dart';
import '../../config/feature_flags.dart';
import '../../providers/loan_provider.dart';
import '../../providers/notification_provider.dart';
import '../../providers/tontine_provider.dart';
import '../../providers/models/enum/currency.dart';
import '../../providers/models/enum/loop_period.dart';
import '../../providers/models/enum/type_mouvement.dart';
import '../../providers/models/tontine.dart';
import '../../utils/currency_utils.dart';
import '../../utils/dialog_utils.dart';
import '../../utils/fund_rule.dart';
import '../../utils/money_utils.dart';
import '../../utils/role_permissions.dart';
import '../../services/error_catchable.dart';
import '../../widgets/circular_order_card.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_header.dart';
import '../../widgets/tontine_closed_banner.dart';
import '../../theme/app_theme.dart';
import '../dashboard_view.dart';
import '../casflow/widgets/opening_history.dart';
import '../services/dto/closure_dto.dart';
import '../services/dto/tontine_dto.dart';
import 'closure_summary_section.dart';
import 'select_tontine_view.dart';

class SettingTontineView extends StatefulWidget {
  static const routeName = '/setting-tontine';
  const SettingTontineView({super.key});

  @override
  State<SettingTontineView> createState() => _SettingTontineViewState();
}

class _SettingTontineViewState extends State<SettingTontineView> {
  final _formKey = GlobalKey<FormState>();
  late double _defaultLoanRate = 2.0;
  late int _defaultLoanDuration = 30; // in days
  late LoopPeriod _loopPeriod = LoopPeriod.MONTHLY;
  late double _minLoanAmount = 100;
  late int _countPersonPerMovement = 1;
  late MovementType _movementType = MovementType.ROTATIVE;
  late int _countMaxMember = 10;

  /// `null` : l'API ne connaît pas ce réglage, la section est masquée.
  bool? _reminderEnabled;
  int _reminderDaysBefore = 3;
  bool? _potDistributionEnabled;
  bool? _savingsChallengeEnabled;
  bool? _fundEnabled;
  double? _contributionPerShare;
  double? _fundPerShare;
  List<RateMap> _rateMaps = [];
  List<PartOrder> _parts = [];

  @override
  void initState() {
    super.initState();
    final currentTontine =
        Provider.of<TontineProvider>(context, listen: false).currentTontine;
    if (currentTontine != null) {
      _initializeFields(currentTontine);
    }
  }

  void _initializeFields(Tontine tontine) {
    _defaultLoanRate = tontine.config.defaultLoanRate;
    _defaultLoanDuration = tontine.config.defaultLoanDuration ?? 30;
    _loopPeriod = tontine.config.loopPeriod;
    _minLoanAmount = tontine.config.minLoanAmount;
    _countPersonPerMovement = tontine.config.countPersonPerMovement;
    _movementType = tontine.config.movementType;
    _countMaxMember = tontine.config.countMaxMember;
    _fundEnabled = tontine.config.fundEnabled;
    _contributionPerShare = tontine.config.contributionPerShare;
    _fundPerShare = tontine.config.fundPerShare;
    _rateMaps = List.from(tontine.config.rateMaps);
    _parts = enrichPartOrders(tontine.config.parts ?? [], tontine.members);
    _reminderEnabled = tontine.config.reminderMissingDepositsEnabled;
    _reminderDaysBefore = tontine.config.reminderDaysBefore;
    _potDistributionEnabled = tontine.config.potDistributionEnabled;
    _savingsChallengeEnabled = tontine.config.savingsChallengeEnabled;
  }

  Widget _buildFundSection(Currency currency) {
    final decimals = currency != Currency.FCFA;
    double? parse(String? value) =>
        MoneyUtils.parseToApiAmount(value, allowDecimals: decimals);
    String text(double? value) => value == null
        ? ''
        : value == value.roundToDouble()
            ? value.round().toString()
            : value.toString();

    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          CardTitle(l10n.contributionAndFundTitle),
          TextFormField(
            initialValue: text(_contributionPerShare),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: l10n.contributionPerShare,
              suffixText: currency.displayName,
            ),
            validator: (value) => (value ?? '').trim().isEmpty
                ? null
                : MoneyUtils.validateAmountInput(value,
                    allowDecimals: decimals),
            onChanged: (v) => setState(() => _contributionPerShare = parse(v)),
          ),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.enableTheFund),
            subtitle: Text(l10n.theFundIsTakenFromEachPayment),
            value: _fundEnabled ?? false,
            onChanged: (v) => setState(() => _fundEnabled = v),
          ),
          if (_fundEnabled ?? false) ...[
            TextFormField(
              initialValue: text(_fundPerShare),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: l10n.fundPerShare,
                suffixText: currency.displayName,
              ),
              validator: (value) => MoneyUtils.validateAmountInput(value,
                  allowDecimals: decimals),
              onChanged: (v) => setState(() => _fundPerShare = parse(v)),
            ),
            if (_shareExample(currency) case final example?)
              Text(example,
                  style: const TextStyle(
                      fontSize: 14, color: AppColors.textSecondary)),
          ],
        ],
      ),
    );
  }

  /// Ex. « Chaque part verse 110 € : 100 € de cotisation + 10 € de fonds. »
  String? _shareExample(Currency currency) {
    final share = shareAmountsOf(ConfigTontine(
      id: 0,
      fundEnabled: _fundEnabled,
      contributionPerShare: _contributionPerShare,
      fundPerShare: _fundPerShare,
    ));
    final total = share?.total;
    if (total == null || share!.fund <= 0) return null;
    return l10n.eachSharePays(
      contributionAndFund(share.contribution!, share.fund, currency),
      CurrencyUtils.formatAmountForCard(total, currency),
    );
  }

  Widget _buildReminderSection() {
    final choices = {0, 1, 2, 3, 5, 7, _reminderDaysBefore}.toList()..sort();
    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          CardTitle(l10n.contributionReminders),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.remindMembersToPay),
            subtitle: Text(l10n.reminderExplanation),
            value: _reminderEnabled ?? false,
            onChanged: (v) => setState(() => _reminderEnabled = v),
          ),
          if ((_reminderEnabled ?? false) && _loopPeriod != LoopPeriod.DAILY)
            DropdownButtonFormField<int>(
              initialValue: _reminderDaysBefore,
              decoration: InputDecoration(labelText: l10n.firstReminder),
              items: [
                for (final days in choices)
                  DropdownMenuItem(
                    value: days,
                    child: Text(days == 0
                        ? l10n.reminderSameDay
                        : l10n.reminderDaysBefore(days)),
                  ),
              ],
              onChanged: (v) =>
                  setState(() => _reminderDaysBefore = v ?? _reminderDaysBefore),
            ),
        ],
      ),
    );
  }

  Widget _buildPotSection() {
    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          CardTitle(l10n.potHandover),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.recordPotHandover),
            subtitle: Text(l10n.potHandoverExplanation),
            value: _potDistributionEnabled ?? false,
            onChanged: (v) => setState(() => _potDistributionEnabled = v),
          ),
        ],
      ),
    );
  }

  Widget _buildSavingsSection() {
    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          CardTitle(l10n.savingsChallenges),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.enableSavingsChallenges),
            subtitle: Text(l10n.savingsChallengesExplanation),
            value: _savingsChallengeEnabled ?? false,
            onChanged: (v) => setState(() => _savingsChallengeEnabled = v),
          ),
        ],
      ),
    );
  }

  Widget _buildStyledTextField({
    required String initialValue,
    required String labelText,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    void Function(String?)? onSaved,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextFormField(
        initialValue: initialValue,
        keyboardType: keyboardType,
        validator: validator,
        onSaved: onSaved,
        decoration: InputDecoration(
          labelText: labelText,
          prefixIcon: Container(
            margin: const EdgeInsets.all(8),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.secondary.withAlpha(20),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: AppColors.secondary,
              size: 20,
            ),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: AppColors.primary, width: 2),
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      ),
    );
  }

  Widget _buildStyledDropdown<T>({
    required T value,
    required String labelText,
    required IconData icon,
    required List<DropdownMenuItem<T>> items,
    required void Function(T?) onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: DropdownButtonFormField<T>(
        initialValue: value,
        decoration: InputDecoration(
          labelText: labelText,
          prefixIcon: Container(
            margin: const EdgeInsets.all(8),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.secondary.withAlpha(20),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: AppColors.secondary,
              size: 20,
            ),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: AppColors.primary, width: 2),
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
        items: items,
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildRateMapSection() {
    return Card(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.secondary.withAlpha(20),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.trending_up,
                          color: AppColors.secondary,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Text(
                        l10n.rateRanges,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2D3748),
                        ),
                      )),
                    ],
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.secondary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.add, color: Colors.white),
                      onPressed: () => _showRateMapDialog(),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (_rateMaps.isEmpty)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      l10n.noRateRangeSet,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                  ),
                )
              else
                ..._rateMaps.map((rateMap) => Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade200),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.shade200,
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.tertiary.withAlpha(30),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.attach_money,
                            color: AppColors.tertiary,
                            size: 20,
                          ),
                        ),
                        title: Text(
                          '${rateMap.minAmount.toStringAsFixed(0)} - ${rateMap.maxAmount.toStringAsFixed(0)} FCFA',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF2D3748),
                          ),
                        ),
                        subtitle: Text(
                          l10n.rate(rateMap.rate),
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 14,
                          ),
                        ),
                        trailing: Container(
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: IconButton(
                            icon: Icon(
                              Icons.delete_outline,
                              color: AppColors.error,
                              size: 20,
                            ),
                            onPressed: () {
                              setState(() {
                                _rateMaps.remove(rateMap);
                              });
                            },
                          ),
                        ),
                      ),
                    )),
            ],
          ),
        ),
      ),
    );
  }

  void _showRateMapDialog() {
    final minController = TextEditingController();
    final maxController = TextEditingController();
    final rateController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.newRateRange),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: minController,
              decoration: InputDecoration(
                labelText: l10n.minimumAmount,
              ),
              keyboardType: TextInputType.number,
            ),
            TextFormField(
              controller: maxController,
              decoration: InputDecoration(
                labelText: l10n.maximumAmount,
              ),
              keyboardType: TextInputType.number,
            ),
            TextFormField(
              controller: rateController,
              decoration: InputDecoration(
                labelText: l10n.rate2,
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () {
              final min = double.tryParse(minController.text);
              final max = double.tryParse(maxController.text);
              final rate = double.tryParse(rateController.text);

              if (min != null && max != null && rate != null) {
                setState(() {
                  _rateMaps.add(RateMap(
                    id: DateTime.now().millisecondsSinceEpoch, // ID temporaire
                    minAmount: min,
                    maxAmount: max,
                    rate: rate,
                  ));
                });
                Navigator.pop(context);
              }
            },
            child: Text(l10n.add),
          ),
        ],
      ),
    );
  }

  Widget _buildPartOrderSection(TontineProvider tontineProvider) {
    return Column(
      children: [
        Card(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withAlpha(20),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.people_alt,
                          color: AppColors.primary,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          l10n.shareOrder,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2D3748),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () => _showAddPartDialog(
                        context, tontineProvider.currentTontine!, _parts),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.add, color: Colors.white, size: 18),
                    label: Text(
                      l10n.addAShare,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Builder(
          builder: (context) {
            final orderData = tontineProvider.getCurrentAndNextPartOrders();
            final tontine = tontineProvider.currentTontine;
            final liveParts = tontine?.config.parts ?? _parts;
            final members = tontine?.members ?? const [];
            // Toujours enrichir depuis les membres de la tontine (API peut
            // n'envoyer que memberId sans firstname/lastname).
            return CircularOrderGrid(
              parts: enrichPartOrders(liveParts, members),
              members: members,
              currentPart: orderData['current'] == null
                  ? null
                  : enrichPartOrder(orderData['current']!, members),
              nextPart: orderData['next'] == null
                  ? null
                  : enrichPartOrder(orderData['next']!, members),
            );
          },
        ),
      ],
    );
  }

  Future<void> _showAddPartDialog(BuildContext context, Tontine tontine,
      List<PartOrder> existingParts) async {
    final selectedMemberId = ValueNotifier<int?>(null);
    final selectedOrder = ValueNotifier<int?>(null);
    final selectedDate = ValueNotifier<DateTime?>(null);
    final formKey = GlobalKey<FormState>();

    final now = DateTime.now();
    final firstDate = now;
    final lastDate = DateTime(
        now.year + 2, now.month, now.day); // 2 ans à partir d'aujourd'hui

    // Créer la liste des ordres disponibles
    final availableOrders = List.generate(
      tontine.members.length,
      (i) => i + 1,
    )
        .where((order) => !existingParts.any((part) => part.order == order))
        .toList();

    // Créer la liste des membres disponibles
    final availableMembers = tontine.members
        .where((member) =>
            !existingParts.any((part) => part.member.id == member.id))
        .toList();

    final messenger = ScaffoldMessenger.of(context);
    return showAppDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(l10n.addAShare),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Sélection de l'ordre
                ValueListenableBuilder<int?>(
                  valueListenable: selectedOrder,
                  builder: (context, value, child) {
                    return DropdownButtonFormField<int>(
                      initialValue: value,
                      decoration: InputDecoration(
                        labelText: l10n.payoutOrder,
                        hintText: l10n.selectTheOrder,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: AppColors.warning),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: const BorderSide(color: AppColors.warning),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide:
                              const BorderSide(color: AppColors.warning, width: 2),
                        ),
                      ),
                      items: availableOrders.map((order) {
                        return DropdownMenuItem<int>(
                          value: order,
                          child: Text(l10n.order(order)),
                        );
                      }).toList(),
                      validator: (value) {
                        if (value == null) {
                          return l10n.pleaseSelectAnOrder;
                        }
                        return null;
                      },
                      onChanged: (newValue) {
                        selectedOrder.value = newValue;
                      },
                    );
                  },
                ),
                const SizedBox(height: 16),
                // Sélection du membre
                ValueListenableBuilder<int?>(
                  valueListenable: selectedMemberId,
                  builder: (context, value, child) {
                    return DropdownButtonFormField<int>(
                      initialValue: value,
                      decoration: InputDecoration(
                        labelText: l10n.member2,
                        hintText: l10n.selectAMember,
                      ),
                      items: availableMembers.map((member) {
                        return DropdownMenuItem<int>(
                          value: member.id,
                          child: Text(
                              '${member.firstname} ${member.lastname}'.trim()),
                        );
                      }).toList(),
                      validator: (value) {
                        if (value == null) {
                          return l10n.pleaseSelectAMember;
                        }
                        return null;
                      },
                      onChanged: (newValue) {
                        selectedMemberId.value = newValue;
                      },
                    );
                  },
                ),
                const SizedBox(height: 16),
                // Sélection de la date
                ValueListenableBuilder<DateTime?>(
                  valueListenable: selectedDate,
                  builder: (context, value, child) {
                    return InkWell(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: value ?? now,
                          firstDate: firstDate,
                          lastDate: lastDate,
                        );
                        if (picked != null) {
                          selectedDate.value = picked;
                        }
                      },
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: l10n.payoutDate,
                          hintText: l10n.selectADate,
                          suffixIcon: const Icon(Icons.calendar_today),
                          errorText: value == null
                              ? l10n.pleaseSelectADate
                              : null,
                        ),
                        child: Text(
                          value != null
                              ? formatDate(value)
                              : l10n.selectADate,
                          style: TextStyle(
                            color: value == null ? AppColors.textSecondary : null,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () async {
                if (formKey.currentState!.validate() &&
                    selectedMemberId.value != null &&
                    selectedOrder.value != null &&
                    selectedDate.value != null) {
                  try {
                    final tontineProvider =
                        Provider.of<TontineProvider>(context, listen: false);
                    final partDto = PartOrderDto(
                      memberId: selectedMemberId.value!,
                      order: selectedOrder.value!,
                      period: selectedDate.value,
                    );

                    await tontineProvider.addPart(partDto);

                    if (!context.mounted) return;
                    final updated = tontineProvider.currentTontine;
                    if (updated != null && mounted) {
                      setState(() => _initializeFields(updated));
                    }
                    if (!context.mounted) return;
                    Navigator.of(context).pop();
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text(l10n.shareAddedSuccessfully),
                        backgroundColor: AppColors.success,
                      ),
                    );
                  } catch (e) {
                    if (!context.mounted) return;
                    showAppSnackBar(
                      context,
                      message: l10n.unableToAddTheShare,
                      backgroundColor: AppColors.error,
                    );
                  }
                }
              },
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.warning,
                foregroundColor: Colors.white,
              ),
              child: Text(l10n.add),
            ),
          ],
        );
      },
    );
  }

  Widget _buildChangeTontineSection(
      TontineProvider tontineProvider, Tontine currentTontine) {
    return Card(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withAlpha(20),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.swap_horiz,
                      color: AppColors.primary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(
                    l10n.switchTontine,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2D3748),
                    ),
                  )),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                l10n.goBackToYourListOfTontines,
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _showChangeTontineConfirmation(
                    context,
                    tontineProvider,
                    currentTontine,
                  ),
                  icon: Icon(Icons.list_alt, color: AppColors.primary),
                  label: Text(l10n.chooseAnotherTontine),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: BorderSide(color: AppColors.primary.withAlpha(180)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showChangeTontineConfirmation(
    BuildContext context,
    TontineProvider tontineProvider,
    Tontine currentTontine,
  ) {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            Icon(Icons.help_outline, color: AppColors.primary, size: 26),
            const SizedBox(width: 8),
            Expanded(
              child: Text(l10n.switchTontine2),
            ),
          ],
        ),
        content: Text(
          l10n.youAreAboutToLeaveAndChoose(currentTontine.title),
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(
              l10n.cancel,
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              _handleChangeTontine(context, tontineProvider);
            },
            child: Text(l10n.confirm),
          ),
        ],
      ),
    );
  }

  void _handleChangeTontine(
      BuildContext context, TontineProvider tontineProvider) {
    tontineProvider.clearCurrentTontineSelection(
      eventProvider: context.read<EventProvider>(),
      loanProvider: context.read<LoanProvider>(),
      notificationProvider: context.read<NotificationProvider>(),
    );
    Navigator.of(context).pushNamedAndRemoveUntil(
      SelectTontineView.routeName,
      (route) => false,
    );
  }

  Widget _buildCloseTontineSection(
      TontineProvider tontineProvider, Tontine currentTontine) {
    return Card(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.orange.shade50, Colors.orange.shade100],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withAlpha(30),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.archive_outlined,
                      color: AppColors.warning,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(
                    l10n.closeTheTontine,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2D3748),
                    ),
                  )),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                l10n.closingMakesTheTontineReadOnlyNo,
                style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _showCloseConfirmation(
                      context, tontineProvider, currentTontine),
                  icon: Icon(Icons.lock_clock, color: AppColors.warning),
                  label: Text(l10n.closeTheTontine),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.warning,
                    side: BorderSide(color: Colors.orange.shade400),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCloseConfirmation(
    BuildContext context,
    TontineProvider tontineProvider,
    Tontine currentTontine,
  ) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.archive_outlined, color: AppColors.warning),
            const SizedBox(width: 8),
            Flexible(child: Text(l10n.closeTheTontine2)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.willBecomeReadOnly(currentTontine.title),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.noChangesWillBePossibleTheHistory,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () =>
                _handleCloseTontine(dialogContext, tontineProvider, currentTontine),
            style: FilledButton.styleFrom(backgroundColor: AppColors.warning),
            child: Text(l10n.close),
          ),
        ],
      ),
    );
  }

  /// [dialogContext] disparaît avec le dialogue : la suite utilise l'écran,
  /// sinon l'attente resterait affichée.
  Future<void> _handleCloseTontine(
    BuildContext dialogContext,
    TontineProvider tontineProvider,
    Tontine currentTontine,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      Navigator.of(dialogContext).pop();
      showAppDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 16),
              Expanded(child: Text(l10n.closing)),
            ],
          ),
        ),
      );

      await tontineProvider.closeTontine(currentTontine.id);
      await tontineProvider.loadTontines();

      if (!mounted) return;
      Navigator.of(context).pop();
      setState(() {
        final updated = tontineProvider.currentTontine;
        if (updated != null) _initializeFields(updated);
      });

      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.tontineClosedReportReady),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
      messenger.showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Widget _buildRestartTontineSection(
      TontineProvider tontineProvider, Tontine currentTontine) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withAlpha(20),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.restart_alt, color: AppColors.primary, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(
                  l10n.restartTheTontine,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D3748),
                  ),
                )),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              l10n.createANewTontineFromThisOne,
              style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () =>
                    _showRestartDialog(context, tontineProvider, currentTontine),
                icon: const Icon(Icons.restart_alt),
                label: Text(l10n.restart),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showRestartDialog(
    BuildContext context,
    TontineProvider tontineProvider,
    Tontine closedTontine,
  ) {
    final nameController = TextEditingController(
      text: tontineProvider.suggestUniqueTitle(
        l10n.continued(closedTontine.title),
      ),
    );
    var carryOverCash = false;

    showAppDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(l10n.restartTheTontine),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: l10n.nameOfTheNewTontine,
                  border: OutlineInputBorder(),
                ),
                textCapitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: 12),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.carryOverTheRemainingBalance),
                subtitle: Text(
                  l10n.theRemainingBalanceWillBeMovedTo,
                ),
                value: carryOverCash,
                onChanged: (v) => setDialogState(() => carryOverCash = v),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => _handleRestart(
                dialogContext,
                tontineProvider,
                closedTontine,
                nameController.text.trim(),
                carryOverCash,
              ),
              child: Text(l10n.create),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleRestart(
    BuildContext dialogContext,
    TontineProvider tontineProvider,
    Tontine closedTontine,
    String name,
    bool carryOverCash,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final resolvedName = name.isNotEmpty
        ? name
        : tontineProvider.suggestUniqueTitle(l10n.continued(closedTontine.title));
    if (tontineProvider.hasDuplicateTitle(resolvedName)) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.aTontineWithThisNameAlreadyExists),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final eventProvider = context.read<EventProvider>();
    final loanProvider = context.read<LoanProvider>();
    final notificationProvider = context.read<NotificationProvider>();
    try {
      Navigator.of(dialogContext).pop();
      showAppDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 16),
              Expanded(child: Text(l10n.creationInProgress)),
            ],
          ),
        ),
      );

      final newTontine = await tontineProvider.restartTontine(
        closedTontine.id,
        RestartTontineDto(
          name: resolvedName,
          carryOverCash: carryOverCash,
        ),
      );
      await tontineProvider.loadTontines();
      await tontineProvider.setCurrentTontine(
        newTontine,
        refreshFromApi: true,
        eventProvider: eventProvider,
        loanProvider: loanProvider,
        notificationProvider: notificationProvider,
      );

      if (!mounted) return;
      Navigator.of(context).pop();
      Navigator.of(context).pushNamedAndRemoveUntil(
        DashboardView.routeName,
        (route) => false,
      );

      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.newTontineCreated(newTontine.title)),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
      final message = e == ErrorCatchable.TONTINE_TITLE_ALREADY_EXISTS
          ? l10n.aTontineWithThisNameAlreadyExists
          : e.toString().replaceFirst('Exception: ', '');
      messenger.showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Widget _buildDangerousActionsSection(TontineProvider tontineProvider,
      Tontine currentTontine, AuthProvider authProvider) {
    final isPresident = isPresidentInTontine(
      currentTontine,
      authProvider.currentUser?.id,
    );
    return Card(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.red.shade50,
              Colors.red.shade100,
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.error.withAlpha(20),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.warning,
                      color: AppColors.error,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(
                    l10n.dangerousActions,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2D3748),
                    ),
                  )),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.red.shade100,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.deactivateTheTontine,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2D3748),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.deactivationHidesTheTontine,
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.error,
                      ),
                    ),
                    if (!isPresident) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade100,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.orange.shade300),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.lock,
                              color: AppColors.warning,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                l10n.onlyThePresidentCanDeactivateTheTontine,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColors.warning,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: isPresident
                            ? () => _showDeactivateConfirmation(
                                context, tontineProvider, currentTontine)
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isPresident
                              ? AppColors.error
                              : AppColors.textSecondary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        icon: const Icon(Icons.visibility_off_outlined, size: 18),
                        label: Text(l10n.deactivateTheTontine),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDeactivateConfirmation(BuildContext context,
      TontineProvider tontineProvider, Tontine currentTontine) {
    showDialog(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            Icon(
              Icons.warning,
              color: AppColors.error,
              size: 24,
            ),
            const SizedBox(width: 8),
            Flexible(child: Text(l10n.deactivationConfirmation)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              currentTontine.title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: Text(
                '${l10n.deactivationHidesTheTontine}\n\n'
                '${l10n.deactivationCannotBeUndoneInTheApp}',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              l10n.cancel,
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () =>
                _handleDeactivateTontine(context, tontineProvider, currentTontine),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            child: Text(l10n.deactivate),
          ),
        ],
      ),
    );
  }

  Future<void> _handleDeactivateTontine(BuildContext dialogContext,
      TontineProvider tontineProvider, Tontine currentTontine) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      Navigator.of(dialogContext).pop(); // Fermer le dialog de confirmation

      // Afficher un indicateur de chargement
      showAppDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) => AlertDialog(
          content: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 16),
              Expanded(child: Text(l10n.deactivating)),
            ],
          ),
        ),
      );

      await tontineProvider.deactivateTontine(currentTontine.id);

      if (!mounted) return;
      Navigator.of(context).pop(); // Fermer l'indicateur de chargement

      // Rediriger vers la sélection de tontine
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil(
        SelectTontineView.routeName,
        (route) => false,
      );

      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.tontineDeactivated),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.fixed,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context).pop(); // Fermer l'indicateur de chargement

      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.unableToDeactivateTheTontine),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.fixed,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<TontineProvider, AuthProvider>(
      builder: (context, tontineProvider, authProvider, child) {
        final currentTontine = tontineProvider.currentTontine;
        if (currentTontine == null) return const SizedBox();

        final isClosed = currentTontine.isClosed;
        final isPresident = isPresidentInTontine(
          currentTontine,
          authProvider.currentUser?.id,
        );

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppHeader(title: l10n.tontineSettings, showBack: true),
          body: Column(
            children: [
              if (isClosed) const TontineClosedBanner(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (isClosed) ...[
                        ClosureSummarySection(tontineId: currentTontine.id),
                        const SizedBox(height: 16),
                        if (isPresident)
                          _buildRestartTontineSection(
                              tontineProvider, currentTontine),
                        if (isPresident) const SizedBox(height: 16),
                      ],
                      AbsorbPointer(
                        absorbing: isClosed,
                        child: Opacity(
                          opacity: isClosed ? 0.65 : 1,
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _buildPartOrderSection(tontineProvider),
                  const SizedBox(height: 16),
                  Card(
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: AppColors.secondary.withAlpha(20),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    Icons.account_balance,
                                    color: AppColors.secondary,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(child: Text(
                                  kLoansEnabled
                                      ? l10n.lendingSettings
                                      : l10n.money,
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF2D3748),
                                  ),
                                )),
                              ],
                            ),
                            const SizedBox(height: 20),
                            // Affichage de la monnaie
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.tertiary.withAlpha(10),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.tertiary.withAlpha(30),
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: AppColors.tertiary.withAlpha(20),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Icon(
                                      Icons.monetization_on,
                                      color: AppColors.tertiary,
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(child: Text(
                                    l10n.tontineCurrency,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.textPrimary,
                                    ),
                                  )),
                                  Text(
                                    currentTontine
                                        .cashFlow.currency.displayName,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (kLoansEnabled) ...[
                              const SizedBox(height: 20),
                              _buildStyledTextField(
                                initialValue: _defaultLoanRate.toString(),
                                labelText: l10n.defaultInterestRate,
                                icon: Icons.percent,
                                keyboardType: TextInputType.number,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return l10n.thisFieldIsRequired;
                                  }
                                  final rate = double.tryParse(value);
                                  if (rate == null || rate < 0) {
                                    return l10n.pleaseEnterAValidRate;
                                  }
                                  return null;
                                },
                                onSaved: (value) {
                                  if (value != null && value.isNotEmpty) {
                                    _defaultLoanRate = double.parse(value);
                                  }
                                },
                              ),
                              const SizedBox(height: 16),
                              _buildStyledTextField(
                                initialValue: _defaultLoanDuration.toString(),
                                labelText: l10n.defaultDurationDays,
                                icon: Icons.schedule,
                                keyboardType: TextInputType.number,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return l10n.thisFieldIsRequired;
                                  }
                                  final duration = int.tryParse(value);
                                  if (duration == null || duration < 1) {
                                    return l10n.pleaseEnterAValidDuration;
                                  }
                                  return null;
                                },
                                onSaved: (value) {
                                  if (value != null && value.isNotEmpty) {
                                    _defaultLoanDuration = int.parse(value);
                                  }
                                },
                              ),
                              const SizedBox(height: 16),
                              _buildStyledTextField(
                                initialValue: _minLoanAmount.toString(),
                                labelText: l10n.minimumLoanAmount2,
                                icon: Icons.attach_money,
                                keyboardType: TextInputType.number,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return l10n.thisFieldIsRequired;
                                  }
                                  final amount = double.tryParse(value);
                                  if (amount == null || amount < 0) {
                                    return l10n.pleaseEnterAValidAmount;
                                  }
                                  return null;
                                },
                                onSaved: (value) {
                                  if (value != null && value.isNotEmpty) {
                                    _minLoanAmount = double.parse(value);
                                  }
                                },
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: AppColors.tertiary.withAlpha(20),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    Icons.sync,
                                    color: AppColors.tertiary,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(child: Text(
                                  l10n.transactions,
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF2D3748),
                                  ),
                                )),
                              ],
                            ),
                            const SizedBox(height: 20),
                            _buildStyledDropdown<LoopPeriod>(
                              value: _loopPeriod,
                              labelText: l10n.frequency,
                              icon: Icons.calendar_today,
                              items: LoopPeriod.values.map((period) {
                                return DropdownMenuItem(
                                  value: period,
                                  child: Text(period.displayName),
                                );
                              }).toList(),
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() {
                                    _loopPeriod = value;
                                  });
                                }
                              },
                            ),
                            const SizedBox(height: 16),
                            _buildStyledDropdown<MovementType>(
                              value: _movementType,
                              labelText: l10n.transactionType,
                              icon: Icons.swap_horiz,
                              items: MovementType.values.map((type) {
                                return DropdownMenuItem(
                                  value: type,
                                  child: Text(type.displayName),
                                );
                              }).toList(),
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() {
                                    _movementType = value;
                                  });
                                }
                              },
                            ),
                            const SizedBox(height: 16),
                            _buildStyledTextField(
                              initialValue: _countPersonPerMovement.toString(),
                              labelText: l10n.numberOfPeoplePerPayout2,
                              icon: Icons.people,
                              keyboardType: TextInputType.number,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return l10n.thisFieldIsRequired;
                                }
                                final count = int.tryParse(value);
                                if (count == null || count < 1) {
                                  return l10n.pleaseEnterAValidNumber;
                                }
                                return null;
                              },
                              onSaved: (value) {
                                if (value != null && value.isNotEmpty) {
                                  _countPersonPerMovement = int.parse(value);
                                }
                              },
                            ),
                            const SizedBox(height: 16),
                            _buildStyledTextField(
                              initialValue: _countMaxMember.toString(),
                              labelText: l10n.maximumNumberOfMembers2,
                              icon: Icons.group,
                              keyboardType: TextInputType.number,
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return l10n.thisFieldIsRequired;
                                }
                                final count = int.tryParse(value);
                                if (count == null || count < 1) {
                                  return l10n.pleaseEnterAValidNumber;
                                }

                                // Vérifier que le nombre max n'est pas inférieur au nombre de membres actuels
                                final currentTontine =
                                    Provider.of<TontineProvider>(context,
                                            listen: false)
                                        .currentTontine;
                                if (currentTontine != null) {
                                  final currentMemberCount =
                                      currentTontine.members.length;
                                  if (count < currentMemberCount) {
                                    return l10n.theMaximumCannotBeLowerThanThe(currentMemberCount);
                                  }
                                }

                                return null;
                              },
                              onSaved: (value) {
                                if (value != null && value.isNotEmpty) {
                                  _countMaxMember = int.parse(value);
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (_fundEnabled != null) ...[
                    const SizedBox(height: 16),
                    _buildFundSection(currentTontine.cashFlow.currency),
                  ],
                  if (_reminderEnabled != null) ...[
                    const SizedBox(height: 16),
                    _buildReminderSection(),
                  ],
                  if (_potDistributionEnabled != null) ...[
                    const SizedBox(height: 16),
                    _buildPotSection(),
                  ],
                  if (_savingsChallengeEnabled != null) ...[
                    const SizedBox(height: 16),
                    _buildSavingsSection(),
                  ],
                  if (kLoansEnabled) ...[
                    const SizedBox(height: 16),
                    _buildRateMapSection(),
                  ],
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildChangeTontineSection(
                          tontineProvider, currentTontine),
                      const SizedBox(height: 16),
                      if (!isClosed && isPresident) ...[
                        OpeningHistoryCard(
                            tontine: currentTontine, canEdit: true),
                        const SizedBox(height: 16),
                        _buildCloseTontineSection(
                            tontineProvider, currentTontine),
                        const SizedBox(height: 16),
                      ],
                      if (!isClosed)
                        _buildDangerousActionsSection(
                            tontineProvider, currentTontine, authProvider),
                    ],
                  ),
                ),
              ),
            ],
          ),
          bottomNavigationBar: isClosed
              ? null
              : SafeArea(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.shade300,
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ElevatedButton(
                  onPressed: () async {
                    if (_formKey.currentState?.validate() ?? false) {
                      _formKey.currentState?.save();
                      try {
                        await tontineProvider.updateTontineConfig(
                            currentTontine.id,
                            CreateConfigTontineDto(
                              defaultLoanRate: _defaultLoanRate,
                              defaultLoanDuration: _defaultLoanDuration,
                              loopPeriod: _loopPeriod,
                              minLoanAmount: _minLoanAmount,
                              countPersonPerMovement: _countPersonPerMovement,
                              movementType: _movementType,
                              rateMaps: kLoansEnabled ? _rateMaps : null,
                              countMaxMember: _countMaxMember,
                              systemType: currentTontine.config.systemType,
                              fundEnabled: _fundEnabled,
                              contributionPerShare: _contributionPerShare,
                              fundPerShare: _fundPerShare,
                              reminderMissingDepositsEnabled: _reminderEnabled,
                              reminderDaysBefore: _reminderDaysBefore,
                              potDistributionEnabled: _potDistributionEnabled,
                              savingsChallengeEnabled: _savingsChallengeEnabled,
                            ));
                        await tontineProvider.loadTontines();
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(l10n.settingsUpdated),
                            backgroundColor: AppColors.success,
                          ),
                        );
                        if (!mounted) return;
                        Navigator.of(context).pop();
                      } catch (e) {
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(l10n.updateFailed),
                            backgroundColor: AppColors.error,
                          ),
                        );
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.save,
                        color: Colors.white,
                        size: 20,
                      ),
                      SizedBox(width: 8),
                      Flexible(child: Text(
                        l10n.saveTheSettings,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      )),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
