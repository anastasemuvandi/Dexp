class Budget {
  final int? id;
  final String month; // "YYYY-MM"
  final int? categoryId; // null = overall monthly budget
  final double amount;

  const Budget({
    this.id,
    required this.month,
    this.categoryId,
    required this.amount,
  });

  factory Budget.fromMap(Map<String, dynamic> map) => Budget(
        id: map['id'] as int?,
        month: map['month'] as String,
        categoryId: map['category_id'] as int?,
        amount: (map['amount'] as num).toDouble(),
      );

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'month': month,
        'category_id': categoryId,
        'amount': amount,
      };

  Budget copyWith({int? id, String? month, int? categoryId, double? amount}) =>
      Budget(
        id: id ?? this.id,
        month: month ?? this.month,
        categoryId: categoryId ?? this.categoryId,
        amount: amount ?? this.amount,
      );
}
