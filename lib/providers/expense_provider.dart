import 'package:flutter/foundation.dart';
import '../db/database_helper.dart';
import '../models/expense.dart';
import '../models/expense_category.dart';

class ExpenseProvider with ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<Expense> _expenses = [];
  List<ExpenseCategory> _categories = [];

  List<Expense> get expenses => _expenses;
  List<ExpenseCategory> get categories => _categories;

  // Calculate total amount of all expenses
  double get totalAmount {
    return _expenses.fold(0, (sum, expense) => sum + expense.amount);
  }

  // Get expenses grouped by date
  Map<DateTime, List<Expense>> get expensesByDate {
    final Map<DateTime, List<Expense>> grouped = {};
    
    for (var expense in _expenses) {
      // Strip time from date for grouping
      final date = DateTime(
        expense.date.year,
        expense.date.month,
        expense.date.day,
      );
      
      if (!grouped.containsKey(date)) {
        grouped[date] = [];
      }
      grouped[date]!.add(expense);
    }
    
    // Sort dates in descending order
    final sortedKeys = grouped.keys.toList()..sort((a, b) => b.compareTo(a));
    return Map.fromEntries(sortedKeys.map((key) => MapEntry(key, grouped[key]!)));
  }

  ExpenseProvider() {
    _loadExpenses();
    _loadCategories();
  }

  Future<void> _loadExpenses() async {
    _expenses = await _dbHelper.getExpenses();
    notifyListeners();
  }

  Future<void> _loadCategories() async {
    _categories = await _dbHelper.getCategories();
    notifyListeners();
  }

  Future<void> addExpense(Expense expense) async {
    await _dbHelper.insertExpense(expense);
    await _loadExpenses();
  }

  Future<void> updateExpense(Expense expense) async {
    await _dbHelper.updateExpense(expense);
    await _loadExpenses();
  }

  Future<void> deleteExpense(int id) async {
    await _dbHelper.deleteExpense(id);
    await _loadExpenses();
  }

  Future<void> addCategory(ExpenseCategory category) async {
    await _dbHelper.insertCategory(category);
    await _loadCategories();
  }

  Future<void> deleteCategory(int id) async {
    await _dbHelper.deleteCategory(id);
    await _loadCategories();
  }

  Map<String, double> getCategoryTotals() {
    final Map<String, double> totals = {};
    for (var expense in _expenses) {
      totals[expense.category] =
          (totals[expense.category] ?? 0) + expense.amount;
    }
    return totals;
  }
} 