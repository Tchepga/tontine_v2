class CreatePotDistributionDto {
  final int recipientId;
  final double amount;
  final String period; // ISO date string, e.g. '2024-03-01'
  final String? notes;

  CreatePotDistributionDto({
    required this.recipientId,
    required this.amount,
    required this.period,
    this.notes,
  });

  Map<String, dynamic> toJson() => {
        'recipientId': recipientId,
        'amount': amount,
        'period': period,
        if (notes != null) 'notes': notes,
      };
}
