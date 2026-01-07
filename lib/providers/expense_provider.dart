import 'package:flutter/material.dart';
import '../models/expense.dart';

class ExpenseProvider extends ChangeNotifier {
  final List<Expense> _expenses = [];

  List<Expense> get expenses => _expenses;

  /// Thêm chi tiêu
  void addExpense(Expense expense) {
    _expenses.add(expense);
    notifyListeners();
  }

  /// Lấy chi tiêu theo NGÀY
  List<Expense> expensesByDay(DateTime date) {
    return _expenses.where((e) =>
        e.date.year == date.year &&
        e.date.month == date.month &&
        e.date.day == date.day).toList();
  }

  /// Sau này thống kê THÁNG
  List<Expense> expensesByMonth(int year, int month) {
    return _expenses.where((e) =>
        e.date.year == year && e.date.month == month).toList();
  }
}
