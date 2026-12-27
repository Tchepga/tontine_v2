import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../localization/l10n.dart';
import '../../../providers/models/enum/currency.dart';
import '../../../providers/models/member_contribution.dart';
import '../../../providers/tontine_provider.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/currency_utils.dart';
import '../../../widgets/app_card.dart';

/// Part de la caisse par membre, réservée au bureau.
class MemberContributionsSection extends StatelessWidget {
  final Currency currency;
  final VoidCallback onRetry;

  const MemberContributionsSection({
    super.key,
    required this.currency,
    required this.onRetry,
  });

  String _money(double amount) =>
      CurrencyUtils.formatAmountForCard(amount, currency);

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TontineProvider>();
    if (provider.contributionsError) {
      return RetryCard(message: l10n.unableToLoadShares, onRetry: onRetry);
    }
    if (!provider.contributionsLoaded) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    final members = [...provider.contributions]
      ..sort((a, b) => b.shareAmount.compareTo(a.shareAmount));
    if (members.isEmpty) {
      return AppCard(
        child: Text(l10n.noContributionRecorded, textAlign: TextAlign.center),
      );
    }
    final highest = members.first.shareAmount;

    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          for (final (i, member) in members.indexed) ...[
            if (i > 0) const Divider(height: 1, color: AppColors.border),
            _row(member, highest),
          ],
        ],
      ),
    );
  }

  Widget _row(MemberContribution member, double highest) {
    final percent =
        NumberFormat('0.#', numberLocale).format(member.sharePercent);
    const small = TextStyle(fontSize: 14, color: AppColors.textSecondary);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            children: [
              Text(
                member.displayName,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                        text: numberLocale == 'en_GB'
                            ? '$percent%   '
                            : '$percent %   ',
                        style: small),
                    TextSpan(
                      text: _money(member.shareAmount),
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ExcludeSemantics(
            child: LinearProgressIndicator(
              value: highest <= 0
                  ? 0
                  : (member.shareAmount / highest).clamp(0.0, 1.0),
              minHeight: 6,
              borderRadius: BorderRadius.circular(3),
              color: AppColors.primary,
              backgroundColor: const Color(0xFFE6EAF0),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            [
              '${l10n.contributed} ${_money(member.totalApproved)}',
              if (member.totalPending > 0)
                l10n.pending2(_money(member.totalPending)),
            ].join(', '),
            style: small,
          ),
        ],
      ),
    );
  }
}
