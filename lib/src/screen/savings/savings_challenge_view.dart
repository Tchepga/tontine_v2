import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../localization/l10n.dart';
import '../../providers/auth_provider.dart';
import '../../providers/models/savings_challenge.dart';
import '../../providers/tontine_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/currency_utils.dart';
import '../../utils/submit_guard.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_header.dart';
import 'savings_challenge_card.dart';
import 'savings_challenge_form.dart';

/// Le dernier défi, l'avancée de chacun, puis les défis passés.
class SavingsChallengeView extends StatefulWidget {
  const SavingsChallengeView({super.key});
  static const routeName = '/savings-challenge';

  @override
  State<SavingsChallengeView> createState() => _SavingsChallengeViewState();
}

class _SavingsChallengeViewState extends State<SavingsChallengeView> {
  final _guard = SubmitGuard();
  bool _saving = false;

  Future<void> _run(Future<void> Function() action) => _guard.run(() async {
        final messenger = ScaffoldMessenger.of(context);
        setState(() => _saving = true);
        try {
          await action();
        } catch (e) {
          messenger.showSnackBar(SnackBar(
              content: Text(errorText(e)), backgroundColor: AppColors.error));
        } finally {
          if (mounted) setState(() => _saving = false);
        }
      });

  Future<void> _confirm(
      String question, String action, Future<void> Function() onYes) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        content: Text(question),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(l10n.keep),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            child: Text(action),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) await _run(onYes);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TontineProvider>();
    final memberId = context.watch<AuthProvider>().currentUser?.id;
    final tontine = provider.currentTontine;
    final challenges = provider.savingsChallenges ?? const [];
    final now = DateTime.now();
    final challenge = challenges.firstOrNull;
    final canManage = tontine != null && canManageSavings(tontine, memberId);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppHeader(title: l10n.savingsChallenge, showBack: true),
      body: RefreshIndicator(
        onRefresh: provider.loadSavingsChallenges,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            ContentWidth(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 14,
                  children: [
                    if (tontine == null || challenge == null)
                      Text(l10n.noChallengeYet, textAlign: TextAlign.center)
                    else ...[
                      _Summary(challenge, now),
                      if (challenge.participant(memberId) case final mine?)
                        _MySteps(
                          challenge: challenge,
                          mine: mine,
                          now: now,
                          onChanged: _saving ||
                                  tontine.isClosed ||
                                  challenge.stoppedAt != null
                              ? null
                              : (step, done) => _run(() =>
                                  provider.setSavingsStep(
                                      tontine.id, challenge.id, step, done)),
                        )
                      else if (!tontine.isClosed && !challenge.isOver(now))
                        _Join(_saving
                            ? null
                            : () => _run(() => provider.joinSavingsChallenge(
                                tontine.id, challenge.id))),
                      _Progress(challenge, memberId),
                      if (canManage && challenge.isOver(now))
                        OutlinedButton(
                          onPressed: () => showSavingsChallengeForm(context),
                          style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(48)),
                          child: Text(l10n.startAChallenge),
                        ),
                      if (!tontine.isClosed &&
                          challenge.participant(memberId) != null)
                        TextButton(
                          onPressed: _saving
                              ? null
                              : () => _confirm(
                                  l10n.leaveChallengeQuestion,
                                  l10n.leaveTheChallenge,
                                  () => provider.leaveSavingsChallenge(
                                      tontine.id, challenge.id)),
                          child: Text(l10n.leaveTheChallenge),
                        ),
                      if (canManage && !challenge.isOver(now))
                        TextButton(
                          onPressed: _saving
                              ? null
                              : () => _confirm(
                                  l10n.stopChallengeQuestion,
                                  l10n.stopTheChallenge,
                                  () => provider.stopSavingsChallenge(
                                      tontine.id, challenge.id)),
                          style: TextButton.styleFrom(
                              foregroundColor: AppColors.error),
                          child: Text(l10n.stopTheChallenge),
                        ),
                      if (challenges.length > 1)
                        AppCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              CardTitle(l10n.pastChallenges),
                              for (final past in challenges.skip(1))
                                ExpansionTile(
                                  tilePadding: EdgeInsets.zero,
                                  shape: const Border(),
                                  title: Text(past.title),
                                  subtitle: Text(formatDate(past.startDate),
                                      style: savingsNoteStyle),
                                  children: [
                                    _ParticipantList(past, memberId)
                                  ],
                                ),
                            ],
                          ),
                        ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  final SavingsChallenge challenge;
  final DateTime now;
  const _Summary(this.challenge, this.now);

  @override
  Widget build(BuildContext context) {
    String money(double amount) =>
        CurrencyUtils.formatAmountForCard(amount, challenge.currency);
    final first = money(challenge.firstAmount);
    final more = money(challenge.increment);
    final weekly = challenge.rhythm == SavingsRhythm.WEEKLY;
    final rule = challenge.increment == 0
        ? (weekly ? l10n.sameEachWeek(first) : l10n.sameEachMonth(first))
        : (weekly
            ? l10n.growsEachWeek(first, more)
            : l10n.growsEachMonth(first, more));
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          CardTitle(challenge.title),
          Text(savingsStatus(challenge, now), style: savingsNoteStyle),
          Text(rule),
          Text(l10n.goalForEach(money(challenge.goal)),
              style: const TextStyle(fontWeight: FontWeight.w700)),
          Text(l10n.savingsStayWithMembers, style: savingsNoteStyle),
        ],
      ),
    );
  }
}

class _Join extends StatelessWidget {
  final VoidCallback? onJoin;
  const _Join(this.onJoin);

  @override
  Widget build(BuildContext context) => AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Text(l10n.joiningShowsYourProgress),
            FilledButton(
              onPressed: onJoin,
              style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48)),
              child: Text(l10n.joinTheChallenge),
            ),
          ],
        ),
      );
}

/// Mes étapes commencées, la plus récente en haut, et la prochaine.
class _MySteps extends StatefulWidget {
  final SavingsChallenge challenge;
  final SavingsParticipant mine;
  final DateTime now;
  final void Function(int step, bool done)? onChanged;
  const _MySteps({
    required this.challenge,
    required this.mine,
    required this.now,
    required this.onChanged,
  });

  @override
  State<_MySteps> createState() => _MyStepsState();
}

class _MyStepsState extends State<_MySteps> {
  static const _shown = 4;
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final challenge = widget.challenge;
    final steps = widget.mine.steps;
    final started = challenge.startedSteps(widget.now);
    String money(double amount) =>
        CurrencyUtils.formatAmountForCard(amount, challenge.currency);
    final saved = challenge.savedFor(steps);
    // Les étapes oubliées restent visibles, même anciennes.
    final visible = [
      for (var step = started; step >= 1; step--)
        if (_all || step > started - _shown || !steps.contains(step)) step,
    ];
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          CardTitle(l10n.mySavings),
          SavingsBar(saved / challenge.goal),
          Text(l10n.youSavedOf(money(saved), money(challenge.goal)),
              style: savingsNoteStyle),
          for (final step in visible)
            CheckboxListTile.adaptive(
              key: ValueKey(step),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(money(challenge.amountOf(step))),
              subtitle: Text(
                '${challenge.rhythm == SavingsRhythm.WEEKLY ? l10n.weekNumber(step) : l10n.monthNumber(step)}, '
                '${l10n.fromDate(formatDayInText(challenge.stepStart(step)))}',
                style: savingsNoteStyle,
              ),
              value: steps.contains(step),
              onChanged: widget.onChanged == null
                  ? null
                  : (done) => widget.onChanged!(step, done ?? false),
            ),
          if (!_all && visible.length < started)
            TextButton(
              onPressed: () => setState(() => _all = true),
              child: Text(l10n.seeAll),
            ),
          if (started < challenge.stepCount && challenge.stoppedAt == null)
            Text(
              l10n.nextAmountOn(
                  money(challenge.amountOf(started + 1)),
                  formatDayInText(challenge.stepStart(started + 1))),
              style: savingsNoteStyle,
            ),
        ],
      ),
    );
  }
}

class _Progress extends StatelessWidget {
  final SavingsChallenge challenge;
  final int? memberId;
  const _Progress(this.challenge, this.memberId);

  @override
  Widget build(BuildContext context) => AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            CardTitle(l10n.everyonesProgress),
            if (challenge.participants.isEmpty)
              Text(l10n.savingsParticipants(0), style: savingsNoteStyle)
            else
              _ParticipantList(challenge, memberId),
          ],
        ),
      );
}

/// Moi en premier, puis les plus avancés.
class _ParticipantList extends StatelessWidget {
  final SavingsChallenge challenge;
  final int? memberId;
  const _ParticipantList(this.challenge, this.memberId);

  @override
  Widget build(BuildContext context) {
    bool isMe(SavingsParticipant p) => p.member.id == memberId;
    final sorted = [...challenge.participants]..sort((a, b) {
        if (isMe(a) != isMe(b)) return isMe(a) ? -1 : 1;
        final order = challenge
            .savedFor(b.steps)
            .compareTo(challenge.savedFor(a.steps));
        return order != 0
            ? order
            : memberName(a.member).compareTo(memberName(b.member));
      });
    return Column(
      children: [
        for (final p in sorted)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              spacing: 12,
              children: [
                InitialsAvatar(memberName(p.member), highlighted: isMe(p)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 4,
                    children: [
                      Text(isMe(p) ? l10n.youAlone : memberName(p.member),
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      SavingsBar(
                          challenge.savedFor(p.steps) / challenge.goal),
                      Text(
                        l10n.savedInSteps(
                            CurrencyUtils.formatAmountForCard(
                                challenge.savedFor(p.steps),
                                challenge.currency),
                            p.steps.length,
                            challenge.stepCount),
                        style: savingsNoteStyle,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
