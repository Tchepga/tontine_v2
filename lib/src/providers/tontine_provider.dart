import '../localization/l10n.dart';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:logging/logging.dart';
import 'package:tontine_v2/src/screen/services/dto/event_dto.dart';
import '../services/local_notification_service.dart';
import 'models/deposit.dart';
import 'models/enum/status_deposit.dart';
import 'models/event.dart';
import 'models/sanction.dart';
import 'models/tontine.dart';
import 'models/member.dart';
import 'models/auction.dart';
import 'models/enum/role.dart';
import 'models/member_report.dart';
import 'models/pot_distribution.dart';
import 'models/savings_challenge.dart';
import 'models/member_contribution.dart';
import 'models/closure_summary.dart';
import 'models/enum/tontine_status.dart';
import '../screen/services/dto/deposit_dto.dart';
import '../screen/services/dto/member_dto.dart';
import '../screen/services/dto/rapport_dto.dart';
import '../screen/services/dto/sanction_dto.dart';
import '../screen/services/dto/tontine_dto.dart';
import '../screen/services/dto/auction_dto.dart';
import '../screen/services/dto/member_report_dto.dart';
import '../screen/services/dto/pot_distribution_dto.dart';
import '../screen/services/dto/savings_challenge_dto.dart';
import '../screen/services/dto/closure_dto.dart';
import '../screen/services/tontine_service.dart';
import '../screen/services/member_service.dart';
import '../screen/services/auction_service.dart';
import 'models/opening_history.dart';
import 'models/rapport_meeting.dart';
import 'package:get_storage/get_storage.dart';
import 'models/part.dart';
import '../utils/home_summary_utils.dart';
import '../utils/part_order_utils.dart';
import '../utils/role_permissions.dart';
import '../utils/tontine_title.dart';
import '../services/error_catchable.dart';
import '../services/sentry_context_service.dart';
import 'event_provider.dart';
import 'loan_provider.dart';
import 'notification_provider.dart';

class TontineProvider extends ChangeNotifier {
  static const KEY_SELECTED_TONTINE_ID = 'selectedTontineId';

  TontineProvider({TontineService? tontineService})
      : _tontineService = tontineService ?? TontineService();

  final TontineService _tontineService;
  final _memberService = MemberService();
  final _auctionService = AuctionService();
  final _logger = Logger('TontineProvider');
  final _storage = GetStorage();
  List<Tontine> _tontines = [];
  List<Deposit> _deposits = [];
  List<Deposit> _pendingDeposits = [];
  List<Deposit> _chartDeposits = [];
  int _depositsPage = 0;
  double? _fundTotal;
  bool _hasMoreDeposits = false;
  bool _loadingDeposits = false;
  bool _loadingMoreDeposits = false;
  int _totalDeposits = 0;
  String _depositsSearch = '';
  bool _depositsError = false;
  bool _moreDepositsError = false;
  List<Deposit>? _homeDeposits;
  bool _homeError = false;
  int? _homeTontineId;
  int _homeRequest = 0;
  bool _chartError = false;
  bool _contributionsLoaded = false;
  bool _contributionsError = false;
  int _depositsRequest = 0;
  static const _depositsPageSize = 100;
  List<Auction> _auctions = [];
  List<PotDistribution> _distributions = [];
  List<SavingsChallenge>? _savingsChallenges;
  MemberReports? _memberReports;
  List<MemberContribution> _contributions = [];
  Tontine? _currentTontine;
  bool _isLoading = false;
  final _notificationService = LocalNotificationService();
  final List<Part> _parts = [];

  List<Tontine> get tontines => _tontines;
  Tontine? get currentTontine => _currentTontine;
  List<Deposit> get deposits => _deposits;
  List<Deposit> get pendingDeposits => _pendingDeposits;
  List<Deposit> get chartDeposits => _chartDeposits;
  bool get hasMoreDeposits => _hasMoreDeposits;
  bool get loadingDeposits => _loadingDeposits;
  bool get loadingMoreDeposits => _loadingMoreDeposits;
  int get totalDeposits => _totalDeposits;
  bool get depositsError => _depositsError;
  bool get moreDepositsError => _moreDepositsError;

  /// Versements complets pour les calculs de l'accueil. `null` tant qu'ils ne
  /// sont pas chargés.
  /// Fonds validé, compris dans le solde. `null` s'il n'est pas connu.
  double? get fundTotal => _fundTotal;

  List<Deposit>? get homeDeposits =>
      _homeTontineId == currentTontine?.id ? _homeDeposits : null;
  bool get homeError => _homeError;
  bool get chartError => _chartError;
  bool get contributionsLoaded => _contributionsLoaded;
  bool get contributionsError => _contributionsError;
  List<Auction> get auctions => _auctions;
  List<PotDistribution> get distributions => _distributions;

  /// Du plus récent au plus ancien. `null` s'ils ne sont pas chargés.
  List<SavingsChallenge>? get savingsChallenges => _savingsChallenges;

  /// Signalements en cours. `null` hors du bureau ou avec une ancienne API.
  List<MemberReport>? get memberReports => _memberReports?.items;
  bool get memberReportsShared => _memberReports?.shared ?? false;
  List<MemberContribution> get contributions => _contributions;
  bool get isLoading => _isLoading;
  List<Part> get parts => _parts;

  bool get isCurrentTontineClosed =>
      _currentTontine?.status == TontineStatus.CLOSED;

  bool get canWriteToCurrentTontine => !isCurrentTontineClosed;

  bool hasDuplicateTitle(String title, {int? excludeTontineId}) {
    return hasDuplicateTontineTitle(
      _tontines,
      title,
      excludeTontineId: excludeTontineId,
    );
  }

  String suggestUniqueTitle(String desiredTitle) {
    return suggestUniqueTontineTitle(_tontines, desiredTitle);
  }

  Future<void> loadTontines() async {
    _isLoading = true;
    notifyListeners();

    try {
      if (_memberService.getStoredUsername() == null) {
        await _memberService.getProfile();
      }
      final tontines = await _tontineService.getTontines();
      _tontines = tontines;
      final selectedId = _storage.read(KEY_SELECTED_TONTINE_ID);
      final index = selectedId != null
          ? _tontines.indexWhere((t) => t.id == selectedId)
          : -1;
      if (index != -1) {
        _currentTontine = _tontines[index];
      } else {
        _currentTontine = null;
      }
    } catch (e) {
      _logger.severe('Error loading tontines: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Charge la première page. La dernière demande l'emporte : la réponse d'une
  /// demande plus ancienne est ignorée.
  /// [clearFilters] oublie la recherche faite auparavant.
  Future<void> loadDeposits(
    int tontineId, {
    bool reset = true,
    String? search,
    bool clearFilters = false,
  }) async {
    if (clearFilters) {
      _depositsSearch = '';
    }
    if (search != null) _depositsSearch = search;

    final request = ++_depositsRequest;
    _loadingDeposits = true;
    _loadingMoreDeposits = false;
    _depositsError = false;
    _moreDepositsError = false;
    notifyListeners();

    try {
      final result = await _fetchDeposits(tontineId, 1);
      if (request != _depositsRequest) return;
      _deposits = result.items;
      _applyDepositsPage(result);
    } catch (e) {
      if (request != _depositsRequest) return;
      _logger.severe('Error loading deposits: $e');
      _deposits = [];
      _totalDeposits = 0;
      _hasMoreDeposits = false;
      _depositsError = true;
    } finally {
      if (request == _depositsRequest) {
        _loadingDeposits = false;
        notifyListeners();
      }
    }
  }

  Future<void> loadMoreDeposits(int tontineId) async {
    if (_loadingMoreDeposits || _loadingDeposits || !_hasMoreDeposits) {
      return;
    }

    final request = _depositsRequest;
    _loadingMoreDeposits = true;
    _moreDepositsError = false;
    notifyListeners();

    try {
      final result = await _fetchDeposits(tontineId, _depositsPage + 1);
      if (request != _depositsRequest) return;
      if (result.total != _totalDeposits) {
        // Un ajout ou une suppression a décalé les pages : une ligne pourrait
        // manquer et fausser les totaux.
        return loadDeposits(tontineId);
      }
      final known = _deposits.map((d) => d.id).toSet();
      _deposits = [
        ..._deposits,
        ...result.items.where((d) => known.add(d.id)),
      ];
      _applyDepositsPage(result);
    } catch (e) {
      if (request != _depositsRequest) return;
      _moreDepositsError = true;
      _logger.severe('Error loading more deposits: $e');
    } finally {
      if (request == _depositsRequest) {
        _loadingMoreDeposits = false;
        notifyListeners();
      }
    }
  }

  Future<PaginatedDeposits> _fetchDeposits(int tontineId, int page) {
    return _tontineService.getDeposits(
      tontineId,
      page: page,
      limit: _depositsPageSize,
      search: _depositsSearch.isEmpty ? null : _depositsSearch,
    );
  }

  void _applyDepositsPage(PaginatedDeposits result) {
    _depositsPage = result.page;
    _hasMoreDeposits = result.hasMore;
    _totalDeposits = result.total;
    _fundTotal = result.fundTotal;
  }

  Future<void> loadPendingDeposits(int tontineId) async {
    try {
      final pending = <Deposit>[];
      var page = 1;
      var hasMore = true;
      while (hasMore && page <= 10) {
        final result = await _tontineService.getDeposits(
          tontineId,
          page: page,
          limit: 100,
          status: statusDepositToString(StatusDeposit.PENDING),
        );
        pending.addAll(result.items);
        hasMore = result.hasMore;
        page++;
      }
      _pendingDeposits = pending;
      notifyListeners();
    } catch (e) {
      _logger.severe('Error loading pending deposits: $e');
    }
  }

  /// Versements validés de l'année, pour le graphique des rapports.
  Future<void> loadDepositsForYear(int tontineId, int year) async {
    _chartError = false;
    try {
      final deposits =
          await loadDepositsSince(_tontineService, tontineId, DateTime(year));
      if (_currentTontine != null && _currentTontine!.id != tontineId) return;
      _chartDeposits = deposits
          .where((d) =>
              d.creationDate.year == year &&
              d.status == StatusDeposit.VALIDATED)
          .toList();
    } catch (e) {
      _logger.severe('Error loading deposits for year: $e');
      _chartError = true;
    }
    notifyListeners();
  }

  /// Versements nécessaires à l'accueil, complets ou en erreur.
  Future<void> loadHomeDeposits() async {
    final tontine = currentTontine;
    if (tontine == null) return;
    final request = ++_homeRequest;
    _homeError = false;
    notifyListeners();
    try {
      final deposits = await loadDepositsSince(_tontineService, tontine.id,
          homeHistoryStart(tontine, DateTime.now()));
      if (request != _homeRequest) return;
      _homeDeposits = deposits;
      _homeTontineId = tontine.id;
    } catch (e) {
      if (request != _homeRequest) return;
      _logger.severe('Error loading home deposits: $e');
      _homeDeposits = null;
      _homeError = true;
    }
    notifyListeners();
  }

  Future<List<Deposit>> getDepositsForSuggestions(int tontineId) async {
    if (_depositsSearch.isEmpty && _deposits.length >= 50) {
      return _deposits.take(50).toList();
    }
    final result = await _tontineService.getDeposits(tontineId, limit: 50);
    return result.items;
  }

  Future<void> _reloadDepositsAfterMutation(int tontineId) async {
    await Future.wait([
      loadDeposits(tontineId, reset: true),
      loadPendingDeposits(tontineId),
      loadHomeDeposits(),
      getCurrentTontine(),
    ]);
  }

  void _resetDepositsState() {
    _deposits = [];
    _pendingDeposits = [];
    _chartDeposits = [];
    _depositsPage = 0;
    _fundTotal = null;
    _hasMoreDeposits = false;
    _loadingDeposits = false;
    _loadingMoreDeposits = false;
    _totalDeposits = 0;
    _depositsSearch = '';
    _depositsError = false;
    _moreDepositsError = false;
    _homeDeposits = null;
    _homeError = false;
    _homeRequest++;
    _chartError = false;
    _contributionsLoaded = false;
    _contributionsError = false;
    _depositsRequest++;
  }

  Future<void> getCurrentTontine() async {
    final id = _currentTontine?.id;
    if (id == null) return;
    final fresh = await _tontineService.getTontine(id);
    // Garder la tontine affichée si la demande échoue ou arrive trop tard.
    if (fresh == null || _currentTontine?.id != id) return;
    _updateTontineInLists(fresh);
    notifyListeners();
  }

  void _resetRelatedProviders({
    EventProvider? eventProvider,
    LoanProvider? loanProvider,
    NotificationProvider? notificationProvider,
  }) {
    eventProvider?.clearCache();
    loanProvider?.clearCache();
    notificationProvider?.clearCache();
  }

  Future<void> setCurrentTontine(
    Tontine tontine, {
    bool refreshFromApi = false,
    EventProvider? eventProvider,
    LoanProvider? loanProvider,
    NotificationProvider? notificationProvider,
  }) async {
    try {
      if (_currentTontine?.id != tontine.id) {
        _distributions = [];
        _savingsChallenges = null;
        _memberReports = null;
        _resetRelatedProviders(
          eventProvider: eventProvider,
          loanProvider: loanProvider,
          notificationProvider: notificationProvider,
        );
      }

      var selected = tontine;
      if (refreshFromApi) {
        final fresh = await _tontineService.getTontine(tontine.id);
        if (fresh != null) {
          selected = fresh;
        }
      }

      final index = _tontines.indexWhere((t) => t.id == selected.id);
      if (index != -1) {
        _tontines[index] = selected;
        _currentTontine = selected;
      } else {
        _currentTontine = selected;
      }
      notifyListeners();

      _logger.info('Saving selected tontine : $selected');
      await _storage.write(KEY_SELECTED_TONTINE_ID, selected.id);
      SentryContextService.syncFromStorage();
    } catch (e) {
      _logger.severe('Error setting current tontine: $e');
      rethrow;
    }
  }

  /// Efface la tontine active (stockage + caches) pour afficher l’écran de choix d’une autre tontine.
  void clearCurrentTontineSelection({
    EventProvider? eventProvider,
    LoanProvider? loanProvider,
    NotificationProvider? notificationProvider,
  }) {
    _resetRelatedProviders(
      eventProvider: eventProvider,
      loanProvider: loanProvider,
      notificationProvider: notificationProvider,
    );
    _currentTontine = null;
    _storage.remove(KEY_SELECTED_TONTINE_ID);
    _resetDepositsState();
    _auctions = [];
    _distributions = [];
    _savingsChallenges = null;
    _memberReports = null;
    _contributions = [];
    _parts.clear();
    SentryContextService.syncFromStorage();
    notifyListeners();
  }

  Future<void> createTontine(CreateTontineDto tontine) async {
    if (hasDuplicateTitle(tontine.title)) {
      throw ErrorCatchable.TONTINE_TITLE_ALREADY_EXISTS;
    }
    try {
      final newTontine = await _tontineService.createTontine(tontine);
      _tontines.add(newTontine);
      notifyListeners();
    } catch (e) {
      _logger.severe('Error creating tontine: $e');
      rethrow;
    }
  }

  Future<AddedMember> addMemberToTontine(
      int tontineId, CreateMemberDto memberDto) async {
    try {
      final added =
          await _tontineService.addMemberToTontine(tontineId, memberDto);
      await loadTontines(); // Recharger les données depuis l'API
      notifyListeners();
      return added;
    } catch (e) {
      _logger.severe('Error adding member to tontine: $e');
      rethrow;
    }
  }

  Future<void> updateTontine(int tontineId, CreateTontineDto tontineDto) async {
    if (hasDuplicateTitle(tontineDto.title, excludeTontineId: tontineId)) {
      throw ErrorCatchable.TONTINE_TITLE_ALREADY_EXISTS;
    }
    try {
      final tontine =
          await _tontineService.updateTontine(tontineId, tontineDto);
      final index = _tontines.indexWhere((t) => t.id == tontineId);
      if (index != -1) {
        _tontines[index] = tontine;
        notifyListeners();
      }
    } catch (e) {
      _logger.severe('Error updating tontine: $e');
      rethrow;
    }
  }

  Future<void> saveOpeningHistory(
      int tontineId, OpeningHistory? history) async {
    await _tontineService.saveOpeningHistory(tontineId, history);
    await getCurrentTontine();
  }

  Future<void> updateTontineConfig(
      int tontineId, CreateConfigTontineDto configDto) async {
    try {
      await _tontineService.updateTontineConfig(tontineId, configDto);
    } catch (e) {
      _logger.severe('Error updating tontine config: $e');
      rethrow;
    }
  }

  Future<void> addEvent(int tontineId, CreateEventDto eventDto) async {
    try {
      await _tontineService.createEvent(tontineId, eventDto);
      final tontineIndex = _tontines.indexWhere((t) => t.id == tontineId);
      if (tontineIndex != -1) {
        // Mise à jour de la liste des événements de la tontine
        final updatedTontine = await _tontineService.getTontine(tontineId);
        if (updatedTontine != null) {
          _tontines[tontineIndex] = updatedTontine;
          if (_currentTontine?.id == tontineId) {
            _currentTontine = updatedTontine;
          }
          notifyListeners();
        }
      }
    } catch (e) {
      _logger.severe('Error creating event: $e');
      rethrow;
    }
  }

  Future<List<Event>> getEventsForTontine(int tontineId) async {
    try {
      return await _tontineService.getEvents(tontineId);
    } catch (e) {
      _logger.severe('Error getting events: $e');
      return [];
    }
  }

  Future<void> addRapport(
      int tontineId, CreateMeetingRapportDto rapportDto) async {
    try {
      await _tontineService.createRapport(tontineId, rapportDto);
      notifyListeners();

      await _notificationService.showNotification(
        title: l10n.reportCreated,
        body: l10n.aNewReportHasBeenCreated,
        payload: '/rapport',
      );
    } catch (e) {
      _logger.severe('Error creating rapport: $e');
      rethrow;
    }
  }

  Future<List<RapportMeeting>> getRapportsForTontine(int tontineId) async {
    try {
      final rapports = await _tontineService.getRapports(tontineId);
      if (rapports.isNotEmpty) {
        _logger.info('Rapports: ${rapports.first.attachmentFilename}');
      }
      if (_currentTontine != null) {
        _currentTontine!.rapports = rapports;
        notifyListeners();
      }
      return rapports;
    } catch (e) {
      _logger.severe('Error getting rapports: $e');
      return [];
    }
  }

  Future<void> updateRapport(int tontineId, int rapportId,
      CreateMeetingRapportDto rapportDto) async {
    try {
      await _tontineService.updateRapport(tontineId, rapportId, rapportDto);
      final tontineIndex = _tontines.indexWhere((t) => t.id == tontineId);
      if (tontineIndex != -1) {
        final updatedTontine = await _tontineService.getTontine(tontineId);
        if (updatedTontine != null) {
          _tontines[tontineIndex] = updatedTontine;
          if (_currentTontine?.id == tontineId) {
            _currentTontine = updatedTontine;
          }
          notifyListeners();
        }
        notifyListeners();
      }
    } catch (e) {
      _logger.severe('Error updating rapport: $e');
      rethrow;
    }
  }

  Future<void> addSanction(int tontineId, CreateSanctionDto sanctionDto) async {
    try {
      await _tontineService.createSanction(tontineId, sanctionDto);
      await _notificationService.showNotification(
        title: l10n.penaltyCreated,
        body: l10n.aNewPenaltyHasBeenCreated,
        payload: '/sanction',
      );
      final tontineIndex = _tontines.indexWhere((t) => t.id == tontineId);
      if (tontineIndex != -1) {
        final updatedTontine = await _tontineService.getTontine(tontineId);
        if (updatedTontine != null) {
          _tontines[tontineIndex] = updatedTontine;
          if (_currentTontine?.id == tontineId) {
            _currentTontine = updatedTontine;
          }
          notifyListeners();
        }
        notifyListeners();
      }
    } catch (e) {
      _logger.severe('Error creating sanction: $e');
      rethrow;
    }
  }

  Future<List<Sanction>> getSanctionsForTontine(int tontineId) async {
    try {
      final sanctions = await _tontineService.getSanctions(tontineId);
      if (_currentTontine != null) {
        _currentTontine!.sanctions.clear();
        _currentTontine!.sanctions.addAll(sanctions);
        notifyListeners();
      }
      return sanctions;
    } catch (e) {
      _logger.severe('Error getting sanctions: $e');
      return [];
    }
  }

  Future<void> updateSanction(
      int tontineId, int sanctionId, CreateSanctionDto sanctionDto) async {
    try {
      await _tontineService.updateSanction(tontineId, sanctionId, sanctionDto);
      final tontineIndex = _tontines.indexWhere((t) => t.id == tontineId);
      if (tontineIndex != -1) {
        final updatedTontine = await _tontineService.getTontine(tontineId);
        if (updatedTontine != null) {
          _tontines[tontineIndex] = updatedTontine;
          if (_currentTontine?.id == tontineId) {
            _currentTontine = updatedTontine;
          }
          notifyListeners();
        }
      }
    } catch (e) {
      _logger.severe('Error updating sanction: $e');
      rethrow;
    }
  }

  Future<void> createDeposit(int tontineId, CreateDepositDto depositDto) async {
    await _tontineService.createDeposit(tontineId, depositDto);
    await _reloadDepositsAfterMutation(tontineId);
  }

  Future<void> deleteDeposit(int tontineId, int depositId) async {
    await _tontineService.deleteDeposit(tontineId, depositId);
    await _reloadDepositsAfterMutation(tontineId);
  }

  Future<void> updateDeposit(
      int tontineId, int depositId, CreateDepositDto depositDto) async {
    await _tontineService.updateDeposit(tontineId, depositId, depositDto);
    await _reloadDepositsAfterMutation(tontineId);
  }

  Future<void> validateDeposit(
      int tontineId, int depositId, StatusDeposit status) async {
    try {
      await _tontineService.validateDeposit(tontineId, depositId, status);
      await _reloadDepositsAfterMutation(tontineId);
    } catch (e) {
      _logger.severe('Error validating deposit: $e');
      rethrow;
    }
  }

  Future<void> deleteRapport(int tontineId, int rapportId) async {
    try {
      await _tontineService.deleteRapport(tontineId, rapportId);
      await getRapportsForTontine(tontineId);
    } catch (e) {
      _logger.severe('Error deleting rapport: $e');
      rethrow;
    }
  }

  Future<File?> downloadRapportAttachment(int tontineId, int rapportId) async {
    try {
      return await _tontineService.downloadRapportAttachment(
          tontineId, rapportId);
    } catch (e) {
      _logger.severe('Error downloading attachment: $e');
      return null;
    }
  }

  Future<void> removeMemberFromTontine(int tontineId, int memberId,
      {MemberReportDto? report}) async {
    try {
      if (report == null) {
        await _tontineService.removeMemberFromTontine(tontineId, memberId);
      } else {
        await _tontineService.excludeMember(tontineId, memberId, report);
        await loadMemberReports();
      }
      await loadTontines();
    } catch (e) {
      _logger.severe('Error removing member from tontine: $e');
      rethrow;
    }
  }

  Future<void> addPart(PartOrderDto partDto) async {
    try {
      final tontineId = _currentTontine!.id;
      await _tontineService.addPart(tontineId, partDto);
      await loadTontines();
    } catch (e) {
      _logger.severe('Error adding part: $e');
      rethrow;
    }
  }

  bool canAddDeposit() {
    final config = _currentTontine?.config;
    return _currentTontine?.members.length == config?.countMaxMember &&
        config?.parts?.isNotEmpty == true;
  }

  bool isTontineFull() {
    final config = _currentTontine?.config;
    return _currentTontine != null &&
        _currentTontine!.members.length >= config!.countMaxMember;
  }

  /// Retourne l'ordre actuel et le suivant basé sur la période de boucle
  Map<String, PartOrder?> getCurrentAndNextPartOrders() {
    final parts = _currentTontine?.config.parts;
    if (parts == null || parts.isEmpty) {
      return {'current': null, 'next': null};
    }
    return resolveCurrentAndNextPartOrders(
      parts: parts,
      loopPeriod: _currentTontine!.config.loopPeriod,
    );
  }

  /// Met à jour les rôles d'un membre dans une tontine.
  Future<void> updateMemberRoles(
      int tontineId, int memberId, List<Role> roles) async {
    try {
      await _tontineService.updateMemberRolesForTontine(
          tontineId, memberId, roles);
      // Mise à jour locale immédiate (rôles = MemberRole par tontine).
      // loadTontines() peut encore renvoyer User.roles globaux si l'API
      // n'applique pas withTontineScopedRoles — on réapplique après.
      _applyMemberRolesLocally(tontineId, memberId, roles);
      notifyListeners();
      try {
        await loadTontines();
        _applyMemberRolesLocally(tontineId, memberId, roles);
        notifyListeners();
      } catch (e) {
        _logger.warning('Reload after role update failed: $e');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Met à jour les rôles d'un membre dans une tontine spécifique.
  Future<void> updateMemberRolesForTontine(
      int tontineId, int memberId, List<Role> roles) async {
    try {
      await _tontineService.updateMemberRolesForTontine(
          tontineId, memberId, roles);
      _applyMemberRolesLocally(tontineId, memberId, roles);
      notifyListeners();
    } catch (e) {
      _logger.severe('Error updating member roles for tontine: $e');
      rethrow;
    }
  }

  /// Applique les rôles sur le membre en mémoire (liste + tontine courante).
  void _applyMemberRolesLocally(
      int tontineId, int memberId, List<Role> roles) {
    final updatedRoles = List<Role>.from(roles);

    Member updateMember(Member member) {
      return member.copyWith(
        user: (member.user ?? User()).copyWith(roles: updatedRoles),
      );
    }

    void updateInList(List<Member> members) {
      final index = members.indexWhere((m) => m.id == memberId);
      if (index != -1) {
        members[index] = updateMember(members[index]);
      }
    }

    final tontineIndex = _tontines.indexWhere((t) => t.id == tontineId);
    if (tontineIndex != -1) {
      updateInList(_tontines[tontineIndex].members);
    }
    if (_currentTontine?.id == tontineId) {
      updateInList(_currentTontine!.members);
    }
  }

  /// Rôles du membre dans la tontine courante (pas les rôles globaux User).
  List<Role> rolesInCurrentTontine(int? memberId) {
    return rolesForMemberInTontine(_currentTontine, memberId);
  }

  bool hasRoleInCurrentTontine(int? memberId, Role role) {
    return rolesInCurrentTontine(memberId).contains(role);
  }

  /// [canRead] : l'utilisateur fait partie du bureau de la tontine active.
  Future<void> loadMemberReports({bool canRead = true}) async {
    final id = currentTontine?.id;
    final loaded = id == null || !canRead
        ? null
        : await _tontineService.getMemberReports(id);
    if (currentTontine?.id != id) return;
    _memberReports = loaded;
    notifyListeners();
  }

  Future<void> reportMember(int memberId, MemberReportDto dto) async {
    await _tontineService.reportMember(currentTontine!.id, memberId, dto);
    await loadMemberReports();
  }

  Future<MemberWarning> memberWarning(String username) =>
      _tontineService.getMemberWarning(currentTontine!.id, username);

  Future<List<MyReport>> myReports() => _tontineService.getMyReports();

  Future<void> contestReport(int reportId, String message) =>
      _tontineService.contestReport(reportId, message);

  Future<void> appealReport(int reportId, String message) =>
      _tontineService.appealReport(reportId, message);

  Future<void> maintainMemberReport(int reportId) async {
    await _tontineService.maintainMemberReport(currentTontine!.id, reportId);
    await loadMemberReports();
  }

  Future<void> withdrawMemberReport(int reportId) async {
    await _tontineService.withdrawMemberReport(currentTontine!.id, reportId);
    await loadMemberReports();
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Distribution du pot
  // ─────────────────────────────────────────────────────────────────────────────

  /// Remises du pot de la tontine active, si l'API les connaît.
  Future<void> loadDistributions() async {
    final tontine = currentTontine;
    if (tontine?.config.potDistributionEnabled == null) return;
    final loaded = await _tontineService.getDistributions(tontine!.id);
    if (currentTontine?.id != tontine.id) return;
    _distributions = loaded;
    notifyListeners();
  }

  /// La remise change le solde : la tontine est relue aussi.
  Future<void> _reloadAfterDistribution() =>
      Future.wait([loadDistributions(), getCurrentTontine()]);

  Future<void> confirmDistribution(int tontineId, int distributionId) async {
    await _tontineService.confirmDistribution(tontineId, distributionId);
    await loadDistributions();
  }

  Future<void> deleteDistribution(int tontineId, int distributionId) async {
    await _tontineService.deleteDistribution(tontineId, distributionId);
    await _reloadAfterDistribution();
  }

  Future<void> createDistribution(
      int tontineId, CreatePotDistributionDto dto) async {
    await _tontineService.createDistribution(tontineId, dto);
    await _reloadAfterDistribution();
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Défis d'épargne
  // ─────────────────────────────────────────────────────────────────────────────

  /// Ne demande rien si la tontine ne les a pas activés.
  Future<void> loadSavingsChallenges() async {
    final tontine = currentTontine;
    if (!(tontine?.config.savingsChallengeEnabled ?? false)) return;
    try {
      await _applySavings(
          tontine!.id, _tontineService.getSavingsChallenges(tontine.id));
    } catch (e) {
      _logger.severe('Error loading savings challenges: $e');
    }
  }

  Future<void> createSavingsChallenge(
          int tontineId, CreateSavingsChallengeDto dto) =>
      _applySavings(
          tontineId, _tontineService.createSavingsChallenge(tontineId, dto));

  Future<void> stopSavingsChallenge(int tontineId, int id) => _applySavings(
      tontineId, _tontineService.stopSavingsChallenge(tontineId, id));

  Future<void> joinSavingsChallenge(int tontineId, int id) => _applySavings(
      tontineId, _tontineService.joinSavingsChallenge(tontineId, id));

  Future<void> leaveSavingsChallenge(int tontineId, int id) => _applySavings(
      tontineId, _tontineService.leaveSavingsChallenge(tontineId, id));

  Future<void> setSavingsStep(int tontineId, int id, int step, bool done) =>
      _applySavings(tontineId,
          _tontineService.setSavingsStep(tontineId, id, step, done));

  /// La réponse est ignorée si une autre tontine a été choisie entre-temps.
  Future<void> _applySavings(
      int tontineId, Future<List<SavingsChallenge>> request) async {
    final challenges = await request;
    if (currentTontine?.id != tontineId) return;
    _savingsChallenges = challenges;
    notifyListeners();
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Cotisations par membre
  // ─────────────────────────────────────────────────────────────────────────────

  Future<void> loadContributions(int tontineId) async {
    try {
      _contributions =
          await _tontineService.getMembersContributions(tontineId);
      _contributionsLoaded = true;
      _contributionsError = false;
    } catch (e) {
      _logger.severe('Error loading contributions: $e');
      _contributionsError = true;
    }
    notifyListeners();
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Export CSV financier
  // ─────────────────────────────────────────────────────────────────────────────

  Future<File?> exportFinancialCsv(int tontineId) async {
    try {
      return await _tontineService.exportFinancialCsv(tontineId);
    } catch (e) {
      _logger.severe('Error exporting financial CSV: $e');
      return null;
    }
  }

  /// Désactive une tontine : elle disparaît de l'application, rien n'est effacé.
  Future<void> deactivateTontine(int tontineId) async {
    try {
      await _tontineService.deactivateTontine(tontineId);
      await loadTontines();
      // Si la tontine désactivée était la tontine courante, la désélectionner
      if (_currentTontine?.id == tontineId) {
        _currentTontine = null;
        _storage.remove(KEY_SELECTED_TONTINE_ID);
      }
      notifyListeners();
    } catch (e) {
      _logger.severe('Error deactivating tontine: $e');
      rethrow;
    }
  }

  /// Supprime une sanction
  Future<void> deleteSanction(int tontineId, int sanctionId) async {
    try {
      await _tontineService.deleteSanction(tontineId, sanctionId);
      await getSanctionsForTontine(tontineId);
      notifyListeners();
    } catch (e) {
      _logger.severe('Error deleting sanction: $e');
      rethrow;
    }
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Cycle de vie tontine (clôture / redémarrage)
  // ─────────────────────────────────────────────────────────────────────────────

  Future<Tontine> closeTontine(int tontineId) async {
    try {
      final closed = await _tontineService.closeTontine(tontineId);
      _updateTontineInLists(closed);
      notifyListeners();
      return closed;
    } catch (e) {
      _logger.severe('Error closing tontine: $e');
      rethrow;
    }
  }

  Future<ClosureSummary> getClosureSummary(int tontineId) async {
    try {
      return await _tontineService.getClosureSummary(tontineId);
    } catch (e) {
      _logger.severe('Error getting closure summary: $e');
      rethrow;
    }
  }

  Future<Tontine> restartTontine(
      int tontineId, RestartTontineDto dto) async {
    if (dto.name != null && hasDuplicateTitle(dto.name!)) {
      throw ErrorCatchable.TONTINE_TITLE_ALREADY_EXISTS;
    }
    try {
      final newTontine = await _tontineService.restartTontine(tontineId, dto);
      final existingIndex =
          _tontines.indexWhere((t) => t.id == newTontine.id);
      if (existingIndex != -1) {
        _tontines[existingIndex] = newTontine;
      } else {
        _tontines.add(newTontine);
      }
      notifyListeners();
      return newTontine;
    } catch (e) {
      _logger.severe('Error restarting tontine: $e');
      rethrow;
    }
  }

  void _updateTontineInLists(Tontine tontine) {
    final index = _tontines.indexWhere((t) => t.id == tontine.id);
    if (index != -1) {
      _tontines[index] = tontine;
    }
    if (_currentTontine?.id == tontine.id) {
      _currentTontine = tontine;
    }
  }

  // ========== MÉTHODES POUR LES ENCHÈRES ==========

  Future<void> loadAuctions(int tontineId) async {
    try {
      final auctions = await _auctionService.getAuctions(tontineId);
      _auctions = auctions;
      notifyListeners();
    } catch (e) {
      _logger.severe('Error loading auctions: $e');
      rethrow;
    }
  }

  Future<void> loadActiveAuctions(int tontineId) async {
    try {
      final auctions = await _auctionService.getActiveAuctions(tontineId);
      _auctions = auctions;
      notifyListeners();
    } catch (e) {
      _logger.severe('Error loading active auctions: $e');
      rethrow;
    }
  }

  Future<Auction?> createAuction(CreateAuctionDto auctionDto) async {
    try {
      final auction = await _auctionService.createAuction(auctionDto);
      if (auction != null) {
        await loadAuctions(auctionDto.tontineId);
      }
      return auction;
    } catch (e) {
      _logger.severe('Error creating auction: $e');
      rethrow;
    }
  }

  Future<Auction?> updateAuction(
      int auctionId, UpdateAuctionDto auctionDto) async {
    try {
      final auction =
          await _auctionService.updateAuction(auctionId, auctionDto);
      if (auction != null && _currentTontine != null) {
        await loadAuctions(_currentTontine!.id);
      }
      return auction;
    } catch (e) {
      _logger.severe('Error updating auction: $e');
      rethrow;
    }
  }

  Future<bool> deleteAuction(int auctionId) async {
    try {
      final success = await _auctionService.deleteAuction(auctionId);
      if (success && _currentTontine != null) {
        await loadAuctions(_currentTontine!.id);
      }
      return success;
    } catch (e) {
      _logger.severe('Error deleting auction: $e');
      rethrow;
    }
  }

  Future<bool> placeBid(CreateAuctionBidDto bidDto) async {
    try {
      final success = await _auctionService.placeBid(bidDto);
      if (success && _currentTontine != null) {
        await loadAuctions(_currentTontine!.id);
      }
      return success;
    } catch (e) {
      _logger.severe('Error placing bid: $e');
      rethrow;
    }
  }

  Future<Auction?> completeAuction(int auctionId) async {
    try {
      final auction = await _auctionService.completeAuction(auctionId);
      if (auction != null && _currentTontine != null) {
        await loadAuctions(_currentTontine!.id);
      }
      return auction;
    } catch (e) {
      _logger.severe('Error completing auction: $e');
      rethrow;
    }
  }

  Future<Auction?> cancelAuction(int auctionId) async {
    try {
      final auction = await _auctionService.cancelAuction(auctionId);
      if (auction != null && _currentTontine != null) {
        await loadAuctions(_currentTontine!.id);
      }
      return auction;
    } catch (e) {
      _logger.severe('Error cancelling auction: $e');
      rethrow;
    }
  }

  // Méthodes utilitaires pour les enchères
  List<Auction> get activeAuctions =>
      _auctions.where((a) => a.isActive).toList();
  List<Auction> get completedAuctions =>
      _auctions.where((a) => a.isCompleted).toList();
  List<Auction> get cancelledAuctions =>
      _auctions.where((a) => a.isCancelled).toList();
}
