import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../database/app_database.dart';
import 'home_header.dart';
import 'empty_expense.dart';
import '../calendar/month_picker_dialog.dart';
import '../calendar/calendar_screen.dart';
import 'package:quanlichitieucanhan/features/home/edit_expense_screen.dart';
import 'edit_transfer_screen.dart';
import 'expense_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedMonth = DateTime.now().month;
  int selectedYear = DateTime.now().year;

  List<Map<String, dynamic>> expenses = [];
  double totalExpense = 0;
  double totalIncome = 0;
  double balance = 0;

  @override
  void initState() {
    super.initState();
    _loadExpenses();
  }

  Future<void> _loadExpenses() async {
    final rows = await AppDatabase().getExpensesByMonth(
      year: selectedYear,
      month: selectedMonth,
    );

    final transfers = await AppDatabase().getTransfersByMonth(
      year: selectedYear,
      month: selectedMonth,
    );

    double expenseSum = 0;
    double incomeSum = 0;

    final List<Map<String, dynamic>> result = [];

    // Chi tiêu & thu nhập
    for (final e in rows) {
      final amount = (e['amount'] as num).toDouble();
      if (e['type'] == 0) expenseSum += amount;
      if (e['type'] == 1) incomeSum += amount;

      final int colorValue = e['categoryColor'] ?? 0xFFB0BEC5;
      IconData iconData = Icons.category;
      if (e['categoryIcon'] != null) {
        final iconRaw = e['categoryIcon'].toString();
        final codePoint = int.tryParse(iconRaw);
        if (codePoint != null) {
          iconData = IconData(codePoint, fontFamily: 'MaterialIcons');
        } else {
          iconData = _iconFromString(iconRaw);
        }
      }

      result.add({
        ...e,
        'categoryName': e['categoryName'] ?? 'Không tên',
        'categoryColor': colorValue,
        'categoryIconData': iconData,
        'isTransfer': false,
        'type': e['type'],
      });
    }

    // Chuyển khoản
    for (final t in transfers) {
      final amount = (t['amount'] as num).toDouble();
      result.add({
        'id': t['id'],
        'type': 2,
        'fromAccountName': t['fromAccountName'] ?? 'Tài khoản 1',
        'toAccountName': t['toAccountName'] ?? 'Tài khoản 2',
        'fromBalance': t['fromBalance'] ?? 0,
        'toBalance': t['toBalance'] ?? 0,
        'amount': amount,
        'date': t['date'],
        'note': t['note'] ?? '',
        'isTransfer': true,
        'categoryName': 'Chuyển khoản',
        'categoryColor': 0xFF42A5F5,
        'categoryIconData': Icons.swap_horiz,
      });
    }

    // Sắp xếp giảm dần theo ngày
    result.sort((a, b) {
      final dateA = DateTime.tryParse(a['date'] ?? '') ?? DateTime.now();
      final dateB = DateTime.tryParse(b['date'] ?? '') ?? DateTime.now();
      return dateB.compareTo(dateA);
    });

    setState(() {
      expenses = result;
      totalExpense = expenseSum;
      totalIncome = incomeSum;
      balance = incomeSum - expenseSum;
    });
  }

  void _openMonthPicker() {
    showDialog(
      context: context,
      builder: (_) => MonthPickerDialog(
        onConfirm: (year, month) {
          setState(() {
            selectedYear = year;
            selectedMonth = month;
          });
          _loadExpenses();
        },
      ),
    );
  }

  IconData _iconFromString(String iconName) {
    switch (iconName) {
      case 'shopping_cart':
        return Icons.shopping_cart;
      case 'fastfood':
        return Icons.fastfood;
      case 'movie':
        return Icons.movie;
      case 'school':
        return Icons.school;
      case 'brush':
        return Icons.brush;
      case 'sports_soccer':
        return Icons.sports_soccer;
      case 'people':
        return Icons.people;
      case 'directions_car':
        return Icons.directions_car;
      case 'payments':
        return Icons.payments;
      case 'trending_up':
        return Icons.trending_up;
      case 'work':
        return Icons.work;
      case 'card_giftcard':
        return Icons.card_giftcard;
      case 'account_balance':
        return Icons.account_balance;
      case 'account_balance_wallet':
        return Icons.account_balance_wallet;
      default:
        return Icons.category;
    }
  }

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat("#,###", "vi_VN");

    return Scaffold(
      body: Column(
        children: [
          HomeHeader(
            month: selectedMonth,
            year: selectedYear,
            onPickMonth: _openMonthPicker,
            onMenu: () {},
            onSearch: () {},
            onCalendar: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CalendarScreen()),
              );
            },
            totalExpense: totalExpense,
            totalIncome: totalIncome,
            balance: balance,
          ),
          Expanded(
            child: expenses.isEmpty
                ? const EmptyExpense()
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: expenses.length,
                    itemBuilder: (context, index) {
                      final e = expenses[index];
                      final date =
                          DateTime.tryParse(e['date'] ?? '') ?? DateTime.now();
                      final note = e['note'] ?? '';
                      final isTransfer = e['isTransfer'] ?? false;
                      final isExpense = e['type'] == 0 && !isTransfer;
                      final typeText = isTransfer
                          ? 'Chuyển khoản'
                          : (isExpense ? 'Chi tiêu' : 'Thu nhập');
                      final color = isTransfer
                          ? Colors.blue
                          : (isExpense ? Colors.red : Colors.green);
                      final displayAmount = isTransfer
                          ? '${formatter.format(e['amount'])}₫'
                          : '${isExpense ? '-' : '+'}${formatter.format(e['amount'])}₫';

                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        child: ListTile(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    ExpenseDetailScreen(expense: e),
                              ),
                            );
                          },
                          leading: CircleAvatar(
                            radius: 22,
                            backgroundColor:
                                Color(e['categoryColor']).withOpacity(0.2),
                            child: Icon(
                              e['categoryIconData'],
                              color: Color(e['categoryColor']),
                              size: 20,
                            ),
                          ),
                          title: Text(
                            isTransfer
                                ? '${e['fromAccountName']} → ${e['toAccountName']}'
                                : '${e['categoryName']} - $typeText',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: color,
                            ),
                          ),
                          subtitle: Text(
                            '$note\n${DateFormat('dd/MM/yyyy').format(date)}',
                            style: const TextStyle(fontSize: 12),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  displayAmount,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: color,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              IconButton(
                                icon: const Icon(Icons.edit,
                                    size: 18, color: Colors.orange),
                                onPressed: () async {
                                  final reload = await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => isTransfer
                                          ? EditTransferScreen(transfer: e)
                                          : EditExpenseScreen(expense: e),
                                    ),
                                  );
                                  if (reload == true) _loadExpenses();
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete,
                                    size: 18, color: Colors.red),
                                onPressed: () async {
                                  final confirm = await showDialog<bool>(
                                    context: context,
                                    builder: (_) => AlertDialog(
                                      title: const Text('Xác nhận'),
                                      content: Text(
                                        'Bạn có chắc muốn xóa ${isTransfer ? 'chuyển khoản' : 'giao dịch'} này?',
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(context, false),
                                          child: const Text('Hủy'),
                                        ),
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(context, true),
                                          child: const Text('Xóa'),
                                        ),
                                      ],
                                    ),
                                  );
                                  if (confirm == true) {
                                    if (isTransfer) {
                                      await AppDatabase()
                                          .deleteTransfer(e['id']);
                                    } else {
                                      await AppDatabase()
                                          .deleteExpense(e['id']);
                                    }
                                    _loadExpenses();
                                  }
                                },
                              ),
                            ],
                          ),
                          isThreeLine: true,
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
