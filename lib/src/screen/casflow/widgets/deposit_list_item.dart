import '../../../localization/l10n.dart';
import 'package:flutter/material.dart';
import '../../../providers/models/deposit.dart';
import '../../../providers/models/enum/status_deposit.dart';
import '../../../utils/currency_utils.dart';
import '../../../utils/deposit_kind.dart';
import '../../../utils/fund_rule.dart';
import '../../../widgets/app_card.dart';
import '../../../providers/tontine_provider.dart';
import '../../../theme/app_theme.dart';
import 'deposit_details_dialog.dart';
import '../../../utils/dialog_utils.dart';

class DepositListItem extends StatelessWidget {
  final Deposit deposit;
  final TontineProvider tontineProvider;
  final int tontineId;

  /// Montre seulement ce qui va au fonds.
  final bool fundOnly;

  const DepositListItem({
    super.key,
    required this.deposit,
    required this.tontineProvider,
    required this.tontineId,
    this.fundOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    final author = deposit.author;
    final kind = depositKindOf(deposit).label;
    final name = author == null ? kind : memberName(author);
    final date = formatDayInText(deposit.creationDate);
    final validated = deposit.status == StatusDeposit.VALIDATED;
    final amount =
        CurrencyUtils.formatAmountForCard(
            fundOnly ? fundPartOf(deposit) : deposit.amount, deposit.currency);

    return InkWell(
      onTap: () => _showDetails(context),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 62),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              InitialsAvatar(name),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      author == null ? date : '$kind, $date',
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    if (deposit.fundAmount > 0 && !fundOnly)
                      Text(
                        l10n.includingFund(CurrencyUtils.formatAmountForCard(
                            deposit.fundAmount, deposit.currency)),
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    if (!validated)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: deposit.status == StatusDeposit.PENDING
                            ? StatusPill.warning(deposit.status.displayName)
                            : StatusPill.error(deposit.status.displayName),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              ConstrainedBox(
                constraints: BoxConstraints(
                    maxWidth: MediaQuery.sizeOf(context).width * 0.4),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    validated && deposit.amount > 0 ? '+$amount' : amount,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: validated
                          ? AppColors.textPrimary
                          : AppColors.textSecondary,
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

  void _showDetails(BuildContext context) {
    final messenger = ScaffoldMessenger.of(context);
    showAppDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return DepositDetailsDialog(
          deposit: deposit,
          tontineProvider: tontineProvider,
          tontineId: tontineId,
          hostMessenger: messenger,
          hostContext: context,
        );
      },
    );
  }
}
