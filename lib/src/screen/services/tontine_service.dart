import '../../localization/l10n.dart';
import 'dart:convert';
import '../../services/token_storage.dart';
import 'dart:io';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'member_service.dart';
import '../../providers/models/deposit.dart';
import '../../providers/models/enum/deposit_type.dart';
import '../../providers/models/enum/status_deposit.dart';
import '../../providers/models/tontine.dart';
import '../../providers/models/event.dart';
import '../../providers/models/sanction.dart';
import '../../providers/models/opening_history.dart';
import '../../providers/models/rapport_meeting.dart';
import '../../providers/models/enum/role.dart';
import '../../providers/models/pot_distribution.dart';
import '../../providers/models/member_contribution.dart';
import '../../services/error_catchable.dart';
import 'dto/member_dto.dart';
import 'middleware/interceptor_http.dart';
import 'dto/tontine_dto.dart';
import 'dto/deposit_dto.dart';
import 'dto/rapport_dto.dart';
import 'dto/sanction_dto.dart';
import 'dto/member_report_dto.dart';
import '../../providers/models/member_report.dart';
import 'dto/pot_distribution_dto.dart';
import 'dto/savings_challenge_dto.dart';
import '../../providers/models/savings_challenge.dart';
import 'package:logging/logging.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'dto/event_dto.dart';
import 'dto/closure_dto.dart';
import 'package:path_provider/path_provider.dart';
import '../../services/websocket_service.dart';
import '../../providers/models/closure_summary.dart';

/// [shared] : le motif avertit aussi les autres tontines.
typedef MemberReports = ({bool shared, List<MemberReport> items});

class PaginatedDeposits {
  final List<Deposit> items;
  final int total;
  final int page;
  final int limit;
  final bool hasMore;

  /// Fonds validé de toute la tontine. `null` avec une ancienne API.
  final double? fundTotal;

  const PaginatedDeposits({
    required this.items,
    required this.total,
    required this.page,
    required this.limit,
    required this.hasMore,
    this.fundTotal,
  });

  factory PaginatedDeposits.fromResponse(dynamic decoded) {
    if (decoded is List) {
      final items = decoded
          .map((json) => Deposit.fromJson(json as Map<String, dynamic>))
          .toList();
      return PaginatedDeposits(
        items: items,
        total: items.length,
        page: 1,
        limit: items.length,
        hasMore: false,
      );
    }
    if (decoded is Map<String, dynamic>) {
      final rawItems = decoded['items'];
      final items = rawItems is List
          ? rawItems
              .map((json) => Deposit.fromJson(json as Map<String, dynamic>))
              .toList()
          : <Deposit>[];
      return PaginatedDeposits(
        items: items,
        total: (decoded['total'] as num?)?.toInt() ?? items.length,
        page: (decoded['page'] as num?)?.toInt() ?? 1,
        limit: (decoded['limit'] as num?)?.toInt() ?? items.length,
        hasMore: decoded['hasMore'] as bool? ?? false,
        fundTotal: (decoded['fundTotal'] as num?)?.toDouble(),
      );
    }
    throw FormatException(
      'Réponse deposits inattendue: ${decoded.runtimeType}',
    );
  }
}

typedef AddedMember = ({String username, bool rolesSaved});

class TontineService {
  static final _logger = Logger('TontineService');
  final client = ApiClient.client;
  final storage = GetStorage();
  final String urlApi = '${dotenv.env['API_URL']}/api';
  final MemberService memberService = MemberService();

  // Tontine CRUD
  Future<List<Tontine>> getTontines() async {
    try {
      final username = memberService.getStoredUsername();
      if (username == null || username.isEmpty) {
        _logger.warning(
          'getTontines: username introuvable (userInfo / user_profile). '
          'Appelez getProfile() après la connexion.',
        );
        return [];
      }

      final token = TokenStorage.instance.token;
      final uri = Uri.parse('$urlApi/tontine/member/$username');
      final response = await client.get(
        uri,
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode != 200) {
        _logger.warning(
          'getTontines: HTTP ${response.statusCode} pour $uri — '
          'body: ${_truncate(response.body)}',
        );
        return [];
      }

      final items = _decodeTontineListPayload(response.body);
      final tontines = <Tontine>[];
      for (var i = 0; i < items.length; i++) {
        try {
          tontines.add(
            Tontine.fromJson(Map<String, dynamic>.from(items[i] as Map)),
          );
        } catch (e, st) {
          _logger.warning(
            'getTontines: échec parsing tontine index $i: $e\n$st',
          );
        }
      }
      if (items.isNotEmpty && tontines.isEmpty) {
        _logger.warning(
          'getTontines: ${items.length} élément(s) API mais 0 tontine parsée — '
          'vérifiez le format JSON (config, cashFlow, members).',
        );
      }
      return tontines;
    } catch (e, st) {
      _logger.severe('Error getting tontines: $e\n$st');
      return [];
    }
  }

  List<dynamic> _decodeTontineListPayload(String body) {
    final decoded = jsonDecode(body);
    if (decoded is List) return decoded;
    if (decoded is Map<String, dynamic>) {
      for (final key in ['data', 'content', 'tontines', 'items', 'results']) {
        final value = decoded[key];
        if (value is List) return value;
      }
    }
    throw FormatException(
      'Réponse tontines inattendue: ${decoded.runtimeType}',
    );
  }

  String _truncate(String text, [int max = 200]) {
    if (text.length <= max) return text;
    return '${text.substring(0, max)}…';
  }

  Future<Tontine?> getTontine(int id) async {
    try {
      final response = await client.get(Uri.parse('$urlApi/tontine/$id'));
      if (response.statusCode == 200) {
        return Tontine.fromJson(jsonDecode(response.body));
      }
      return null;
    } catch (e) {
      _logger.severe('Error getting tontine: $e');
      return null;
    }
  }

  Future<Tontine> createTontine(CreateTontineDto tontineDto) async {
    final token = TokenStorage.instance.token;
    final response = await client.post(
      Uri.parse('$urlApi/tontine'),
      body: jsonEncode(tontineDto.toJson()),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );
    if (response.statusCode == 201) {
      return Tontine.fromJson(jsonDecode(response.body));
    }
    if (response.statusCode == 409) {
      throw ErrorCatchable.TONTINE_TITLE_ALREADY_EXISTS;
    }
    _logger.severe('Failed to create tontine: ${response.body}');
    throw Exception(_extractApiErrorMessage(
      response.body,
      fallback: l10n.unableToCreateTheTontine,
    ));
  }

  /// Ajoute un membre et renvoie le nom d'utilisateur attribué par l'API.
  Future<AddedMember> addMemberToTontine(
      int tontineId, CreateMemberDto memberDto) async {
    final headers = {
      'Authorization': 'Bearer ${TokenStorage.instance.token}',
      'Content-Type': 'application/json',
      'tontine-id': tontineId.toString(),
    };

    var memberId = memberDto.existingMemberId;
    var username = memberDto.username ?? '';
    if (memberId == null) {
      final response = await client.post(
        Uri.parse('$urlApi/member'),
        headers: headers,
        body: jsonEncode(memberDto.toJson()),
      );
      if (response.statusCode == 409) {
        throw ErrorCatchable.USER_ALREADY_EXISTS;
      }
      if (response.statusCode != 201) {
        _logger.severe('Failed to create member: ${response.body}');
        throw Exception(_extractApiErrorMessage(
          response.body,
          fallback: l10n.unableToAddTheMember,
        ));
      }
      final memberData = jsonDecode(response.body);
      memberId = memberData['id'] as int;
      username = memberData['username']?.toString() ?? username;
    }

    final attachResponse = await client.patch(
      Uri.parse('$urlApi/tontine/$tontineId/member'),
      headers: headers,
      body: jsonEncode({'memberId': memberId}),
    );
    if (attachResponse.statusCode != 200) {
      throw Exception(_extractApiErrorMessage(
        attachResponse.body,
        fallback: l10n.unableToAddTheMember,
      ));
    }

    // L'API attribue le rôle « Membre » : enregistrer les rôles choisis.
    var rolesSaved = true;
    final roles = memberDto.roles ?? const [Role.TONTINARD];
    if (roles.any((role) => role != Role.TONTINARD)) {
      try {
        await updateMemberRolesForTontine(tontineId, memberId, roles);
      } catch (e) {
        _logger.warning('Member added but roles not saved: $e');
        rolesSaved = false;
      }
    }

    // Émettre un événement WebSocket pour notifier les autres utilisateurs
    try {
      final wsService = WebSocketService();
      if (wsService.isConnected) {
        final tontine = await getTontine(tontineId);
        wsService.emit('member.added', {
          'memberId': memberId,
          'memberName': username,
          'tontineId': tontineId,
          'tontineName': tontine?.title,
        });
      }
    } catch (e) {
      _logger.warning('Error emitting WebSocket event: $e');
    }

    return (username: username, rolesSaved: rolesSaved);
  }

  Future<Tontine> updateTontine(int id, CreateTontineDto tontineDto) async {
    final response = await client.patch(
      Uri.parse('$urlApi/tontine/$id'),
      body: jsonEncode(tontineDto.toJson()),
    );
    if (response.statusCode == 200) {
      return Tontine.fromJson(jsonDecode(response.body));
    }
    if (response.statusCode == 409) {
      throw ErrorCatchable.TONTINE_TITLE_ALREADY_EXISTS;
    }
    throw Exception(_extractApiErrorMessage(
      response.body,
      fallback: l10n.unableToUpdateTheTontine,
    ));
  }

  /// `null` efface l'historique.
  Future<void> saveOpeningHistory(int id, OpeningHistory? history) async {
    final response = await client.patch(
      Uri.parse('$urlApi/tontine/$id'),
      body: jsonEncode({'openingHistory': history?.toJson()}),
    );
    if (response.statusCode != 200) {
      throw Exception(_extractApiErrorMessage(
        response.body,
        fallback: l10n.unableToUpdateTheTontine,
      ));
    }
  }

  // Rapports
  Future<RapportMeeting?> createRapport(
      int tontineId, CreateMeetingRapportDto rapportDto) async {
    try {
      final token = TokenStorage.instance.token;
      final uri = Uri.parse('$urlApi/tontine/$tontineId/rapport');
      dynamic body = jsonEncode(rapportDto.toJson());

      if (rapportDto.attachment != null) {
        final encodedFile = base64Encode(rapportDto.attachment!);
        body = jsonEncode({
          'title': rapportDto.title,
          'content': rapportDto.content,
          'attachment': encodedFile,
          'attachmentFilename': rapportDto.attachmentFilename,
        });
      }

      final response = await client.post(uri,
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
          body: body);

      if (response.statusCode == 201) {
        final rapport = RapportMeeting.fromJson(jsonDecode(response.body));

        // Émettre un événement WebSocket pour notifier les autres utilisateurs
        try {
          final wsService = WebSocketService();
          if (wsService.isConnected) {
            wsService.emit('rapport.created', {
              'rapportId': rapport.id,
              'title': rapport.title,
              'tontineId': tontineId,
            });
          }
        } catch (e) {
          _logger.warning('Error emitting WebSocket event: $e');
        }

        return rapport;
      } else {
        _logger.severe('Error creating rapport: ${response.body}');
        return null;
      }
    } catch (e) {
      _logger.severe('Error creating rapport: $e');
      return null;
    }
  }

  Future<List<RapportMeeting>> getRapports(int tontineId) async {
    final token = TokenStorage.instance.token;
    final response = await client
        .get(Uri.parse('$urlApi/tontine/$tontineId/rapport'), headers: {
      'Authorization': 'Bearer $token',
    });
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => RapportMeeting.fromJson(json)).toList();
    }
    return [];
  }

  Future<void> updateRapport(int tontineId, int rapportId,
      CreateMeetingRapportDto rapportDto) async {
    final response = await client.patch(
      Uri.parse('$urlApi/tontine/$tontineId/rapport/$rapportId'),
      body: jsonEncode(rapportDto.toJson()),
    );
    if (response.statusCode != 200) {
      throw Exception(l10n.somethingWentWrongPleaseTryAgain);
    }
  }

  // Sanctions
  Future<Sanction> createSanction(
      int tontineId, CreateSanctionDto sanctionDto) async {
    final response = await client.post(
      Uri.parse(
        '$urlApi/tontine/$tontineId/sanction',
      ),
      body: jsonEncode(sanctionDto.toJson()),
    );
    if (response.statusCode == 201) {
      final sanction = Sanction.fromJson(jsonDecode(response.body));

      // Émettre un événement WebSocket pour notifier les autres utilisateurs
      try {
        final wsService = WebSocketService();
        if (wsService.isConnected) {
          wsService.emit('sanction.created', {
            'sanctionId': sanction.id,
            'memberName': sanction.gulty.user?.username ?? 'Un membre',
            'reason': sanction.description,
            'tontineId': tontineId,
          });
        }
      } catch (e) {
        _logger.warning('Error emitting WebSocket event: $e');
      }

      return sanction;
    }
    throw Exception(l10n.somethingWentWrongPleaseTryAgain);
  }

  Future<List<Sanction>> getSanctions(int tontineId) async {
    final response =
        await client.get(Uri.parse('$urlApi/tontine/$tontineId/sanction'));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Sanction.fromJson(json)).toList();
    }
    return [];
  }

  Future<void> updateSanction(
      int tontineId, int sanctionId, CreateSanctionDto sanctionDto) async {
    final response = await client.patch(
      Uri.parse('$urlApi/tontine/$tontineId/sanction/$sanctionId'),
      body: jsonEncode(sanctionDto.toJson()),
    );
    if (response.statusCode != 200) {
      throw Exception(l10n.somethingWentWrongPleaseTryAgain);
    }
  }

  Future<void> deleteSanction(int tontineId, int sanctionId) async {
    final token = TokenStorage.instance.token;
    final response = await client.delete(
      Uri.parse('$urlApi/tontine/$tontineId/sanction/$sanctionId'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 403) {
      throw Exception(
          l10n.onlyCommitteeMembersCanDeleteAPenalty);
    }
    if (response.statusCode != 200) {
      throw Exception(
          l10n.somethingWentWrongPleaseTryAgain);
    }
  }

  String formatDate(DateTime date) {
    return formatDate(date);
  }

  // Events
  Future<Event> createEvent(int tontineId, CreateEventDto eventDto) async {
    final response = await client.post(
      Uri.parse('$urlApi/tontine/$tontineId/event'),
      body: jsonEncode(eventDto.toJson()),
    );
    if (response.statusCode == 201) {
      final event = Event.fromJson(jsonDecode(response.body));

      // Émettre un événement WebSocket pour notifier les autres utilisateurs
      try {
        final wsService = WebSocketService();
        if (wsService.isConnected) {
          wsService.emit('event.created', {
            'eventId': event.id,
            'title': event.title,
            'tontineId': tontineId,
            'tontineName': (await getTontine(tontineId))?.title,
          });
        }
      } catch (e) {
        _logger.warning('Error emitting WebSocket event: $e');
      }

      return event;
    }
    throw Exception(l10n.somethingWentWrongPleaseTryAgain);
  }

  Future<List<Event>> getEvents(int tontineId) async {
    final response =
        await client.get(Uri.parse('$urlApi/tontine/$tontineId/event'));
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Event.fromJson(json)).toList();
    }
    return [];
  }

  Future<PaginatedDeposits> getDeposits(
    int tontineId, {
    int page = 1,
    int limit = 20,
    String? status,
    String? search,
    DepositType? type,
  }) async {
    final token = TokenStorage.instance.token;
    final queryParams = <String, String>{
      'page': page.toString(),
      'limit': limit.toString(),
      if (status != null && status.isNotEmpty) 'status': status,
      if (search != null && search.isNotEmpty) 'search': search,
      if (type != null) 'type': type.name,
    };
    final uri = Uri.parse('$urlApi/tontine/$tontineId/deposit')
        .replace(queryParameters: queryParams);
    final response = await client.get(uri, headers: {
      'Authorization': 'Bearer $token',
    });
    if (response.statusCode == 200) {
      return PaginatedDeposits.fromResponse(jsonDecode(response.body));
    }
    throw Exception(
      l10n.unableToLoadThePayments(response.statusCode),
    );
  }

  // Deposits
  Future<void> createDeposit(int tontineId, CreateDepositDto depositDto) async {
    final token = TokenStorage.instance.token;
    final response = await client.post(
      Uri.parse('$urlApi/tontine/$tontineId/deposit'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(depositDto.toJson()),
    );
    if (response.statusCode == 201) {
      final depositData = jsonDecode(response.body);

      // Émettre un événement WebSocket pour notifier les autres utilisateurs
      try {
        final wsService = WebSocketService();
        if (wsService.isConnected) {
          wsService.emit('deposit.created', {
            'depositId': depositData['id'],
            'amount': depositDto.amount,
            'currency': depositDto.currency,
            'tontineId': tontineId,
            'memberName':
                depositData['member']?['user']?['username'] ?? 'Un membre',
          });
        }
      } catch (e) {
        _logger.warning('Error emitting WebSocket event: $e');
      }
    } else {
      throw Exception(l10n.somethingWentWrongPleaseTryAgain);
    }
  }

  Future<void> updateDeposit(
      int tontineId, int depositId, CreateDepositDto depositDto) async {
    final token = TokenStorage.instance.token;
    final response = await client.patch(
      Uri.parse('$urlApi/tontine/$tontineId/deposit/$depositId'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(depositDto.toJson()),
    );
    if (response.statusCode == 200) {
    } else {
      throw Exception(l10n.somethingWentWrongPleaseTryAgain);
    }
  }

  Future<void> deleteDeposit(int tontineId, int depositId) async {
    final token = TokenStorage.instance.token;
    final response = await client.delete(
      Uri.parse('$urlApi/tontine/$tontineId/deposit/$depositId'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );
    if (response.statusCode != 200) {
      throw Exception(l10n.somethingWentWrongPleaseTryAgain);
    }
  }

  Future<void> validateDeposit(
      int tontineId, int depositId, StatusDeposit status) async {
    final token = TokenStorage.instance.token;
    final response = await client.patch(
      Uri.parse('$urlApi/tontine/$tontineId/deposit/$depositId/status'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'status': status.toString().split('.').last}),
    );
    if (response.statusCode == 200) {
      // Émettre un événement WebSocket pour notifier les autres utilisateurs
      try {
        final depositData = jsonDecode(response.body);
        final wsService = WebSocketService();
        if (wsService.isConnected && status == StatusDeposit.VALIDATED) {
          wsService.emit('deposit.validated', {
            'depositId': depositId,
            'amount': depositData['amount'],
            'currency': depositData['currency'],
            'tontineId': tontineId,
          });
        }
      } catch (e) {
        _logger.warning('Error emitting WebSocket event: $e');
      }
    } else {
      throw Exception(l10n.somethingWentWrongPleaseTryAgain);
    }
  }

  Future<void> updateTontineConfig(
      int tontineId, CreateConfigTontineDto configDto) async {
    final token = TokenStorage.instance.token;
    final response = await client.patch(
      Uri.parse('$urlApi/tontine/$tontineId/config'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(configDto.toJson()),
    );
    if (response.statusCode != 200) {
      _logger.severe('Failed to update tontine config: ${response.body}');
      throw Exception(l10n.somethingWentWrongPleaseTryAgain);
    }
  }

  Future<void> deleteRapport(int tontineId, int rapportId) async {
    final token = TokenStorage.instance.token;
    final response = await client.delete(
      Uri.parse('$urlApi/tontine/$tontineId/rapport/$rapportId'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode != 200) {
      throw Exception(l10n.somethingWentWrongPleaseTryAgain);
    }
  }

  Future<File> downloadRapportAttachment(int tontineId, int rapportId) async {
    final token = TokenStorage.instance.token;
    final response = await client.get(
      Uri.parse('$urlApi/tontine/$tontineId/rapport/$rapportId/attachment'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode != 200) {
      throw Exception(l10n.somethingWentWrongPleaseTryAgain);
    }

    try {
      // Récupérer le nom du fichier depuis les headers
      final disposition = response.headers['content-disposition'];
      final filename = disposition != null
          ? disposition.split('filename=')[1].replaceAll('"', '')
          : 'downloaded_file';

      // Obtenir le répertoire de téléchargement
      final dir = await getApplicationDocumentsDirectory();
      final filePath = '${dir.path}/$filename';

      // Écrire le fichier
      final file = File(filePath);
      await file.writeAsBytes(response.bodyBytes);
      return file;

      // Ouvrir le fichier
      // await FileSaver.instance.saveFile(name: filename, bytes: response.bodyBytes);
    } catch (e) {
      _logger.severe('Error saving file: $e');
      rethrow;
    }
  }

  Future<void> removeMemberFromTontine(int tontineId, int memberId) async {
    final token = TokenStorage.instance.token;
    final response = await client.delete(
      Uri.parse('$urlApi/tontine/$tontineId/member/$memberId'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );
    if (response.statusCode != 200) {
      throw Exception(l10n.somethingWentWrongPleaseTryAgain);
    }
  }

  // Signalements de membres, réservés au bureau.

  /// `null` si l'API ne les connaît pas ou n'a pas répondu.
  Future<MemberReports?> getMemberReports(int tontineId) async {
    try {
      final response = await client
          .get(Uri.parse('$urlApi/tontine/$tontineId/member-report'));
      if (response.statusCode != 200) return null;
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return (
        shared: data['shared'] == true,
        items: [
          for (final json in data['items'] as List) MemberReport.fromJson(json)
        ],
      );
    } catch (e) {
      _logger.severe('Error getting member reports: $e');
      return null;
    }
  }

  /// Vide si l'API ne les connaît pas ou n'a pas répondu.
  Future<MemberWarning> getMemberWarning(int tontineId, String username) async {
    try {
      final response = await client.get(Uri.parse(
          '$urlApi/tontine/$tontineId/member-warning/'
          '${Uri.encodeComponent(username)}'));
      if (response.statusCode == 429) {
        return const MemberWarning(limited: true);
      }
      if (response.statusCode != 200) return const MemberWarning();
      return MemberWarning.fromJson(jsonDecode(response.body));
    } catch (e) {
      _logger.severe('Error getting member warning: $e');
      return const MemberWarning();
    }
  }

  Future<List<MyReport>> getMyReports() =>
      _readList('$urlApi/my-report', MyReport.fromJson);

  Future<List<T>> _readList<T>(
      String url, T Function(Map<String, dynamic>) fromJson) async {
    try {
      final response = await client.get(Uri.parse(url));
      if (response.statusCode != 200) return [];
      return [
        for (final json in jsonDecode(response.body) as List) fromJson(json)
      ];
    } catch (e) {
      _logger.severe('Error getting $url: $e');
      return [];
    }
  }

  Future<void> contestReport(int reportId, String message) async {
    _checkReport(await client.post(
      Uri.parse('$urlApi/my-report/$reportId/contest'),
      body: jsonEncode({'message': message}),
    ));
  }

  Future<void> appealReport(int reportId, String message) async {
    _checkReport(await client.post(
      Uri.parse('$urlApi/my-report/$reportId/appeal'),
      body: jsonEncode({'message': message}),
    ));
  }

  Future<void> maintainMemberReport(int tontineId, int reportId) async {
    _checkReport(await client.patch(
      Uri.parse('$urlApi/tontine/$tontineId/member-report/$reportId/maintain'),
    ));
  }

  Future<void> reportMember(
      int tontineId, int memberId, MemberReportDto dto) async {
    _checkReport(await client.post(
      Uri.parse('$urlApi/tontine/$tontineId/member-report'),
      body: jsonEncode({'memberId': memberId, ...dto.toJson()}),
    ));
  }

  /// Retire le membre et garde le motif, en une seule opération.
  Future<void> excludeMember(
      int tontineId, int memberId, MemberReportDto dto) async {
    _checkReport(await client.post(
      Uri.parse('$urlApi/tontine/$tontineId/member/$memberId/exclude'),
      body: jsonEncode(dto.toJson()),
    ));
  }

  Future<void> withdrawMemberReport(int tontineId, int reportId) async {
    _checkReport(await client.delete(
      Uri.parse('$urlApi/tontine/$tontineId/member-report/$reportId'),
    ));
  }

  void _checkReport(http.Response response) {
    if (response.statusCode == 200 || response.statusCode == 201) return;
    Object? message;
    try {
      message = (jsonDecode(response.body) as Map)['message'];
      if (message is List) message = message.firstOrNull;
    } catch (_) {
      // Réponse illisible : message général.
    }
    throw Exception(message ?? l10n.somethingWentWrongPleaseTryAgain);
  }

  Future<void> addPart(int tontineId, PartOrderDto partDto) async {
    final response = await client.post(
      Uri.parse('$urlApi/tontine/$tontineId/config/part-order'),
      body: jsonEncode(partDto.toJson()),
    );
    if (response.statusCode != 201 && response.statusCode != 200) {
      throw Exception(l10n.somethingWentWrongPleaseTryAgain);
    }
  }

  Future<void> updateMemberRoles(int memberId, List<Role> roles) async {
    final response = await client.put(
      Uri.parse('$urlApi/member/$memberId/roles'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'roles': roles.map((role) => role.toString().split('.').last).toList(),
      }),
    );
    if (response.statusCode != 200) {
      throw Exception(l10n.somethingWentWrongPleaseTryAgain);
    }
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Rôles par tontine
  // ─────────────────────────────────────────────────────────────────────────────

  /// Met à jour les rôles d'un membre dans une tontine spécifique.
  Future<void> updateMemberRolesForTontine(
      int tontineId, int memberId, List<Role> roles) async {
    final token = TokenStorage.instance.token;
    final response = await client.patch(
      Uri.parse('$urlApi/tontine/$tontineId/member/$memberId/roles'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'roles': roles.map((r) => r.toString().split('.').last).toList(),
      }),
    );
    if (response.statusCode != 200) {
      throw Exception(_extractApiErrorMessage(
        response.body,
        fallback: response.statusCode == 403
            ? l10n.onlyThePresidentCanChangeMembersRoles
            : l10n.unableToUpdateTheRoles2,
      ));
    }
  }

  String _extractApiErrorMessage(String body, {required String fallback}) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        final message = decoded['message'];
        if (message is String && message.trim().isNotEmpty) {
          return message;
        }
        if (message is List && message.isNotEmpty) {
          return message.join(', ');
        }
      }
    } catch (_) {
      // ignore parse errors
    }
    return fallback;
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Distribution du pot
  // ─────────────────────────────────────────────────────────────────────────────

  Future<PotDistribution> createDistribution(
      int tontineId, CreatePotDistributionDto dto) async {
    final token = TokenStorage.instance.token;
    final response = await client.post(
      Uri.parse('$urlApi/tontine/$tontineId/distribution'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(dto.toJson()),
    );
    if (response.statusCode == 201) {
      return PotDistribution.fromJson(jsonDecode(response.body));
    }
    final body = jsonDecode(response.body);
    throw Exception(body['message'] ?? l10n.somethingWentWrongPleaseTryAgain);
  }

  Future<void> confirmDistribution(int tontineId, int distributionId) async {
    _checkDistribution(await client.patch(
      Uri.parse(
          '$urlApi/tontine/$tontineId/distribution/$distributionId/confirm'),
      headers: {'Authorization': 'Bearer ${TokenStorage.instance.token}'},
    ));
  }

  Future<void> deleteDistribution(int tontineId, int distributionId) async {
    _checkDistribution(await client.delete(
      Uri.parse('$urlApi/tontine/$tontineId/distribution/$distributionId'),
      headers: {'Authorization': 'Bearer ${TokenStorage.instance.token}'},
    ));
  }

  void _checkDistribution(http.Response response) {
    if (response.statusCode == 200) return;
    final body = jsonDecode(response.body);
    throw Exception(body['message'] ?? l10n.somethingWentWrongPleaseTryAgain);
  }

  Future<List<PotDistribution>> getDistributions(int tontineId) async {
    try {
      final token = TokenStorage.instance.token;
      final response = await client.get(
        Uri.parse('$urlApi/tontine/$tontineId/distribution'),
        headers: {'Authorization': 'Bearer $token'},
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => PotDistribution.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      _logger.severe('Error getting distributions: $e');
      return [];
    }
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Défis d'épargne
  // ─────────────────────────────────────────────────────────────────────────────

  /// L'API renvoie à chaque fois tous les défis, du plus récent au plus ancien.
  Future<List<SavingsChallenge>> getSavingsChallenges(int tontineId) async =>
      _readSavings(await client.get(_savingsUri(tontineId), headers: _json));

  Future<List<SavingsChallenge>> createSavingsChallenge(
          int tontineId, CreateSavingsChallengeDto dto) async =>
      _readSavings(await client.post(_savingsUri(tontineId),
          headers: _json, body: jsonEncode(dto.toJson())));

  Future<List<SavingsChallenge>> stopSavingsChallenge(
          int tontineId, int id) async =>
      _readSavings(await client.patch(_savingsUri(tontineId, '/$id/stop'),
          headers: _json, body: '{}'));

  Future<List<SavingsChallenge>> joinSavingsChallenge(
          int tontineId, int id) async =>
      _readSavings(await client.post(
          _savingsUri(tontineId, '/$id/participation'),
          headers: _json,
          body: '{}'));

  Future<List<SavingsChallenge>> leaveSavingsChallenge(
          int tontineId, int id) async =>
      _readSavings(await client.delete(
          _savingsUri(tontineId, '/$id/participation'),
          headers: {'Authorization': 'Bearer ${TokenStorage.instance.token}'}));

  Future<List<SavingsChallenge>> setSavingsStep(
          int tontineId, int id, int step, bool done) async =>
      _readSavings(await client.patch(
          _savingsUri(tontineId, '/$id/step/$step'),
          headers: _json,
          body: jsonEncode({'done': done})));

  Uri _savingsUri(int tontineId, [String path = '']) =>
      Uri.parse('$urlApi/tontine/$tontineId/savings-challenge$path');

  Map<String, String> get _json => {
        'Authorization': 'Bearer ${TokenStorage.instance.token}',
        'Content-Type': 'application/json',
      };

  List<SavingsChallenge> _readSavings(http.Response response) {
    final body = jsonDecode(response.body);
    if (response.statusCode == 200 || response.statusCode == 201) {
      return [for (final json in body as List) SavingsChallenge.fromJson(json)];
    }
    final message = body['message'];
    throw Exception(message is List
        ? message.join(', ')
        : message ?? l10n.somethingWentWrongPleaseTryAgain);
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Cotisations par membre
  // ─────────────────────────────────────────────────────────────────────────────

  Future<List<MemberContribution>> getMembersContributions(
      int tontineId) async {
    try {
      final token = TokenStorage.instance.token;
      final response = await client.get(
        Uri.parse('$urlApi/tontine/$tontineId/members/contributions'),
        headers: {'Authorization': 'Bearer $token'},
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data
            .map((json) => MemberContribution.fromJson(json))
            .toList();
      }
      return [];
    } catch (e) {
      _logger.severe('Error getting members contributions: $e');
      return [];
    }
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Export CSV financier
  // ─────────────────────────────────────────────────────────────────────────────

  /// Télécharge le rapport CSV financier et l'enregistre dans les documents.
  Future<File> exportFinancialCsv(int tontineId) async {
    final token = TokenStorage.instance.token;
    final response = await client.get(
      Uri.parse('$urlApi/tontine/$tontineId/export/financial'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode != 200) {
      throw Exception(l10n.somethingWentWrongPleaseTryAgain);
    }
    final dir = await getApplicationDocumentsDirectory();
    final fileName =
        'tontine_${tontineId}_${DateFormat('yyyyMMdd').format(DateTime.now())}.csv';
    final file = File('${dir.path}/$fileName');
    await file.writeAsBytes(response.bodyBytes);
    return file;
  }

  /// Désactive la tontine : le serveur conserve toutes ses données.
  Future<void> deactivateTontine(int tontineId) async {
    final token = TokenStorage.instance.token;
    final response = await client.delete(
      Uri.parse('$urlApi/tontine/$tontineId'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );
    if (response.statusCode == 403) {
      throw Exception(l10n.onlyThePresidentCanDeactivateTheTontine);
    }
    if (response.statusCode != 200) {
      throw Exception(l10n.somethingWentWrongPleaseTryAgain);
    }
  }

  // ─────────────────────────────────────────────────────────────────────────────
  // Cycle de vie (clôture / redémarrage)
  // ─────────────────────────────────────────────────────────────────────────────

  Future<Tontine> closeTontine(int tontineId) async {
    final token = TokenStorage.instance.token;
    final response = await client.post(
      Uri.parse('$urlApi/tontine/$tontineId/close'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      final body = jsonDecode(response.body);
      // L'API répond { tontine, closureSummary }.
      return Tontine.fromJson(body['tontine'] ?? body);
    }
    throw Exception(_extractApiErrorMessage(
      response.body,
      fallback: response.statusCode == 403
          ? l10n.onlyThePresidentCanCloseTheTontine
          : l10n.unableToCloseTheTontine,
    ));
  }

  Future<ClosureSummary> getClosureSummary(int tontineId) async {
    final token = TokenStorage.instance.token;
    final response = await client.get(
      Uri.parse('$urlApi/tontine/$tontineId/closure-summary'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        return ClosureSummary.fromJson(decoded);
      }
      throw Exception(l10n.unexpectedResponseFormatForTheSummary);
    }
    throw Exception(_extractApiErrorMessage(
      response.body,
      fallback: l10n.unableToLoadTheClosingSummary,
    ));
  }

  Future<Tontine> restartTontine(
      int tontineId, RestartTontineDto dto) async {
    final token = TokenStorage.instance.token;
    final response = await client.post(
      Uri.parse('$urlApi/tontine/$tontineId/restart'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(dto.toJson()),
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      return Tontine.fromJson(jsonDecode(response.body));
    }
    if (response.statusCode == 409) {
      throw ErrorCatchable.TONTINE_TITLE_ALREADY_EXISTS;
    }
    throw Exception(_extractApiErrorMessage(
      response.body,
      fallback: response.statusCode == 403
          ? l10n.onlyThePresidentCanRestartTheTontine
          : l10n.unableToRestartTheTontine,
    ));
  }
}
