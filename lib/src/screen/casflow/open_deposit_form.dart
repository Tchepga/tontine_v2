import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../localization/l10n.dart';
import '../../providers/tontine_provider.dart';
import '../../theme/app_theme.dart';
import 'edit_mouvement.dart';

/// Ouvre le formulaire de versement, ou explique pourquoi il est fermé.
Future<void> openDepositForm(BuildContext context) async {
  final provider = context.read<TontineProvider>();
  if (provider.canAddDeposit()) {
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const EditMouvement()));
    return;
  }
  final tontine = provider.currentTontine;
  final count = tontine?.members.length ?? 0;
  final max = tontine?.config.countMaxMember ?? 0;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        count != max
            ? l10n.paymentsOpenOnceTheTontineIsFull(count, max)
            : l10n.firstSetThePayoutOrderInThe,
      ),
      backgroundColor: AppColors.warning,
    ),
  );
}
