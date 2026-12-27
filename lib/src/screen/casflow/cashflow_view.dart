import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/models/tontine.dart';
import '../../providers/models/deposit.dart';
import '../../providers/tontine_provider.dart';
import '../../widgets/action_menu.dart';
import '../../widgets/menu_widget.dart';
import '../../widgets/modern_card.dart';
import '../../widgets/responsive_padding.dart';
import '../../utils/responsive_helper.dart';
import '../../theme/app_theme.dart';
import 'edit_mouvement.dart';
import 'widgets/deposit_list_item.dart';
import 'widgets/member_contributions_section.dart';
import 'package:tontine_v2/src/providers/models/enum/currency.dart';
import '../../utils/currency_utils.dart';
import '../../providers/models/enum/deposit_type.dart';
import '../../providers/models/enum/status_deposit.dart';
import '../../providers/auth_provider.dart';
import '../../utils/role_permissions.dart';
import '../../widgets/tontine_closed_banner.dart';

class CashflowView extends StatefulWidget {
  const CashflowView({super.key});
  static const routeName = '/cashflow';

  @override
  State<CashflowView> createState() => _CashflowViewState();
}

class _CashflowViewState extends State<CashflowView> {
  DepositType? _selectedType;
  final ScrollController _scrollController = ScrollController();
  Timer? _searchDebounce;
  int? _loadedTontineId;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    Future.microtask(() {
      if (!mounted) return;
      final tontineProvider =
          Provider.of<TontineProvider>(context, listen: false);
      if (tontineProvider.currentTontine != null) {
        final tontineId = tontineProvider.currentTontine!.id;
        _loadedTontineId = tontineId;
        tontineProvider.loadDeposits(tontineId);
        tontineProvider.loadPendingDeposits(tontineId);
        tontineProvider.loadContributions(tontineId);
      }
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 200) {
      final tontineId = _loadedTontineId;
      if (tontineId == null) return;
      Provider.of<TontineProvider>(context, listen: false)
          .loadMoreDeposits(tontineId);
    }
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      final tontineId = _loadedTontineId;
      if (tontineId == null || !mounted) return;
      Provider.of<TontineProvider>(context, listen: false)
          .loadDeposits(tontineId, reset: true, search: value);
    });
  }

  List<Deposit> _filterDepositsByType(List<Deposit> deposits) {
    if (_selectedType == null) return deposits;
    return deposits.where((d) => d.type == _selectedType).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<TontineProvider, AuthProvider>(
      builder: (context, tontineProvider, authProvider, child) {
        final currentTontine = tontineProvider.currentTontine;
        final deposits = tontineProvider.deposits;
        final roles =
            tontineProvider.rolesInCurrentTontine(authProvider.currentUser?.id);
        final canValidate =
            canValidateDeposits(roles) && tontineProvider.canWriteToCurrentTontine;
        final canViewContributions = canManageTreasury(roles);
        final canAddDeposit = tontineProvider.canWriteToCurrentTontine;

        final filteredDeposits = _filterDepositsByType(deposits);
        final showInitialLoading =
            tontineProvider.loadingDeposits && deposits.isEmpty;
        final showBottomLoader = tontineProvider.loadingMoreDeposits;

        return Scaffold(
          appBar: ActionMenu(title: 'Trésorerie', showBackButton: true),
          drawer: const AppDrawer(),
          body: Column(
            children: [
              if (tontineProvider.isCurrentTontineClosed)
                const TontineClosedBanner(),
              Expanded(
                child: showInitialLoading
                    ? const Center(child: CircularProgressIndicator())
                    : CustomScrollView(
                        controller: _scrollController,
                        slivers: [
                          SliverPadding(
                            padding: ResponsiveHelper.getAdaptivePadding(
                              context,
                              all: 16.0,
                            ),
                            sliver: SliverList(
                              delegate: SliverChildListDelegate([
                                _buildBalanceCard(context, currentTontine),
                                if (canViewContributions &&
                                    currentTontine != null) ...[
                                  ResponsiveSpacing(height: 16),
                                  MemberContributionsSection(
                                    currency: currentTontine.cashFlow.currency,
                                  ),
                                ],
                                ResponsiveSpacing(height: 16),
                                _buildFiltersSection(context),
                                ResponsiveSpacing(height: 16),
                                if (canValidate) ...[
                                  _buildPendingDepositsSection(
                                    context,
                                    tontineProvider.pendingDeposits,
                                    tontineProvider,
                                    currentTontine!.id,
                                  ),
                                  ResponsiveSpacing(height: 16),
                                ],
                                _buildSectionTitle(
                                  context,
                                  'Mouvements',
                                  Icons.list_alt,
                                  total: tontineProvider.totalDeposits,
                                ),
                                ResponsiveSpacing(height: 16),
                              ]),
                            ),
                          ),
                          if (filteredDeposits.isEmpty)
                            SliverPadding(
                              padding: ResponsiveHelper.getAdaptivePadding(
                                context,
                                horizontal: 16.0,
                              ),
                              sliver: SliverToBoxAdapter(
                                child: _buildEmptyState(context),
                              ),
                            )
                          else
                            SliverPadding(
                              padding: ResponsiveHelper.getAdaptivePadding(
                                context,
                                horizontal: 16.0,
                              ),
                              sliver: SliverList(
                                delegate: SliverChildBuilderDelegate(
                                  (context, index) {
                                    if (index >= filteredDeposits.length) {
                                      return Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 16,
                                        ),
                                        child: Center(
                                          child: SizedBox(
                                            width: 24,
                                            height: 24,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: AppColors.primary,
                                            ),
                                          ),
                                        ),
                                      );
                                    }
                                    final deposit = filteredDeposits[index];
                                    return DepositListItem(
                                      deposit: deposit,
                                      tontineProvider: tontineProvider,
                                      tontineId: currentTontine!.id,
                                    );
                                  },
                                  childCount: filteredDeposits.length +
                                      (showBottomLoader ? 1 : 0),
                                ),
                              ),
                            ),
                          const SliverPadding(padding: EdgeInsets.only(bottom: 80)),
                        ],
                      ),
              ),
            ],
          ),
          floatingActionButton: canAddDeposit
              ? FloatingActionButton(
                  heroTag: 'cashflow_fab',
                  onPressed: () => _showAddDeposit(
                      context, tontineProvider, currentTontine!.id),
                  child: const Icon(Icons.add),
                )
              : null,
          bottomNavigationBar: const MenuWidget(),
        );
      },
    );
  }

  Widget _buildBalanceCard(BuildContext context, Tontine? currentTontine) {
    final cardPadding = ResponsiveHelper.getAdaptivePadding(context, all: 20.0);
    final iconPadding = ResponsiveHelper.getAdaptivePadding(context, all: 12.0);
    final iconSize = ResponsiveHelper.getAdaptiveIconSize(context, base: 32.0);
    final spacing = ResponsiveHelper.getAdaptiveSpacing(context, base: 16.0);
    final fontSize = ResponsiveHelper.getAdaptiveValue(
      context,
      small: 24.0,
      medium: 26.0,
      large: 28.0,
    );

    return ModernCard(
      type: ModernCardType.primary,
      icon: Icons.account_balance_wallet,
      title: 'Solde actuel',
      padding: cardPadding,
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: iconPadding,
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha(30),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.monetization_on,
                  color: AppColors.primary,
                  size: iconSize,
                ),
              ),
              SizedBox(width: spacing),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      CurrencyUtils.formatAmountForCard(
                          currentTontine?.cashFlow.amount ?? 0,
                          currentTontine?.cashFlow.currency ?? Currency.EUR),
                      style: TextStyle(
                        fontSize: fontSize,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    SizedBox(height: spacing * 0.25),
                    Text(
                      'Trésorerie disponible',
                      style: TextStyle(
                        fontSize: ResponsiveHelper.getAdaptiveValue(
                          context,
                          small: 12.0,
                          medium: 13.0,
                          large: 14.0,
                        ),
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFiltersSection(BuildContext context) {
    final cardPadding = ResponsiveHelper.getAdaptivePadding(context, all: 16.0);
    final spacing = ResponsiveHelper.getAdaptiveSpacing(context, base: 12.0);
    final contentPadding = ResponsiveHelper.getAdaptivePadding(
      context,
      horizontal: 12.0,
      vertical: 8.0,
    );

    return ModernCard(
      type: ModernCardType.info,
      padding: cardPadding,
      child: Column(
        children: [
          DropdownButtonFormField<DepositType>(
            initialValue: _selectedType,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: 'Type',
              prefixIcon: const Icon(Icons.filter_list),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: contentPadding,
            ),
            items: [
              const DropdownMenuItem<DepositType>(
                value: null,
                child: Text('Tous', overflow: TextOverflow.ellipsis),
              ),
              ...DepositType.values.map((type) => DropdownMenuItem(
                    value: type,
                    child: Text(
                      type.displayName,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ))
            ],
            onChanged: (value) {
              setState(() {
                _selectedType = value;
              });
            },
          ),
          SizedBox(height: spacing),
          TextField(
            decoration: InputDecoration(
              labelText: 'Nom',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: contentPadding,
            ),
            onChanged: _onSearchChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(
    BuildContext context,
    String title,
    IconData icon, {
    int? total,
  }) {
    final iconPadding = ResponsiveHelper.getAdaptivePadding(context, all: 8.0);
    final iconSize = ResponsiveHelper.getAdaptiveIconSize(context, base: 20.0);
    final spacing = ResponsiveHelper.getAdaptiveSpacing(context, base: 12.0);
    final fontSize = ResponsiveHelper.getAdaptiveValue(
      context,
      small: 16.0,
      medium: 17.0,
      large: 18.0,
    );

    final label = total != null && total > 0 ? '$title ($total)' : title;

    return Row(
      children: [
        Container(
          padding: iconPadding,
          decoration: BoxDecoration(
            color: AppColors.primary.withAlpha(20),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: AppColors.primary,
            size: iconSize,
          ),
        ),
        SizedBox(width: spacing),
        Text(
          label,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildPendingDepositsSection(
    BuildContext context,
    List<Deposit> pendingDeposits,
    TontineProvider tontineProvider,
    int tontineId,
  ) {
    if (pendingDeposits.isEmpty) return const SizedBox.shrink();

    return ModernCard(
      type: ModernCardType.warning,
      icon: Icons.pending_actions,
      title: 'Versements en attente (${pendingDeposits.length})',
      child: Column(
        children: [
          ...pendingDeposits.take(3).map((deposit) => _buildPendingDepositItem(
              context, deposit, tontineProvider, tontineId)),
          if (pendingDeposits.length > 3)
            Padding(
              padding: EdgeInsets.only(
                top: ResponsiveHelper.getAdaptiveSpacing(context, base: 8.0),
              ),
              child: Text(
                '+ ${pendingDeposits.length - 3} autres en attente',
                style: TextStyle(
                  fontSize: ResponsiveHelper.getAdaptiveValue(
                    context,
                    small: 11.0,
                    medium: 11.5,
                    large: 12.0,
                  ),
                  color: AppColors.textSecondary,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPendingDepositItem(BuildContext context, Deposit deposit,
      TontineProvider tontineProvider, int tontineId) {
    final itemPadding = ResponsiveHelper.getAdaptivePadding(context, all: 12.0);
    final itemMargin = ResponsiveHelper.getAdaptiveSpacing(context, base: 8.0);
    final author = deposit.author;
    final String authorLabel;
    if (author == null) {
      authorLabel = '—';
    } else {
      final n = '${author.firstname ?? ''} ${author.lastname ?? ''}'.trim();
      authorLabel = n.isEmpty ? '—' : n;
    }

    return Container(
      margin: EdgeInsets.only(bottom: itemMargin),
      padding: itemPadding,
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(50),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.warning.withAlpha(50)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  authorLabel,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                    fontSize: ResponsiveHelper.getAdaptiveValue(
                      context,
                      small: 13.0,
                      medium: 14.0,
                      large: 14.0,
                    ),
                  ),
                ),
                Text(
                  CurrencyUtils.formatAmountForCard(
                      deposit.amount, deposit.currency),
                  style: TextStyle(
                    fontSize: ResponsiveHelper.getAdaptiveValue(
                      context,
                      small: 12.0,
                      medium: 13.0,
                      large: 14.0,
                    ),
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: [
              IconButton(
                onPressed: () => _validateDeposit(
                  deposit.id,
                  tontineProvider,
                  tontineId,
                ),
                icon: Icon(
                  Icons.check_circle,
                  color: AppColors.success,
                  size:
                      ResponsiveHelper.getAdaptiveIconSize(context, base: 24.0),
                ),
                tooltip: 'Valider',
              ),
              IconButton(
                onPressed: () =>
                    _rejectDeposit(deposit.id, tontineProvider, tontineId),
                icon: Icon(
                  Icons.cancel,
                  color: AppColors.error,
                  size:
                      ResponsiveHelper.getAdaptiveIconSize(context, base: 24.0),
                ),
                tooltip: 'Rejeter',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final cardPadding = ResponsiveHelper.getAdaptivePadding(context, all: 32.0);
    final iconPadding = ResponsiveHelper.getAdaptivePadding(context, all: 16.0);
    final iconSize = ResponsiveHelper.getAdaptiveIconSize(context, base: 48.0);

    return ModernCard(
      type: ModernCardType.info,
      padding: cardPadding,
      child: Column(
        children: [
          Container(
            padding: iconPadding,
            decoration: BoxDecoration(
              color: AppColors.textSecondary.withAlpha(20),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.inbox,
              size: iconSize,
              color: AppColors.textSecondary,
            ),
          ),
          ResponsiveSpacing(height: 16),
          Text(
            'Aucun mouvement trouvé',
            style: TextStyle(
              fontSize: ResponsiveHelper.getAdaptiveValue(
                context,
                small: 16.0,
                medium: 17.0,
                large: 18.0,
              ),
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          ResponsiveSpacing(height: 8),
          Text(
            'Ajustez vos filtres ou ajoutez un nouveau mouvement',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: ResponsiveHelper.getAdaptiveValue(
                context,
                small: 12.0,
                medium: 13.0,
                large: 14.0,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _validateDeposit(
      int depositId, TontineProvider tontineProvider, int tontineId) async {
    try {
      await tontineProvider.validateDeposit(
          tontineId, depositId, StatusDeposit.VALIDATED);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Versement validé avec succès'),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur lors de la validation: ${e.toString()}'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  Future<void> _rejectDeposit(
      int depositId, TontineProvider tontineProvider, int tontineId) async {
    try {
      await tontineProvider.validateDeposit(
          tontineId, depositId, StatusDeposit.REJECTED);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Versement rejeté avec succès'),
          backgroundColor: AppColors.error,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur lors du rejet: ${e.toString()}'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  void _showAddDeposit(
      BuildContext context, TontineProvider tontineProvider, int tontineId) {
    if (tontineProvider.canAddDeposit()) {
      Navigator.of(context)
          .push(
        MaterialPageRoute(
          builder: (context) => const EditMouvement(),
        ),
      )
          .then((_) {
        tontineProvider.loadTontines();
        tontineProvider.loadDeposits(tontineId, reset: true);
        tontineProvider.loadPendingDeposits(tontineId);
        tontineProvider.loadContributions(tontineId);
      });
    } else {
      final tontine = tontineProvider.currentTontine;
      final count = tontine?.members.length ?? 0;
      final max = tontine?.config.countMaxMember ?? 0;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            count != max
                ? 'Les versements s\'ouvrent quand la tontine est complète '
                    '($count membres sur $max). Ajoutez des membres ou modifiez '
                    'le maximum dans les réglages.'
                : 'Définissez d\'abord l\'ordre de passage dans les réglages.',
          ),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }
}
