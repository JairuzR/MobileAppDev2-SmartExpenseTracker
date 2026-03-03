class Expense {
  final String? id;
  final String title;
  final double amount;
  final String category;
  final DateTime date;

  // The constructor with the required fields.
  Expense({
    this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
});

  // Creates a copy of Expense with optional new values, which is used for editing the expenses.
  Expense copyWith({
    String? id,
    String? title,
    double? amount,
    String? category,
    DateTime? date,
}) {
    return Expense(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      date: date ?? this.date,
    );
  }

  // A predefined list of categories to choose from. It's static so it can be accessed without creating an Expense instance.
  static List<String> categories = [
    'Food',
    'Transportation',
    'Entertainment',
    'Shopping',
    'Bills',
    'Healthcare',
    'Education',
    'Other',
  ];
}