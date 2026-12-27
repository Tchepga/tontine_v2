import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tontine_v2/src/providers/models/deposit.dart';
import 'package:tontine_v2/src/providers/models/enum/deposit_type.dart';
import 'package:tontine_v2/src/providers/models/enum/loop_period.dart';
import 'package:tontine_v2/src/providers/models/enum/role.dart';
import 'package:tontine_v2/src/providers/models/enum/status_deposit.dart';
import 'package:tontine_v2/src/providers/models/event.dart';
import 'package:tontine_v2/src/providers/models/home_summary.dart';
import 'package:tontine_v2/src/providers/models/tontine.dart';
import 'package:tontine_v2/src/screen/services/tontine_service.dart';
import 'package:tontine_v2/src/utils/home_summary_utils.dart';

import 'helpers/fixtures.dart';

// Awa (1) préside et a deux parts, Ben (2) et Cléa (3) en ont une.
final _awa = makeMember(id: 1, firstname: 'Awa', roles: [Role.PRESIDENT]);
final _ben = makeMember(id: 2, firstname: 'Ben');
final _clea = makeMember(id: 3, firstname: 'Cléa');
final _members = [_awa, _ben, _clea];

final _monthlyParts = [
  makePartOrder(id: 1, order: 1, member: _awa, period: DateTime.utc(2026, 10, 5)),
  makePartOrder(id: 2, order: 2, member: _ben, period: DateTime.utc(2026, 11, 5)),
  makePartOrder(id: 3, order: 3, member: _clea, period: DateTime.utc(2026, 12, 5)),
  makePartOrder(id: 4, order: 4, member: _awa, period: DateTime.utc(2027, 1, 5)),
];

int _id = 0;
Deposit _pay(int member, double amount, DateTime date,
        {String? reasons = 'VERSEMENT',
        StatusDeposit status = StatusDeposit.VALIDATED}) =>
    makeDeposit(
      id: ++_id,
      amount: amount,
      author: _members[member - 1],
      creationDate: date,
      reasons: reasons,
      status: status,
    );

/// Novembre complet : 100 par part et 10 de fond par part.
List<Deposit> _november() => [
      for (final (member, parts) in [(1, 2), (2, 1), (3, 1)]) ...[
        for (var i = 0; i < parts; i++)
          _pay(member, 100, DateTime.utc(2026, 11, 5),
              reasons: 'Cotisation Novembre 2026'),
        _pay(member, 10.0 * parts, DateTime.utc(2026, 11, 5),
            reasons: 'Fond Novembre 2026'),
      ],
    ];

HomeSummary _summary(
  List<Deposit> deposits, {
  DateTime? now,
  int? me = 1,
  List<PartOrder>? parts,
  LoopPeriod loop = LoopPeriod.MONTHLY,
  List<Event> events = const [],
}) =>
    buildHomeSummary(
      tontine: makeTontine(
          members: _members, parts: parts ?? _monthlyParts, loopPeriod: loop),
      memberId: me,
      deposits: deposits,
      events: events,
      now: now ?? DateTime(2026, 12, 3, 10),
    );

class _PagedService extends TontineService {
  _PagedService(this.all, {this.changeOnce = false});
  List<Deposit> all;
  bool changeOnce;
  final pages = <int>[];

  @override
  Future<PaginatedDeposits> getDeposits(int tontineId,
      {int page = 1,
      int limit = 20,
      String? status,
      String? search,
      DepositType? type}) async {
    pages.add(page);
    final result = PaginatedDeposits(
      items: all.skip((page - 1) * limit).take(limit).toList(),
      total: all.length,
      page: page,
      limit: limit,
      hasMore: page * limit < all.length,
    );
    if (changeOnce) {
      changeOnce = false;
      all = all.sublist(1);
    }
    return result;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    dotenv.loadFromString(envString: 'API_URL=http://localhost');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) async => '.dart_tool',
    );
  });

  group('ma cotisation', () {
    test('le montant attendu suit le nombre de parts, sans le fond', () {
      final mine = _summary(_november()).mine!;
      expect(mine.parts, 2);
      expect(mine.contribution.expected, 200);
      expect(mine.fund.expected, 20);
      expect(mine.status, ContributionStatus.toPay);
      expect(mine.contribution.missing, 200);
      expect(mine.paidOn, isNull);
    });

    test('en retard le lendemain de la date, pas le jour même', () {
      final day = _summary(_november(), now: DateTime(2026, 12, 5, 23, 59));
      expect(day.dueDate, DateTime(2026, 12, 5));
      expect(day.mine!.status, ContributionStatus.toPay);
      expect(_summary(_november(), now: DateTime(2026, 12, 6)).mine!.status,
          ContributionStatus.late);
    });

    test('un versement partiel ne suffit pas', () {
      final mine = _summary([
        ..._november(),
        _pay(1, 100, DateTime.utc(2026, 12, 2)),
      ]).mine!;
      expect(mine.status, ContributionStatus.toPay);
      expect(mine.contribution.missing, 100);
      expect(mine.paidOn, DateTime(2026, 12, 2));
    });

    test('à valider, puis payée', () {
      final first = _pay(1, 100, DateTime.utc(2026, 12, 2));
      expect(
          _summary([
            ..._november(),
            first,
            _pay(1, 100, DateTime.utc(2026, 12, 3),
                status: StatusDeposit.PENDING),
          ]).mine!.status,
          ContributionStatus.toValidate);
      expect(
          _summary([
            ..._november(),
            first,
            _pay(1, 100, DateTime.utc(2026, 12, 3)),
          ]).mine!.status,
          ContributionStatus.paid);
    });

    test('fond, sanction, report et versement rejeté ne comptent pas', () {
      final mine = _summary([
        ..._november(),
        for (final reasons in ['Fond', 'SANCTION', 'Report solde 2025'])
          _pay(1, 200, DateTime.utc(2026, 12, 2), reasons: reasons),
        _pay(1, 200, DateTime.utc(2026, 12, 2),
            status: StatusDeposit.REJECTED),
      ]).mine!;
      expect(mine.status, ContributionStatus.toPay);
      expect(mine.contribution.missing, 200);
      expect(mine.fund.validated, 200);
      expect(mine.paidOn, isNull);
    });

    test('sans historique, le montant reste inconnu', () {
      final summary = _summary([_pay(1, 200, DateTime.utc(2026, 12, 2))]);
      expect(summary.mine!.contribution.expected, isNull);
      expect(summary.mine!.contribution.missing, isNull);
      expect(summary.mine!.status, ContributionStatus.paid);
      expect(summary.current!.pot, isNull);
    });

    test('un membre sans part n\'a rien à payer', () {
      final summary =
          _summary(_november(), me: 3, parts: _monthlyParts.take(2).toList());
      expect(summary.mine!.status, ContributionStatus.notConcerned);
      expect(summary.group!.total, 2);
    });
  });

  group('le bénéficiaire du mois', () {
    // Cléa reçoit le pot de décembre.
    HomeSummary at(List<Deposit> extra, {int me = 3}) =>
        _summary([..._november(), ...extra],
            me: me, now: DateTime(2026, 12, 20));

    test('sans versement, sa cotisation est comprise dans son pot', () {
      final summary = at(const []);
      expect(summary.mine!.status, ContributionStatus.included);
      expect(summary.current!.pot, 400);
      final group = at(const [], me: 1).group!;
      expect([group.paid, group.unpaid], [1, 2]);
      expect(group.unpaidMembers.map((m) => m.member.firstname),
          isNot(contains('Cléa')));
    });

    test('avec un versement, elle est payée comme les autres', () {
      expect(at([_pay(3, 100, DateTime.utc(2026, 12, 2))]).mine!.status,
          ContributionStatus.paid);
    });

    test('un versement en attente reste à valider', () {
      expect(
          at([
            _pay(3, 100, DateTime.utc(2026, 12, 2),
                status: StatusDeposit.PENDING)
          ]).mine!.status,
          ContributionStatus.toValidate);
    });

    test('le fond reste dû', () {
      expect(at(const []).mine!.fund.missing, 10);
    });
  });

  group('groupe', () {
    // Awa reçoit le pot : personne n'est à jour sans avoir versé.
    final parts = [
      makePartOrder(
          id: 1, order: 1, member: _awa, period: DateTime.utc(2026, 12, 5)),
      ..._monthlyParts.skip(1).where((p) => p.order != 3),
      makePartOrder(
          id: 3, order: 3, member: _clea, period: DateTime.utc(2027, 2, 5)),
    ];
    final deposits = [
      ..._november(),
      _pay(1, 200, DateTime.utc(2026, 12, 2)),
      _pay(2, 100, DateTime.utc(2026, 12, 2), status: StatusDeposit.PENDING),
    ];

    test('le bureau voit les noms', () {
      final group = _summary(deposits, parts: parts).group!;
      expect([group.paid, group.toValidate, group.unpaid, group.total],
          [1, 1, 1, 3]);
      expect(group.toValidateMembers.single.member.firstname, 'Ben');
      expect(group.unpaidMembers.single.member.firstname, 'Cléa');
    });

    test('un simple membre voit seulement les nombres', () {
      final group = _summary(deposits, me: 2, parts: parts).group!;
      expect(group.total, 3);
      expect(group.toValidateMembers, isEmpty);
      expect(group.unpaidMembers, isEmpty);
    });
  });

  group('bénéficiaires', () {
    test('mois en cours et suivant, avec le pot sans le fond', () {
      final summary = _summary(_november());
      expect(summary.current!.parts.single.member.firstname, 'Cléa');
      expect(summary.current!.pot, 400);
      expect(summary.next!.parts.single.member.firstname, 'Awa');
      expect(summary.next!.date, DateTime(2027, 1, 5));
    });

    test('après le dernier passage, on ne revient pas au premier', () {
      final summary = _summary(const [], now: DateTime(2027, 1, 10));
      expect(summary.current!.parts.single.order, 4);
      expect(summary.next, isNull);
    });

    test('deux bénéficiaires la même période', () {
      final summary = _summary(const [], parts: [
        ..._monthlyParts,
        makePartOrder(
            id: 5, order: 5, member: _ben, period: DateTime.utc(2026, 12, 20)),
      ]);
      expect(summary.current!.parts, hasLength(2));
      expect(summary.dueDate, DateTime(2026, 12, 5));
    });
  });

  group('périodes', () {
    test('la semaine passe le nouvel an sans se couper', () {
      expect(periodStart(DateTime(2027, 1, 2), LoopPeriod.WEEKLY),
          DateTime(2026, 12, 28));
      final summary = _summary([
        _pay(1, 200, DateTime.utc(2026, 12, 22)),
        _pay(2, 100, DateTime.utc(2026, 12, 23)),
        _pay(2, 100, DateTime.utc(2026, 12, 29)),
      ],
          me: 2,
          loop: LoopPeriod.WEEKLY,
          now: DateTime(2027, 1, 2),
          parts: [
            makePartOrder(id: 1, order: 1, member: _awa, period: DateTime.utc(2026, 12, 23)),
            makePartOrder(id: 2, order: 2, member: _ben, period: DateTime.utc(2026, 12, 30)),
            makePartOrder(id: 3, order: 3, member: _awa, period: DateTime.utc(2027, 1, 6)),
          ]);
      expect(summary.mine!.status, ContributionStatus.paid);
      expect(summary.current!.parts.single.order, 2);
      expect(summary.next!.parts.single.order, 3);
    });

    test('chaque jour est une période', () {
      final summary = _summary([
        _pay(1, 200, DateTime.utc(2026, 12, 2)),
        _pay(2, 100, DateTime.utc(2026, 12, 2)),
        _pay(1, 200, DateTime.utc(2026, 12, 3)),
      ], loop: LoopPeriod.DAILY);
      expect(summary.mine!.status, ContributionStatus.paid);
      expect(summary.group!.paid, 1);
    });

    test('la date choisie reste dans son mois, quel que soit le fuseau', () {
      final deposits = [
        ..._november(),
        _pay(2, 100, DateTime.utc(2026, 12, 1)),
        _pay(3, 100, DateTime.utc(2026, 12, 31, 23, 30)),
      ];
      expect(_summary(deposits).group!.paid, 2);
    });
  });

  test('prochain événement : celui en cours, sinon le plus proche', () {
    Event event(int id, DateTime start, [DateTime? end]) => Event.fromJson({
          ...eventJson(id: id),
          'startDate': start.toIso8601String(),
          'endDate': end?.toIso8601String(),
        });
    final past = event(1, DateTime.utc(2026, 12, 1));
    final running = event(
        2, DateTime.utc(2026, 12, 3, 9), DateTime.utc(2026, 12, 3, 12));
    final later = event(3, DateTime.utc(2026, 12, 20));
    expect(_summary(const [], events: [later, running, past]).nextEvent!.id, 2);
    expect(_summary(const [], events: [later, past]).nextEvent!.id, 3);
    expect(_summary(const [], events: [past]).nextEvent, isNull);
  });

  group('chargement', () {
    List<Deposit> days(int count) => [
          for (var i = 0; i < count; i++)
            _pay(1, 1, DateTime.utc(2026, 12, 3).subtract(Duration(days: i))),
        ];

    test('lit toutes les pages utiles, et pas plus', () async {
      final service = _PagedService(days(450));
      final result = await loadDepositsSince(
          service, 1, DateTime(2026, 12, 3 - 149));
      expect(result, hasLength(150));
      expect(service.pages, [1, 2]);
    });

    test('recommence si la liste change entre deux pages', () async {
      final service = _PagedService(days(150), changeOnce: true);
      final result = await loadDepositsSince(service, 1, DateTime(2020));
      expect(result.map((d) => d.id).toSet(), hasLength(149));
      expect(service.pages, [1, 2, 1, 2]);
    });
  });
}
