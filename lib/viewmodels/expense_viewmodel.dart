import 'package:flutter/material.dart';
import '../models/expense.dart';


// This manages all the business logic and state of the expenses.
// ChangeNotifier so it'll notify the UI for changes.
class ExpenseViewModel extends ChangeNotifier {

  // A list of expenses that are only accessable in this class.
  final List<Expense> _expenses = [];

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


  // Adds a new expense with validations.
  // If it fails, it will return an error message, and null if it succeeded.
  String? addExpense(String title, double amount, String category) {

    // If title is empty
    if (title.trim().isEmpty) {
      return 'The title cannot be empty.';
    }

    // If the amount is less than 0.
    if (amount <= 0) {
      return 'The amount must be greater that zero.';
    }

    final newExpense = Expense(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title.trim(),
      amount: amount,
      category: category,
      date: DateTime.now(),
    );

    _expenses.add(newExpense);
    notifyListeners();  // Notify the UI to rebuild.
    return null;        // No error.
  }

  // Edits an existing expense with validation.
  String? editExpense(String id, String title, double amount, String category) {

    // Find the expense to edit.
    final index = _expenses.indexWhere((expense) => expense.id == id);

    if (index == -1) {
      return 'Expense not found.';
    }

    // If title is empty
    if (title.trim().isEmpty) {
      return 'The title cannot be empty.';
    }

    // If the amount is less than 0.
    if (amount <= 0) {
      return 'The amount must be greater that zero.';
    }

    _expenses[index] = _expenses[index].copyWith(
      title: title.trim(),
      amount: amount,
      category: category,
    );

    notifyListeners();  // Notify UI.
    return null;        // No error.
  }


  // Deletes an expense by ID.
  void deleteExpense(String id) {
    _expenses.removeWhere((expense) => expense.id == id);
    notifyListeners();  // Notify the UI.
  }


  // Filters the expenses by category, then returns a new list containing only the expenses of specified category.
  List<Expense> getExpensesByCategory(String category) {
    return _expenses.where((expense) => expense.category == category).toList();
  }


  // Filters the expenses by date, then retuns the expenses between the startDate and the endDate.
  List<Expense> getExpensesByDateRange(DateTime startDate, DateTime endDate) {
    return _expenses.where((expense) {
      return expense.date.isAfter(startDate.subtract(const Duration(days: 1))) &&
      expense.date.isBefore(endDate.add(const Duration(days: 1)));
    }).toList();
  }
}