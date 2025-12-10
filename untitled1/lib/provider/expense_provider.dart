import 'package:flutter/foundation.dart';
import '../data/expense_local_data_source.dart';
import '../models/expense.dart';

class ExpenseProvider with ChangeNotifier {
  List<Expense> _items = [];

  ExpenseProvider() {
    loadExpenses();
  }

  List<Expense> get items => List.unmodifiable(_items);

  double get totalAmount => _items.fold(0.0, (sum, e) => sum + e.amount);

  Future<void> loadExpenses() async {
    _items = ExpenseLocalDataSource.getAllExpenses();
    notifyListeners();
  }

  Future<void> addExpense(Expense expense) async {
    await ExpenseLocalDataSource.addExpense(expense);
    _items.add(expense);
    notifyListeners();
  }

  Future<void> deleteExpense(String id) async {
    await ExpenseLocalDataSource.deleteExpense(id);
    _items.removeWhere((e) => e.id == id);
    notifyListeners();
  }
}
