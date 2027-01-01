import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../localization/l10n.dart';
import '../providers/auth_provider.dart';
import '../providers/event_provider.dart';
import '../providers/models/enum/currency.dart';
import '../providers/models/enum/loop_period.dart';
import '../providers/models/event.dart';
import '../providers/models/home_summary.dart';
import '../providers/models/pot_distribution.dart';
import '../providers/models/tontine.dart';
import '../providers/tontine_provider.dart';
import '../services/reminder_scheduler.dart';
import '../theme/app_theme.dart';
import '../utils/currency_utils.dart';
import '../utils/contribution_reminders.dart';
import '../utils/home_summary_utils.dart';
import '../utils/pot_utils.dart';
import '../utils/role_permissions.dart';
import '../widgets/app_card.dart';
import '../widgets/app_header.dart';
import '../widgets/change_tontine.dart';
import '../widgets/circular_order_card.dart' show enrichPartOrders;
import '../widgets/menu_widget.dart';
import '../widgets/tontine_closed_banner.dart';
import '../services/hidden_members.dart';
import 'casflow/cashflow_view.dart';
import 'casflow/open_deposit_form.dart';
import 'casflow/widgets/pot_handover.dart';
import 'event/event_view.dart';
import 'rapport/rapport_view.dart';
import 'savings/savings_challenge_card.dart';
import 'tontine/select_tontine_view.dart';

const _bodyStyle = TextStyle(fontSize: 15, color: AppColors.textSecondary);
const _strong = TextStyle(
    fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary);

class DashboardView extends StatefulWidget {
  const DashboardView({super.key});
  static const routeName = '/dashboard';
  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView>
    with HiddenMembersListener {
  /// Derniers rappels programmés, pour ne pas recommencer à chaque affichage.
  String? _reminders;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      if (context.read<TontineProvider>().currentTontine == null) {
        Navigator.of(context).pushReplacementNamed(SelectTontineView.routeName);
      } else {
        _load();
      }
    });
  }

  Future<void> _load() async {
    final provider = context.read<TontineProvider>();
    final tontine = provider.currentTontine;
    if (tontine == null) return;
    await Future.wait([
      provider.loadHomeDeposits(),
      provider.loadDistributions(),
      provider.loadSavingsChallenges(),
      context.read<EventProvider>().loadEvents(tontine.id),
    ]);
  }

  /// Les rappels suivent les versements, les dates et la langue affichés ici.
  void _syncReminders(Tontine tontine, int? memberId, HomeSummary summary) {
    final reminders = buildContributionReminders(
      tontine: tontine,
      memberId: memberId,
      summary: summary,
      now: DateTime.now(),
    );
    final ids = {
      tontine.id,
      ...context.read<TontineProvider>().tontines.map((t) => t.id),
    };
    final key = [
      tontine.id,
      tontine.title,
      ids,
      for (final r in reminders) '${r.at} ${r.text}',
    ].join('|');
    if (key == _reminders) return;
    _reminders = key;
    unawaited(ReminderScheduler.instance.sync(
      tontineId: tontine.id,
      title: tontine.title,
      reminders: reminders,
      tontineIds: ids,
    ));
  }

  Future<void> _refresh() => Future.wait([
        context.read<TontineProvider>().getCurrentTontine(),
        _load(),
      ]);

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TontineProvider>();
    final auth = context.watch<AuthProvider>();
    final events = HiddenMembers.instance.visible(
      auth.currentUser?.id,
      context.watch<EventProvider>().events,
      (event) => event.author,
    );
    final tontine = provider.currentTontine;
    if (tontine == null) {
      return Scaffold(
        body: Center(
          child: auth.isLoading || provider.isLoading
              ? const CircularProgressIndicator()
              : Text(l10n.noTontineSelected),
        ),
      );
    }

    final memberId = auth.currentUser?.id;
    final deposits = provider.homeDeposits;
    final summary = deposits == null
        ? null
        : buildHomeSummary(
            tontine: tontine,
            memberId: memberId,
            deposits: deposits,
            events: events,
            now: DateTime.now(),
          );
    if (summary != null) _syncReminders(tontine, memberId, summary);
    final canRecordPot = (tontine.config.potDistributionEnabled ?? false) &&
        !tontine.isClosed &&
        canManageTreasury(rolesForMemberInTontine(tontine, memberId));
    final loop = tontine.config.loopPeriod;
    final currency = tontine.cashFlow.currency;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppHeader(
        title: tontine.title,
        titleTooltip: l10n.switchTontine,
        onTitleTap: () => changeTontine(context),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            HeaderBalance(
              amount: CurrencyUtils.formatAmountForCard(
                  tontine.cashFlow.amount, currency),
              amountSize: 44,
              onTap: () => MenuWidget.open(context, CashflowView.routeName),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.detail,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w500),
                  ),
                  const Icon(Icons.chevron_right,
                      color: Colors.white, size: 20),
                ],
              ),
            ),
            if (tontine.isClosed) const TontineClosedBanner(),
            ContentWidth(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 14,
                  children: [
                    if (!tontine.isClosed) ...[
                      for (final d in provider.distributions)
                        if (d.recipient.id == memberId && d.confirmedAt == null)
                          PotReceiptCard(d, tontine.id, key: ValueKey(d.id)),
                      if (summary == null)
                        provider.homeError
                            ? RetryCard(
                                message: l10n.unableToLoadContributions,
                                onRetry: _load,
                              )
                            : const AppCard(
                                child: Padding(
                                  padding: EdgeInsets.all(24),
                                  child: Center(
                                      child: CircularProgressIndicator()),
                                ),
                              )
                      else ...[
                        if (summary.mine != null &&
                            summary.mine!.status !=
                                ContributionStatus.notConcerned)
                          _MyContribution(
                              summary.mine!, summary, loop, currency,
                              payableFund: tontine.config.fundEnabled ?? false),
                        if ((summary.group?.total ?? 0) > 0)
                          _Group(summary, memberId, loop),
                      ],
                    ],
                    if (tontine.config.parts?.isNotEmpty ?? false)
                      _PayoutOrder(tontine, summary, memberId,
                          provider.distributions, canRecordPot),
                    if (tontine.config.savingsChallengeEnabled ?? false)
                      SavingsChallengeCard(tontine, memberId),
                    // Le prochain événement ne dépend pas des versements.
                    _Links(nextUpcomingEvent(events, DateTime.now())),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const MenuWidget(),
    );
  }
}

class _MyContribution extends StatelessWidget {
  final MemberPeriodStatus mine;
  final HomeSummary summary;
  final LoopPeriod loop;
  final Currency currency;

  /// Le fonds se verse avec le même formulaire que la cotisation.
  final bool payableFund;

  const _MyContribution(this.mine, this.summary, this.loop, this.currency,
      {this.payableFund = false});

  String _money(double amount) =>
      CurrencyUtils.formatAmountForCard(amount, currency);

  String get _title => switch (loop) {
        LoopPeriod.MONTHLY =>
          l10n.myContributionOfMonth(ofMonth(summary.periodStart)),
        LoopPeriod.WEEKLY => l10n.myContributionThisWeek,
        LoopPeriod.DAILY => l10n.myContributionToday,
      };

  String get _subtitle {
    final amount = mine.contribution;
    final due = summary.dueDate;
    switch (mine.status) {
      case ContributionStatus.included:
        return l10n.includedInYourPayout;
      case ContributionStatus.paid:
        return l10n.amountPaidOn(
            _money(amount.validated), formatDayInText(mine.paidOn!));
      case ContributionStatus.toValidate:
        return l10n.amountAwaitingApproval(_money(amount.pending));
      case ContributionStatus.toPay:
      case ContributionStatus.late:
      case ContributionStatus.notConcerned:
        final expected = amount.expected;
        if (expected == null) {
          return due == null
              ? l10n.noPaymentYet
              : l10n.dueOnDate(formatDayInText(due));
        }
        if (amount.missing! < expected) {
          return l10n.amountLeftOf(_money(amount.missing!), _money(expected));
        }
        return due == null
            ? l10n.amountDue(_money(expected))
            : l10n.amountDueOn(_money(expected), formatDayInText(due));
    }
  }

  @override
  Widget build(BuildContext context) {
    final (IconData icon, Color color, StatusPill pill) = switch (mine.status) {
      ContributionStatus.paid => (
          Icons.check,
          AppColors.success,
          StatusPill.success(l10n.contributionPaid)
        ),
      ContributionStatus.included => (
          Icons.check,
          AppColors.success,
          StatusPill.success(l10n.contributionUpToDate)
        ),
      ContributionStatus.toValidate => (
          Icons.hourglass_empty,
          AppColors.warning,
          StatusPill.warning(l10n.contributionToApprove)
        ),
      ContributionStatus.late => (
          Icons.schedule,
          AppColors.error,
          StatusPill.error(l10n.contributionLate)
        ),
      _ => (
          Icons.schedule,
          AppColors.warning,
          StatusPill.warning(l10n.contributionToPay)
        ),
    };
    final unpaid = mine.status == ContributionStatus.toPay ||
        mine.status == ContributionStatus.late;
    final fundMissing = mine.fund.missing ?? 0;
    // En grand texte, la pastille passe sous le titre.
    final large = MediaQuery.textScalerOf(context).scale(16) > 20;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: color,
                child: Icon(icon, color: Colors.white, size: 26),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    CardTitle(_title),
                    Text(_subtitle, style: _bodyStyle),
                    if (fundMissing > 0)
                      Text(l10n.fundLeftToPay(_money(fundMissing)),
                          style: _bodyStyle),
                    if (large) pill,
                  ],
                ),
              ),
              if (!large) ...[const SizedBox(width: 8), pill],
            ],
          ),
          if (unpaid || (payableFund && fundMissing > 0)) ...[
            const SizedBox(height: 14),
            FilledButton(
              onPressed: () => openDepositForm(context),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                textStyle:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              child: Text(l10n.declareMyPayment, textAlign: TextAlign.center),
            ),
          ],
        ],
      ),
    );
  }
}

class _Group extends StatelessWidget {
  final HomeSummary summary;
  final int? memberId;
  final LoopPeriod loop;

  const _Group(this.summary, this.memberId, this.loop);

  /// Trois noms au plus, moi en premier. Sans le droit de voir les noms, le
  /// nombre seulement.
  String _names(List<MemberPeriodStatus> members, int count) {
    if (members.isEmpty) return '$count';
    final names = [
      if (members.any((m) => m.member.id == memberId)) l10n.youInList,
      for (final m in members)
        if (m.member.id != memberId) memberName(m.member),
    ];
    if (names.length <= 3) return names.join(', ');
    return l10n.namesAndOthers(names.length - 3, names.take(3).join(', '));
  }

  @override
  Widget build(BuildContext context) {
    final group = summary.group!;
    final title = switch (loop) {
      LoopPeriod.MONTHLY =>
        l10n.groupInMonth(monthInText(summary.periodStart)),
      LoopPeriod.WEEKLY => l10n.groupThisWeek,
      LoopPeriod.DAILY => l10n.groupToday,
    };

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            children: [
              CardTitle(title),
              Text(l10n.upToDateOutOf(group.paid, group.total),
                  style: _strong.copyWith(fontSize: 15)),
            ],
          ),
          const SizedBox(height: 10),
          _Progress(done: group.paid, total: group.total),
          if (group.unpaid > 0) ...[
            const SizedBox(height: 10),
            Text(
              l10n.waitingFor(_names(group.unpaidMembers, group.unpaid)),
              style: _bodyStyle,
            ),
          ],
          if (group.toValidate > 0) ...[
            SizedBox(height: group.unpaid > 0 ? 2 : 10),
            Text(
              l10n.toApproveList(
                  _names(group.toValidateMembers, group.toValidate)),
              style: _bodyStyle,
            ),
          ],
        ],
      ),
    );
  }
}

/// Un segment par membre, ou une seule barre quand ils seraient trop fins.
class _Progress extends StatelessWidget {
  final int done;
  final int total;
  const _Progress({required this.done, required this.total});

  static const _rest = Color(0xFFD5DBE4);

  Widget _bar(Color color, {int flex = 1}) => Expanded(
        flex: flex,
        child: Container(
          height: 8,
          decoration: BoxDecoration(
              color: color, borderRadius: BorderRadius.circular(4)),
        ),
      );

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: Row(
          spacing: 4,
          children: total <= 20
              ? [
                  for (var i = 0; i < total; i++)
                    _bar(i < done ? AppColors.success : _rest),
                ]
              : [
                  if (done > 0) _bar(AppColors.success, flex: done),
                  if (done < total) _bar(_rest, flex: total - done),
                ],
        ),
      );
}

class _PayoutOrder extends StatelessWidget {
  final Tontine tontine;
  final HomeSummary? summary;
  final int? memberId;

  final List<PotDistribution> distributions;
  final bool canRecord;

  const _PayoutOrder(this.tontine, this.summary, this.memberId,
      this.distributions, this.canRecord);

  /// Date de remise, ou bouton pour la noter.
  Widget? _handover(BuildContext context, PartOrder part,
      {VoidCallback? beforeOpen}) {
    final done = distributionOf(part, tontine, distributions);
    if (done != null) {
      return StatusPill.success(
          l10n.handedOverOn(formatDayMonth(done.distributedAt)));
    }
    if (!canRecord || !canHandOver(part, tontine, DateTime.now())) return null;
    return TextButton(
      onPressed: () {
        beforeOpen?.call();
        showPotHandoverForm(context, part);
      },
      style: TextButton.styleFrom(minimumSize: const Size(48, 44)),
      child: Text(l10n.recordHandover),
    );
  }

  Widget _row(Payout payout, {required bool isCurrent}) {
    final ids = payout.parts.map((p) => p.memberId).toSet();
    final parts = enrichPartOrders(payout.parts, tontine.members);
    final fullNames = [
      for (final id in ids)
        memberName(parts.firstWhere((p) => p.memberId == id).member),
    ];
    final alone = ids.length == 1;
    final isMe = alone && ids.first == memberId;
    final date = formatDayInText(payout.date);
    final pot = payout.pot;

    return Row(
      children: [
        InitialsAvatar(fullNames.first, highlighted: isCurrent),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isMe ? l10n.youAlone : fullNames.join(', '),
                style: isCurrent
                    ? _strong
                    : _strong.copyWith(fontWeight: FontWeight.w500),
              ),
              Text(
                !isCurrent
                    ? l10n.nextOn(date)
                    : !alone
                        ? l10n.shareThePotOn(date)
                        : isMe
                            ? l10n.youReceiveThePotOn(date)
                            : l10n.receivesThePotOn(date),
                style: _bodyStyle.copyWith(fontSize: 14),
              ),
            ],
          ),
        ),
        if (pot != null) ...[
          const SizedBox(width: 8),
          Text(
            CurrencyUtils.formatAmountForCard(pot, tontine.cashFlow.currency),
            style: _strong,
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final current = summary?.current;
    final next = summary?.next;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 6, 8, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: CardTitle(l10n.payoutOrder)),
              TextButton(
                onPressed: () => _showAll(context),
                style: TextButton.styleFrom(
                  minimumSize: const Size(48, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  textStyle: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w700),
                ),
                child: Text(l10n.seeAll),
              ),
            ],
          ),
          for (final (payout, isCurrent) in [(current, true), (next, false)])
            if (payout != null) ...[
              Padding(
                padding: const EdgeInsets.only(top: 6, right: 8, bottom: 4),
                child: _row(payout, isCurrent: isCurrent),
              ),
              // Plusieurs bénéficiaires : chacun a son bouton dans « Voir tout ».
              if (isCurrent &&
                  payout.parts.map((p) => p.memberId).toSet().length == 1)
                if (_handover(
                        context,
                        enrichPartOrders(payout.parts, tontine.members).first)
                    case final handover?)
                  Align(alignment: Alignment.centerLeft, child: handover),
            ],
        ],
      ),
    );
  }

  void _showAll(BuildContext context) {
    final parts = enrichPartOrders(tontine.config.parts!, tontine.members)
      ..sort((a, b) => a.order.compareTo(b.order));
    final now = {...?summary?.current?.parts.map((p) => p.id)};
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (sheet) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        maxChildSize: 1,
        builder: (_, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            CardTitle(l10n.payoutOrder),
            const SizedBox(height: 8),
            for (final part in parts)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: now.contains(part.id)
                      ? AppColors.primarySoft
                      : AppColors.neutralSoft,
                  foregroundColor: now.contains(part.id)
                      ? AppColors.primaryDark
                      : AppColors.textPrimary,
                  child: Text('${part.order}',
                      textScaler: TextScaler.noScaling),
                ),
                title: Text(
                  memberName(part.member),
                  style: now.contains(part.id)
                      ? _strong
                      : _strong.copyWith(fontWeight: FontWeight.w500),
                ),
                subtitle: Text(
                  part.period == null
                      ? l10n.dateNotSet
                      : formatDate(part.period!),
                  style: _bodyStyle.copyWith(fontSize: 14),
                ),
                trailing: _handover(context, part,
                    beforeOpen: () => Navigator.pop(sheet)),
              ),
          ],
        ),
      ),
    );
  }
}

class _Links extends StatelessWidget {
  final Event? nextEvent;
  const _Links(this.nextEvent);

  @override
  Widget build(BuildContext context) {
    Widget link(IconData icon, String title, String route, [String? detail]) =>
        ListTile(
          minTileHeight: 56,
          leading: Icon(icon, color: AppColors.primary),
          title:
              Text(title, style: _strong.copyWith(fontWeight: FontWeight.w500)),
          subtitle: detail == null
              ? null
              : Text(detail, style: _bodyStyle.copyWith(fontSize: 14)),
          trailing:
              const Icon(Icons.chevron_right, color: AppColors.textSecondary),
          onTap: () => Navigator.pushNamed(context, route),
        );

    final event = nextEvent;
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          link(
            Icons.calendar_today_outlined,
            l10n.events,
            EventView.routeName,
            event == null
                ? null
                : '${event.title}, ${formatWeekday(event.startDate)}',
          ),
          const Divider(height: 1, color: AppColors.border),
          link(Icons.bar_chart, l10n.reportsPenalties, RapportView.routeName),
        ],
      ),
    );
  }
}
