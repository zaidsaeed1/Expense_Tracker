class Expense {
  final String id;
  final double amount;
  final String category;
  final DateTime date;
  final String notes;

  Expense({
    required this.id,
    required this.amount,
    required this.category,
    required this.date,
    required this.notes,
  });

  // Convert object into Map to save in Hive
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'amount': amount,
      'category': category,
      'date': date.toIso8601String(),
      'notes': notes,
    };
  }

  // Convert Map from Hive back into Expense object
  factory Expense.fromMap(Map<dynamic, dynamic> map) {
    return Expense(
      id: map['id'] as String,
      amount: (map['amount'] as num).toDouble(),
      category: map['category'] as String,
      date: DateTime.parse(map['date'] as String),
      notes: map['notes'] as String,
    );
  }
}
