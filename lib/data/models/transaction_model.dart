class TransactionModel {
  const TransactionModel({
    required this.id,
    required this.title,
    required this.category,
    required this.notes,
    required this.amountValue,
    required this.type,
    required this.dateTime,
    this.iconKey,
    this.isScheduled = false,
    this.sentiment = 'neutral',
  });

  final String id;
  final String title;
  final String category;
  final String notes;
  final double amountValue;
  final String type;
  final DateTime dateTime;
  final String? iconKey;
  final bool isScheduled;
  final String sentiment;

  bool get income => type == 'income';

  TransactionModel copyWith({
    String? id,
    String? title,
    String? category,
    String? notes,
    double? amountValue,
    String? type,
    DateTime? dateTime,
    String? iconKey,
    bool? isScheduled,
    String? sentiment,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      notes: notes ?? this.notes,
      amountValue: amountValue ?? this.amountValue,
      type: type ?? this.type,
      dateTime: dateTime ?? this.dateTime,
      iconKey: iconKey ?? this.iconKey,
      isScheduled: isScheduled ?? this.isScheduled,
      sentiment: sentiment ?? this.sentiment,
    );
  }
}
