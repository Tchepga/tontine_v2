import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../localization/l10n.dart';
import '../../providers/auth_provider.dart';
import '../../providers/models/deposit.dart';
import '../../providers/models/enum/currency.dart';
import '../../providers/tontine_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/currency_utils.dart';
import '../../utils/deposit_grouping.dart';
import '../../utils/deposit_kind.dart';
import '../../utils/fund_rule.dart';
import '../../utils/role_permissions.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_header.dart';
import '../../widgets/menu_widget.dart';
import '../../widgets/tontine_closed_banner.dart';
import 'open_deposit_form.dart';
import 'widgets/deposit_list_item.dart';
import 'widgets/member_contributions_section.dart';
import 'widgets/opening_history.dart';
import 'widgets/pending_deposits_sheet.dart';
import 'widgets/pot_handover.dart';

class CashflowView extends StatefulWidget {
  const CashflowView({super.key});
  static const routeName = '/cashflow';

  @override
  State<CashflowView> createState() => _CashflowViewState();
}

class _CashflowViewState extends State<CashflowView> {
  /// L'API ne filtre pas par motif : le tri se fait ici, en chargeant la suite
  /// jusqu'à remplir l'écran.
  static const _minFilteredRows = 15;

  final ScrollController _scrollController = ScrollController();
  final TextEditingController _search = TextEditingController();
  Timer? _searchDebounce;
  int? _tontineId;
  DepositKind? _kind;
  bool _showShares = false;
  bool _searching = false;

  TontineProvider get _provider => context.read<TontineProvider>();

  bool get _canViewShares => canManageTreasury(_provider
      .rolesInCurrentTontine(context.read<AuthProvider>().currentUser?.id));

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    Future.microtask(() {
      if (!mounted) return;
      _tontineId = _provider.currentTontine?.id;
      _load(clearFilters: true);
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _scrollController.dispose();
    _search.dispose();
    super.dispose();
  }

  Future<void> _load({bool clearFilters = false}) async {
    final id = _tontineId;
    if (id == null) return;
    await Future.wait([
      _provider.loadDeposits(id, clearFilters: clearFilters),
      _provider.loadPendingDeposits(id),
      _provider.loadDistributions(),
      // L'API refuse les parts aux simples membres.
      if (_canViewShares) _provider.loadContributions(id),
    ]);
  }

  Future<void> _refresh() =>
      Future.wait([_provider.getCurrentTontine(), _load()]);

  void _onScroll() {
    final id = _tontineId;
    if (id == null || _showShares) return;
    if (_scrollController.position.extentAfter < 200) {
      _provider.loadMoreDeposits(id);
    }
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      final id = _tontineId;
      if (id != null && mounted) _provider.loadDeposits(id, search: value);
    });
  }

  void _toggleSearch() {
    setState(() => _searching = !_searching);
    if (!_searching && _search.text.isNotEmpty) {
      _search.clear();
      _onSearchChanged('');
    }
  }

  Future<void> _addDeposit() async {
    await openDepositForm(context);
    final id = _tontineId;
    if (mounted && id != null && _canViewShares) {
      await _provider.loadContributions(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TontineProvider>();
    final memberId = context.watch<AuthProvider>().currentUser?.id;
    final tontine = provider.currentTontine;
    final canManage =
        canManageTreasury(provider.rolesInCurrentTontine(memberId));
    final canWrite = provider.canWriteToCurrentTontine;
    final showShares = _showShares && canManage;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppHeader(title: l10n.treasury),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: CustomScrollView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: HeaderBalance(
                amount: CurrencyUtils.formatAmountForCard(
                  tontine?.cashFlow.amount ?? 0,
                  tontine?.cashFlow.currency ?? Currency.EUR,
                ),
                note: (provider.fundTotal ?? 0) > 0
                    ? l10n.includingFund(CurrencyUtils.formatAmountForCard(
                        provider.fundTotal!,
                        tontine?.cashFlow.currency ?? Currency.EUR))
                    : null,
                trailing: canWrite && tontine != null ? _addButton() : null,
              ),
            ),
            if (provider.isCurrentTontineClosed)
              const SliverToBoxAdapter(child: TontineClosedBanner()),
            SliverToBoxAdapter(
              child: _content([
                if (canManage) _buildTabs(showShares),
                if (showShares)
                  MemberContributionsSection(
                    currency: tontine?.cashFlow.currency ?? Currency.EUR,
                    onRetry: _load,
                  )
                else ...[
                  if (canManage &&
                      canWrite &&
                      tontine != null &&
                      provider.pendingDeposits.isNotEmpty)
                    _buildPending(provider.pendingDeposits, tontine.id),
                  if (tontine != null && provider.distributions.isNotEmpty)
                    PotHandoverList(
                      distributions: provider.distributions,
                      tontineId: tontine.id,
                      canCancel: canManage && canWrite,
                    ),
                  if (tontine?.openingHistory != null)
                    OpeningHistoryCard(tontine: tontine!),
                  _buildFilters(),
                ],
              ]),
            ),
            if (!showShares && tontine != null)
              ..._buildDeposits(provider, tontine.id),
            const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
          ],
        ),
      ),
      bottomNavigationBar: const MenuWidget(),
    );
  }

  Widget _content(List<Widget> children) => ContentWidth(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 14,
            children: children,
          ),
        ),
      );

  Widget _addButton() => FilledButton.icon(
        onPressed: _addDeposit,
        style: FilledButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: AppColors.primary,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.fromLTRB(12, 0, 16, 0),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        icon: const Icon(Icons.add, size: 22),
        label: Text(l10n.addPayment),
      );

  Widget _buildTabs(bool showShares) {
    Widget tab(String label, bool shares) {
      final selected = shares == showShares;
      return Expanded(
        child: Semantics(
          selected: selected,
          button: true,
          child: Material(
            color: selected ? AppColors.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => setState(() => _showShares = shares),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFE6EAF0),
        borderRadius: BorderRadius.circular(14),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 4,
          children: [
            tab(l10n.transactions, false),
            tab(l10n.sharesByMember, true),
          ],
        ),
      ),
    );
  }

  Widget _buildPending(List<Deposit> pending, int tontineId) {
    final first = pending.first;
    final author = first.author;
    final amount =
        CurrencyUtils.formatAmountForCard(first.amount, first.currency);
    // En grand texte, le bouton passe sous le texte.
    final large = MediaQuery.textScalerOf(context).scale(16) > 20;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.warningSoft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Flex(
        direction: large ? Axis.vertical : Axis.horizontal,
        crossAxisAlignment:
            large ? CrossAxisAlignment.stretch : CrossAxisAlignment.center,
        children: [
          Flexible(
            flex: large ? 0 : 1,
            fit: large ? FlexFit.loose : FlexFit.tight,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  l10n.paymentsToApprove(pending.length),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.warning,
                  ),
                ),
                if (pending.length == 1)
                  Text(
                    author == null ? amount : '${memberName(author)}, $amount',
                    style: const TextStyle(fontSize: 15),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12, height: 12),
          FilledButton(
            onPressed: () => showPendingDeposits(context, tontineId),
            style: FilledButton.styleFrom(
              minimumSize: const Size(48, 48),
              padding: const EdgeInsets.symmetric(horizontal: 16),
            ),
            child: Text(l10n.review),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    final filters = <(DepositKind?, String)>[
      (null, l10n.all),
      (DepositKind.contribution, l10n.paymentsPlural),
      (DepositKind.penalty, l10n.penalties),
      (DepositKind.fund, l10n.fund),
      (DepositKind.repayment, l10n.repaymentsPlural),
      (DepositKind.other, l10n.othersPlural),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  spacing: 8,
                  children: [
                    for (final (kind, label) in filters) _chip(kind, label),
                  ],
                ),
              ),
            ),
            IconButton(
              tooltip: l10n.search,
              onPressed: _toggleSearch,
              icon: Icon(_searching ? Icons.close : Icons.search),
            ),
          ],
        ),
        if (_searching) ...[
          const SizedBox(height: 8),
          TextField(
            controller: _search,
            autofocus: true,
            decoration: InputDecoration(
              labelText: l10n.searchByName,
              prefixIcon: const Icon(Icons.search),
            ),
            onChanged: _onSearchChanged,
          ),
        ],
      ],
    );
  }

  Widget _chip(DepositKind? kind, String label) {
    final selected = _kind == kind;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => setState(() => _kind = kind),
      labelStyle: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        color: selected ? Colors.white : AppColors.textPrimary,
      ),
      color: WidgetStatePropertyAll(
          selected ? AppColors.textPrimary : AppColors.surface),
      side: BorderSide(
          color: selected ? AppColors.textPrimary : const Color(0xFFC3CBD6)),
      shape: const StadiumBorder(),
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 10),
    );
  }

  List<Widget> _buildDeposits(TontineProvider provider, int tontineId) {
    final loaded = provider.deposits;
    final kind = _kind;
    final months = groupByMonth(
      loaded,
      complete: !provider.hasMoreDeposits,
      keep: switch (kind) {
        null => null,
        // Anciens versements « Fond » et parts retenues sur les cotisations.
        DepositKind.fund => (d) => fundPartOf(d) > 0,
        _ => (d) => depositKindOf(d) == kind,
      },
      amountOf: kind == DepositKind.fund ? fundPartOf : null,
    );
    final shown = months.fold(0, (sum, m) => sum + m.deposits.length);

    final loading = provider.loadingDeposits || provider.loadingMoreDeposits;
    if (kind != null &&
        shown < _minFilteredRows &&
        provider.hasMoreDeposits &&
        !loading &&
        !provider.moreDepositsError) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) provider.loadMoreDeposits(tontineId);
      });
    }

    final Widget end;
    if (provider.depositsError) {
      end = RetryCard(
        message: l10n.unableToLoadThePaymentsCheckYour,
        onRetry: _refresh,
      );
    } else if (provider.loadingMoreDeposits ||
        (provider.loadingDeposits && loaded.isEmpty)) {
      end = const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    } else if (provider.hasMoreDeposits) {
      // Utile si la page ne remplit pas l'écran ou si la suite a échoué.
      end = Center(
        child: TextButton.icon(
          onPressed: () => provider.loadMoreDeposits(tontineId),
          icon: const Icon(Icons.expand_more),
          label: Text(l10n.seeMore),
        ),
      );
    } else if (months.isEmpty) {
      end = Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Text(
          l10n.noTransactionFound,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16, color: AppColors.textSecondary),
        ),
      );
    } else {
      end = const SizedBox.shrink();
    }

    return [
      SliverList.builder(
        itemCount: months.length,
        itemBuilder: (_, i) =>
            _content([_buildMonth(months[i], provider, tontineId)]),
      ),
      SliverToBoxAdapter(child: _content([end])),
    ];
  }

  Widget _buildMonth(
      DepositMonth month, TontineProvider provider, int tontineId) {
    final total = month.total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 12,
            children: [
              Semantics(
                header: true,
                child: Text(
                  monthLabel(month.month),
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
              if (total != null && total != 0)
                Text(
                  '${total > 0 ? '+' : ''}${CurrencyUtils.formatAmountForCard(total, month.deposits.first.currency)}',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.success,
                  ),
                ),
            ],
          ),
        ),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              for (final (i, deposit) in month.deposits.indexed) ...[
                if (i > 0) const Divider(height: 1, color: AppColors.border),
                DepositListItem(
                  deposit: deposit,
                  tontineProvider: provider,
                  tontineId: tontineId,
                  fundOnly: _kind == DepositKind.fund,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
