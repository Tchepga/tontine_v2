import '../providers/models/deposit.dart';

const _months = [
  'Janvier',
  'Février',
  'Mars',
  'Avril',
  'Mai',
  'Juin',
  'Juillet',
  'Août',
  'Septembre',
  'Octobre',
  'Novembre',
  'Décembre',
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
