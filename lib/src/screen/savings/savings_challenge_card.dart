import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../localization/l10n.dart';
import '../../providers/models/savings_challenge.dart';
import '../../providers/models/tontine.dart';
import '../../providers/tontine_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/currency_utils.dart';
import '../../utils/role_permissions.dart';
import '../../widgets/app_card.dart';
import 'savings_challenge_form.dart';
import 'savings_challenge_view.dart';

const savingsNoteStyle =
    TextStyle(fontSize: 14, color: AppColors.textSecondary);

bool canManageSavings(Tontine tontine, int? memberId) =>
    !tontine.isClosed &&
    canManageReports(rolesForMemberInTontine(tontine, memberId));

/// Barre d'avancée. Le texte à côté dit la même chose aux lecteurs d'écran.
class SavingsBar extends StatelessWidget {
  final double value;
  const SavingsBar(this.value, {super.key});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: LinearProgressIndicator(
          value: value,
          minHeight: 8,
          color: AppColors.success,
          backgroundColor: AppColors.border,
          borderRadius: BorderRadius.circular(4),
        ),
      );
}

/// Résumé du défi sur l'accueil. Le bureau peut en lancer un s'il n'y en a pas.
class SavingsChallengeCard extends StatelessWidget {
  final Tontine tontine;
  final int? memberId;
  const SavingsChallengeCard(this.tontine, this.memberId, {super.key});

  @override
  Widget build(BuildContext context) {
    final challenges = context.watch<TontineProvider>().savingsChallenges;
    if (challenges == null) return const SizedBox.shrink();
    final challenge = challenges.firstOrNull;
    if (challenge == null) {
      if (!canManageSavings(tontine, memberId)) return const SizedBox.shrink();
      return AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            CardTitle(l10n.savingsChallenge),
            Text(l10n.savingsChallengeIntro, style: savingsNoteStyle),
            OutlinedButton(
              onPressed: () => showSavingsChallengeForm(context),
              style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48)),
              child: Text(l10n.startAChallenge),
            ),
          ],
        ),
      );
    }

    final mine = challenge.participant(memberId);
    String money(double amount) =>
        CurrencyUtils.formatAmountForCard(amount, challenge.currency);
    final saved = mine == null ? 0.0 : challenge.savedFor(mine.steps);
    return AppCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: () =>
            Navigator.pushNamed(context, SavingsChallengeView.routeName),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              Row(
                children: [
                  Expanded(child: CardTitle(challenge.title)),
                  const Icon(Icons.chevron_right,
                      color: AppColors.textSecondary),
                ],
              ),
              Text(savingsStatus(challenge, DateTime.now()),
                  style: savingsNoteStyle),
              if (mine != null) ...[
                SavingsBar(saved / challenge.goal),
                Text(l10n.youSavedOf(money(saved), money(challenge.goal)),
                    style: savingsNoteStyle),
              ] else
                Text(
                  l10n.savingsParticipants(challenge.participants.length),
                  style: savingsNoteStyle,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// « Semaine 3 sur 52 », « Commence le 4 janvier », « Terminé » ou « Arrêté ».
String savingsStatus(SavingsChallenge challenge, DateTime now) {
  if (challenge.stoppedAt != null) return l10n.challengeStopped;
  if (challenge.isOver(now)) return l10n.challengeFinished;
  final step = challenge.startedSteps(now);
  if (step == 0) return l10n.startsOn(formatDayInText(challenge.startDate));
  return challenge.rhythm == SavingsRhythm.WEEKLY
      ? l10n.weekOf(step, challenge.stepCount)
      : l10n.monthOf(step, challenge.stepCount);
}
