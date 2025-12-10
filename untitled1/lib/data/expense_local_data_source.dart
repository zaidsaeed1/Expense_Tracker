import 'package:hive_flutter/hive_flutter.dart';
import '../models/expense.dart';

class ExpenseLocalDataSource {
  static const String _boxName = 'expenses_box';

  // This will run before the app starts (we will call it in main.dart)
  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox<Map>(_boxName);
  }

  static Box<Map> get _box => Hive.box<Map>(_boxName);

  // Load all stored expenses
  static List<Expense> getAllExpenses() {
    return _box.values.map((data) => Expense.fromMap(data)).toList();
  }

  // Add new expense
  static Future<void> addExpense(Expense expense) async {
    await _box.put(expense.id, expense.toMap());
  }

  // Delete expense
  static Future<void> deleteExpense(String id) async {
    await _box.delete(id);
  }

  // Clear all data (not used now, but useful later)
  static Future<void> clearAll() async {
    await _box.clear();
  }
}
