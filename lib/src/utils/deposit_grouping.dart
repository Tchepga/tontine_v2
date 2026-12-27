import '../localization/l10n.dart';
import '../providers/models/deposit.dart';

List<String> get _months => [
  l10n.january,
  l10n.february,
  l10n.march,
  l10n.april,
  l10n.may,
  l10n.june,
  l10n.july,
  l10n.august,
  l10n.september,
  l10n.october,
  l10n.november,
  l10n.december,
];

/// Ex. « Décembre 2026 ».
String monthLabel(DateTime date) => '${_months[date.month - 1]} ${date.year}';

/// Intercale un titre de mois (String) avant les versements (Deposit) de ce
/// mois. L'ordre reçu de l'API est conservé.
List<Object> withMonthHeaders(List<Deposit> deposits) {
  final rows = <Object>[];
  String? current;
  for (final deposit in deposits) {
    final label = monthLabel(deposit.creationDate);
    if (label != current) {
      rows.add(label);
      current = label;
    }
    rows.add(deposit);
  }
  return rows;
}
