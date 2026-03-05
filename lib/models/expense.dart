import 'package:cloud_firestore/cloud_firestore.dart';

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


  // Creates an Expense from Firestore document.
  // Factory constructor to create an Expense instance from Firestore data.
  factory Expense.fromFirestore(String id, Map<String, dynamic> data) {
    return Expense(
      id: id,
      title: data['title'] ?? '',
      amount: (data['amount'] ?? 0).toDouble(),
      category: data['category'] ?? 'Other',
      date: (data['date'] as Timestamp).toDate(),
    );
  }


  // Converts Expense to Map for Firestore storage.
  // Used when adding/updating documents in Firestore.
  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'amount': amount,
      'category': category,
      'date': Timestamp.fromDate(date),
    };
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