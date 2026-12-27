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
import '../../utils/deposit_grouping.dart';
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
  bool _showAllPending = false;
  final ScrollController _scrollController = ScrollController();
  Timer? _searchDebounce;
  int? _loadedTontineId;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    Future.microtask(() {
      if (!mounted) return;
      final tontineProvider = Provider.of<TontineProvider>(
        context,
        listen: false,
      );
      if (tontineProvider.currentTontine != null) {
        final tontineId = tontineProvider.currentTontine!.id;
        _loadedTontineId = tontineId;
        tontineProvider.loadDeposits(tontineId, clearFilters: true);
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
      Provider.of<TontineProvider>(
        context,
        listen: false,
      ).loadMoreDeposits(tontineId);
    }
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      final tontineId = _loadedTontineId;
      if (tontineId == null || !mounted) return;
      Provider.of<TontineProvider>(
        context,
        listen: false,
      ).loadDeposits(tontineId, reset: true, search: value);
    });
  }

  Future<void> _refresh(TontineProvider provider) async {
    final tontineId = _loadedTontineId;
    if (tontineId == null) return;
    await Future.wait([
      provider.loadTontines(),
      provider.loadDeposits(tontineId),
      provider.loadPendingDeposits(tontineId),
      provider.loadContributions(tontineId),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<TontineProvider, AuthProvider>(
      builder: (context, tontineProvider, authProvider, child) {
        final currentTontine = tontineProvider.currentTontine;
        final deposits = tontineProvider.deposits;
        final roles = tontineProvider.rolesInCurrentTontine(
          authProvider.currentUser?.id,
        );
        final canValidate =
            canValidateDeposits(roles) &&
            tontineProvider.canWriteToCurrentTontine;
        final canViewContributions = canManageTreasury(roles);
        final canAddDeposit = tontineProvider.canWriteToCurrentTontine;

        final rows = withMonthHeaders(deposits);

        return Scaffold(
          appBar: ActionMenu(title: 'Trésorerie', showBackButton: true),
          drawer: const AppDrawer(),
          body: Column(
            children: [
              if (tontineProvider.isCurrentTontineClosed)
                const TontineClosedBanner(),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => _refresh(tontineProvider),
                  child: CustomScrollView(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      SliverPadding(
                        padding: ResponsiveHelper.getAdaptivePadding(
                          context,
                          all: 16.0,
                        ),
                        sliver: SliverList(
                          delegate: SliverChildListDelegate([
                            _buildBalanceCard(
                              context,
                              currentTontine,
                              showContributions: canViewContributions,
                            ),
                            ResponsiveSpacing(height: 16),
                            if (canValidate &&
                                tontineProvider
                                    .pendingDeposits
                                    .isNotEmpty) ...[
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
                            ResponsiveSpacing(height: 12),
                            _buildFilters(tontineProvider),
                            ResponsiveSpacing(height: 8),
                          ]),
                        ),
                      ),
                      SliverPadding(
                        padding: ResponsiveHelper.getAdaptivePadding(
                          context,
                          horizontal: 16.0,
                        ),
                        sliver: deposits.isEmpty
                            ? SliverToBoxAdapter(
                                child: tontineProvider.loadingDeposits
                                    ? _buildLoader()
                                    : tontineProvider.depositsError
                                    ? _buildErrorState(tontineProvider)
                                    : _buildEmptyState(context),
                              )
                            : SliverList(
                                delegate: SliverChildBuilderDelegate((
                                  context,
                                  index,
                                ) {
                                  if (index == rows.length) {
                                    return _buildListEnd(tontineProvider);
                                  }
                                  final row = rows[index];
                                  if (row is Deposit) {
                                    return DepositListItem(
                                      deposit: row,
                                      tontineProvider: tontineProvider,
                                      tontineId: currentTontine!.id,
                                    );
                                  }
                                  return _buildMonthHeader(row as String);
                                }, childCount: rows.length + 1),
                              ),
                      ),
                      const SliverPadding(padding: EdgeInsets.only(bottom: 80)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          floatingActionButton: canAddDeposit
              ? FloatingActionButton(
                  heroTag: 'cashflow_fab',
                  onPressed: () => _showAddDeposit(
                    context,
                    tontineProvider,
                    currentTontine!.id,
                  ),
                  child: const Icon(Icons.add),
                )
              : null,
          bottomNavigationBar: const MenuWidget(),
        );
      },
    );
  }

  Widget _buildLoader() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 24),
      child: Center(child: CircularProgressIndicator()),
    );
  }

  Widget _buildMonthHeader(String label) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
      child: Semantics(
        header: true,
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  /// Le bouton reste utile si la première page ne remplit pas l'écran, ou si
  /// le chargement de la suite a échoué.
  Widget _buildListEnd(TontineProvider provider) {
    if (provider.loadingMoreDeposits) return _buildLoader();
    final tontineId = _loadedTontineId;
    if (!provider.hasMoreDeposits || tontineId == null) {
      return const SizedBox.shrink();
    }
    return Center(
      child: TextButton.icon(
        onPressed: () => provider.loadMoreDeposits(tontineId),
        icon: const Icon(Icons.expand_more),
        label: const Text('Voir plus'),
      ),
    );
  }

  Widget _buildErrorState(TontineProvider provider) {
    return ModernCard(
      type: ModernCardType.warning,
      child: Column(
        children: [
          const Text(
            'Impossible de charger les versements. Vérifiez votre connexion.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () => _refresh(provider),
            icon: const Icon(Icons.refresh),
            label: const Text('Réessayer'),
          ),
        ],
      ),
    );
  }

  /// Les parts s'ouvrent à part : la liste des versements se charge au fil du
  /// défilement, une section placée après elle serait presque inaccessible.
  void _showContributions(BuildContext context, Currency currency) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.75,
        maxChildSize: 1,
        builder: (_, controller) => SingleChildScrollView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          child: MemberContributionsSection(currency: currency),
        ),
      ),
    );
  }

  Widget _buildBalanceCard(
    BuildContext context,
    Tontine? currentTontine, {
    required bool showContributions,
  }) {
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
                        currentTontine?.cashFlow.currency ?? Currency.EUR,
                      ),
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
          if (showContributions && currentTontine != null) ...[
            const Divider(height: 24),
            SizedBox(
              width: double.infinity,
              child: TextButton.icon(
                onPressed: () => _showContributions(
                  context,
                  currentTontine.cashFlow.currency,
                ),
                icon: const Icon(Icons.people_outline),
                label: const Text('Voir les parts par membre'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Recherche et type sur une seule ligne, pour laisser la place à la liste.
  Widget _buildFilters(TontineProvider tontineProvider) {
    InputDecoration decoration(String label, IconData? icon) => InputDecoration(
      labelText: label,
      prefixIcon: icon == null ? null : Icon(icon, size: 20),
      isDense: true,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 3,
          child: TextField(
            decoration: decoration('Nom', Icons.search),
            onChanged: _onSearchChanged,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 2,
          child: DropdownButtonFormField<DepositType>(
            initialValue: tontineProvider.depositsType,
            isExpanded: true,
            isDense: true,
            decoration: decoration('Type', null),
            items: [
              const DropdownMenuItem<DepositType>(
                value: null,
                child: Text('Tous', overflow: TextOverflow.ellipsis),
              ),
              ...DepositType.values.map(
                (type) => DropdownMenuItem(
                  value: type,
                  child: Text(
                    type.displayName,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
            onChanged: (value) {
              final tontineId = _loadedTontineId;
              if (tontineId == null) return;
              tontineProvider.setDepositsType(tontineId, value);
            },
          ),
        ),
      ],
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
          child: Icon(icon, color: AppColors.primary, size: iconSize),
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
    return ModernCard(
      type: ModernCardType.warning,
      icon: Icons.pending_actions,
      title: 'Versements en attente (${pendingDeposits.length})',
      child: Column(
        children: [
          ...pendingDeposits
              .take(_showAllPending ? pendingDeposits.length : 3)
              .map(
                (deposit) => _buildPendingDepositItem(
                  context,
                  deposit,
                  tontineProvider,
                  tontineId,
                ),
              ),
          if (pendingDeposits.length > 3)
            TextButton(
              onPressed: () =>
                  setState(() => _showAllPending = !_showAllPending),
              child: Text(
                _showAllPending
                    ? 'Réduire'
                    : 'Voir les ${pendingDeposits.length - 3} autres en attente',
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPendingDepositItem(
    BuildContext context,
    Deposit deposit,
    TontineProvider tontineProvider,
    int tontineId,
  ) {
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
                    deposit.amount,
                    deposit.currency,
                  ),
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
                onPressed: () =>
                    _validateDeposit(deposit.id, tontineProvider, tontineId),
                icon: Icon(
                  Icons.check_circle,
                  color: AppColors.success,
                  size: ResponsiveHelper.getAdaptiveIconSize(
                    context,
                    base: 24.0,
                  ),
                ),
                tooltip: 'Valider',
              ),
              IconButton(
                onPressed: () =>
                    _rejectDeposit(deposit.id, tontineProvider, tontineId),
                icon: Icon(
                  Icons.cancel,
                  color: AppColors.error,
                  size: ResponsiveHelper.getAdaptiveIconSize(
                    context,
                    base: 24.0,
                  ),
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
    int depositId,
    TontineProvider tontineProvider,
    int tontineId,
  ) async {
    try {
      await tontineProvider.validateDeposit(
        tontineId,
        depositId,
        StatusDeposit.VALIDATED,
      );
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
    int depositId,
    TontineProvider tontineProvider,
    int tontineId,
  ) async {
    try {
      await tontineProvider.validateDeposit(
        tontineId,
        depositId,
        StatusDeposit.REJECTED,
      );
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
    BuildContext context,
    TontineProvider tontineProvider,
    int tontineId,
  ) {
    if (tontineProvider.canAddDeposit()) {
      Navigator.of(context)
          .push(MaterialPageRoute(builder: (context) => const EditMouvement()))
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
          backgroundColor: AppColors.warning,
        ),
      );
    }
  }
}
