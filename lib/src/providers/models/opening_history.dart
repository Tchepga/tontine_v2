/// Ce qui a été rendu avant le départ de la tontine. Simple trace : ni le
/// solde ni les parts n'en dépendent.
class OpeningHistory {
  final double total;
  final List<OpeningWithdrawal> withdrawals;

  const OpeningHistory({required this.total, this.withdrawals = const []});

  /// Au centime près : les soustractions décimales laissent des résidus.
  double get remaining =>
      ((total - withdrawals.fold(0.0, (sum, w) => sum + w.amount)) * 100)
          .round() /
      100;

  static OpeningHistory? fromJson(dynamic json) {
    if (json is! Map) return null;
    return OpeningHistory(
      total: (json['total'] as num).toDouble(),
      withdrawals: [
        for (final w in json['withdrawals'] as List? ?? const [])
          OpeningWithdrawal(
              w['name'].toString(), (w['amount'] as num).toDouble()),
      ],
    );
  }

  Map<String, dynamic> toJson() => {
        'total': total,
        'withdrawals': [
          for (final w in withdrawals) {'name': w.name, 'amount': w.amount},
        ],
      };
}

class OpeningWithdrawal {
  /// Nom libre : la personne n'est pas forcément membre.
  final String name;
  final double amount;
  const OpeningWithdrawal(this.name, this.amount);
}
