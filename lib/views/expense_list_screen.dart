import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../viewmodels/expense_viewmodel.dart';
import '../models/expense.dart';

// The main screen for displaying and managing the expenses. Uses the consumer to listen to ViewModel changes.
class ExpenseListScreen extends StatelessWidget {
  ExpenseListScreen({super.key});

  // Form input controllers.
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  String _selectedCategory = Expense.categories.first;
  String? _editingId;

  // Shows a dialog for adding/editing expenses.
  // [context] - Build context
  // [viewModel] - ExpenseViewModel instance
  // [expenseToEdit] - Optional expense for editing mode
  void _showExpenseDialog(BuildContext context, ExpenseViewModel viewModel,
      {Expense? expenseToEdit}) {

    // Reset form state.
    _titleController.clear();
    _amountController.clear();
    _editingId = null;

    // If editing, populate the form with existing data.
    if (expenseToEdit != null) {
      _titleController.text = expenseToEdit.title;
      _amountController.text = expenseToEdit.amount.toString();
      _selectedCategory = expenseToEdit.category;
      _editingId = expenseToEdit.id;
    }

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) {

          return AlertDialog(
            title: Text(expenseToEdit == null ? 'Add Expense' : 'Edit Expense'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [

                  // Title input field
                  TextField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText: 'Title',
                      hintText: 'Enter expense title',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Amount input field
                  TextField(
                    controller: _amountController,
                    decoration: const InputDecoration(
                      labelText: 'Amount',
                      hintText: 'Enter amount',
                      border: OutlineInputBorder(),
                      prefixText: '',
                    ),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  ),
                  const SizedBox(height: 16),

                  // Category dropdown
                  DropdownButtonFormField<String>(
                    initialValue: _selectedCategory,
                    decoration: const InputDecoration(
                      labelText: 'Category',
                      border: OutlineInputBorder(),
                    ),
                    items: Expense.categories.map((category) {
                      return DropdownMenuItem(
                        value: category,
                        child: Text(category),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedCategory = value!;
                      });
                    },
                  ),
                ],
              ),
            ),
            actions: [
              // Cancel button
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),

              // Save button
              ElevatedButton(
                onPressed: () async {
                  // Validate amount input
                  final amount = double.tryParse(_amountController.text);

                  String? error;
                  if (_editingId == null) {
                    // Add new expense
                    error = await viewModel.addExpense(
                      _titleController.text,
                      amount ?? 0,
                      _selectedCategory,
                    );
                  } else {
                    // Edit existing expense
                    error = await viewModel.editExpense(
                      _editingId!,
                      _titleController.text,
                      amount ?? 0,
                      _selectedCategory,
                    );
                  }

                  // Show error message if validation failed
                  if (error != null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(error),
                        backgroundColor: Colors.red,
                      ),
                    );
                  } else {
                    Navigator.pop(dialogContext);
                  }
                },
                child: Text(expenseToEdit == null ? 'Add' : 'Save'),
              ),
            ],
          );
        },
      ),
    );
  }

  // Shows a delete confirmation dialog.
  void _showDeleteDialog(BuildContext context, ExpenseViewModel viewModel, String id) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Expense'),
        content: const Text('Are you sure you want to delete this expense?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await viewModel.deleteExpense(id);
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Expense deleted successfully'),
                  backgroundColor: Colors.red,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Expense Tracker'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.grey,
      ),

      // Main content with Consumer to listen to ViewModel changes.
      body: Consumer<ExpenseViewModel>(
        builder: (context, viewModel, child) {
          return Column(
            children: [
              // Total expenses card that updates automatically.
              Card(
                margin: const EdgeInsets.all(16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Text(
                        'Total Expenses',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${viewModel.totalExpenses.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.black45,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Expenses by Category Section.
              if (viewModel.expenseByCategory.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Expenses by Category',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        height: 120,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: viewModel.expenseByCategory.entries.length,
                          itemBuilder: (context, index) {
                            final entry = viewModel.expenseByCategory.entries.elementAt(index);
                            final percentage = (entry.value / viewModel.totalExpenses * 100).toStringAsFixed(1);

                            return Container(
                              width: 140,
                              margin: const EdgeInsets.only(right: 8),
                              child: Card(
                                color: Colors.blue.shade50,
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        entry.key,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${entry.value.toStringAsFixed(2)}',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.blue.shade800,
                                        ),
                                      ),
                                      Text(
                                        '$percentage%',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),

              // Category summary header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Recent Expenses',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      '${viewModel.expenses.length} items',
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),

              // List of expenses
              Expanded(
                child: viewModel.expenses.isEmpty
                    ? const Center(
                  child: Text('No expenses yet. Tap + to add one!'),
                )
                    : ListView.builder(
                  itemCount: viewModel.expenses.length,
                  itemBuilder: (context, index) {
                    final expense = viewModel.expenses[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      child: ListTile(
                        // Category icon with color based on category
                        leading: CircleAvatar(
                          backgroundColor: _getCategoryColor(expense.category).withOpacity(0.2),
                          child: Text(
                            expense.category[0],
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: _getCategoryColor(expense.category),
                            ),
                          ),
                        ),

                        // Expense details
                        title: Text(expense.title),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              expense.category,
                              style: TextStyle(
                                color: _getCategoryColor(expense.category),
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              DateFormat('MMM dd, yyyy - hh:mm a').format(expense.date),
                              style: const TextStyle(fontSize: 12),
                            ),
                          ],
                        ),
                        trailing: Text(
                          '${expense.amount.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),

                        // Edit and delete options
                        onTap: () => _showExpenseDialog(
                          context,
                          viewModel,
                          expenseToEdit: expense,
                        ),
                        onLongPress: () => _showDeleteDialog(
                          context,
                          viewModel,
                          expense.id!,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),

      // Floating action button to add new expense
      floatingActionButton: Consumer<ExpenseViewModel>(
        builder: (context, viewModel, child) {
          return FloatingActionButton(
            onPressed: () => _showExpenseDialog(context, viewModel),
            child: const Icon(Icons.add),
          );
        },
      ),
    );
  }

  // Helper method to get color for each category
  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Food':
        return Colors.orange;
      case 'Transportation':
        return Colors.blue;
      case 'Entertainment':
        return Colors.purple;
      case 'Shopping':
        return Colors.pink;
      case 'Bills':
        return Colors.green;
      case 'Healthcare':
        return Colors.red;
      case 'Education':
        return Colors.teal;
      default:
        return Colors.grey;
    }
  }
}