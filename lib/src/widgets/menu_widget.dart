import '../localization/l10n.dart';
import 'package:flutter/material.dart';

import '../config/feature_flags.dart';
import '../screen/casflow/cashflow_view.dart';
import '../screen/loan/loan_view.dart';
import '../screen/member/account_view.dart';
import '../screen/member/member_view.dart';
import '../screen/dashboard_view.dart';
import '../theme/app_theme.dart';

const _routes = [
  DashboardView.routeName,
  CashflowView.routeName,
  MemberView.routeName,
  if (kLoansEnabled) LoanView.routeName,
  AccountView.routeName,
];

/// Barre du bas. L'accueil reste sous les autres onglets : le retour d'Android
/// y ramène toujours.
class MenuWidget extends StatelessWidget {
  const MenuWidget({super.key});

  static void open(BuildContext context, String route) {
    if (ModalRoute.of(context)?.settings.name == route) return;
    final navigator = Navigator.of(context);
    if (route != DashboardView.routeName) {
      navigator.pushNamedAndRemoveUntil(
          route, (r) => r.settings.name == DashboardView.routeName);
      return;
    }
    var found = false;
    navigator.popUntil((r) {
      found = r.settings.name == DashboardView.routeName;
      return found || r.isFirst;
    });
    if (!found) navigator.pushReplacementNamed(route);
  }

  @override
  Widget build(BuildContext context) {
    final index = _routes.indexOf(ModalRoute.of(context)?.settings.name ?? '');

    NavigationDestination item(IconData icon, IconData selected, String label) =>
        NavigationDestination(
          icon: Icon(icon),
          selectedIcon: Icon(selected),
          label: label,
        );

    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: NavigationBar(
        selectedIndex: index < 0 ? 0 : index,
        onDestinationSelected: (i) => open(context, _routes[i]),
        destinations: [
          item(Icons.home_outlined, Icons.home, l10n.home),
          item(Icons.account_balance_wallet_outlined,
              Icons.account_balance_wallet, l10n.treasury),
          item(Icons.people_outline, Icons.people, l10n.members),
          if (kLoansEnabled)
            item(Icons.trending_up_outlined, Icons.trending_up, l10n.loans),
          item(Icons.person_outline, Icons.person, l10n.account),
        ],
      ),
    );
  }
}
