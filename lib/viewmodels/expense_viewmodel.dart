import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';  // Add this import
import '../models/expense.dart';

// This manages all the business logic and state of the expenses.
// ChangeNotifier so it'll notify the UI for changes.
class ExpenseViewModel extends ChangeNotifier {

  // Firestore instance for database operations
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // A list of expenses that are only accessible in this class.
  List<Expense> _expenses = [];

  // Getter
  List<Expense> get expenses => List.unmodifiable(_expenses);

  // Calculates the total expenses.
  double get totalExpenses {
    return _expenses.fold(0, (sum, expense) => sum + expense.amount);
  }

  // Groups expenses by category and calculates the total of that category.
  Map<String, double> get expenseByCategory {
    final Map<String, double> categoryTotals = {};

    for (var expense in _expenses) {
      categoryTotals.update(
        expense.category,
            (value) => value + expense.amount,
        ifAbsent: () => expense.amount,
      );
    }

    return categoryTotals;
  }

  // Constructor - sets up real-time listener to Firestore
  // This will automatically update _expenses whenever data changes in the database
  ExpenseViewModel() {
    _setupRealTimeListener();
  }

  // Sets up a real-time listener to Firestore.
  // Updates _expenses and notifies UI whenever data changes.
  void _setupRealTimeListener() {
    _firestore
        .collection('expenses')
        .orderBy('date', descending: true)
        .snapshots()
        .listen((snapshot) {
      _expenses = snapshot.docs
          .map((doc) => Expense.fromFirestore(doc.id, doc.data()))
          .toList();
      notifyListeners(); // Notify UI of changes
    });
  }

  // Adds a new expense with validations.
  // If it fails, it will return an error message, and null if it succeeded.
  Future<String?> addExpense(String title, double amount, String category) async {

    // If title is empty
    if (title.trim().isEmpty) {
      return 'The title cannot be empty.';
    }

    // If the amount is less than or equal to 0.
    if (amount <= 0) {
      return 'The amount must be greater than zero.';
    }

    try {
      final newExpense = Expense(
        title: title.trim(),
        amount: amount,
        category: category,
        date: DateTime.now(),
      );

      // Save to Firestore instead of local list
      await _firestore.collection('expenses').add(newExpense.toFirestore());

      return null; // No error.
    } catch (e) {
      return 'Error adding expense: $e';
    }
  }

  // Edits an existing expense with validation.
  Future<String?> editExpense(String id, String title, double amount, String category) async {

    // If title is empty
    if (title.trim().isEmpty) {
      return 'The title cannot be empty.';
    }

    // If the amount is less than or equal to 0.
    if (amount <= 0) {
      return 'The amount must be greater than zero.';
    }

    try {
      // Update in Firestore instead of local list
      await _firestore.collection('expenses').doc(id).update({
        'title': title.trim(),
        'amount': amount,
        'category': category,
        // Note: We don't update 'date' to preserve the original creation date
      });

      return null; // No error.
    } catch (e) {
      return 'Error updating expense: $e';
    }
  }

  // Deletes an expense by ID.
  Future<void> deleteExpense(String id) async {
    try {
      await _firestore.collection('expenses').doc(id).delete();
    } catch (e) {
      print('Error deleting expense: $e');
    }
  }

  // Filters the expenses by category, then returns a new list containing only the expenses of specified category.
  List<Expense> getExpensesByCategory(String category) {
    return _expenses.where((expense) => expense.category == category).toList();
  }

  // Filters the expenses by date, then returns the expenses between the startDate and the endDate.
  List<Expense> getExpensesByDateRange(DateTime startDate, DateTime endDate) {
    return _expenses.where((expense) {
      return expense.date.isAfter(startDate.subtract(const Duration(days: 1))) &&
          expense.date.isBefore(endDate.add(const Duration(days: 1)));
    }).toList();
  }
}