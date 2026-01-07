import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../database/app_database.dart';

class DayDetailScreen extends StatefulWidget {
  final DateTime date;

  const DayDetailScreen({
    super.key,
    required this.date,
  });

  @override
  State<DayDetailScreen> createState() => _DayDetailScreenState();
}

class _DayDetailScreenState extends State<DayDetailScreen> {
  List<Map<String, dynamic>> entries = [];

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  Future<void> _loadEntries() async {
    final rows = await AppDatabase().getEntriesByDate(widget.date);

    final List<Map<String, dynamic>> result = [];

    for (final e in rows) {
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
        'type': e['type'], 
        'amount': e['amount'],
        'note': e['note'],
        'categoryName': e['categoryName'] ?? 'Không tên',
        'categoryColor': colorValue,
        'categoryIconData': iconData,
        'account': e['account'],
        'categoryId': e['categoryId'],
        'fromAccount': e['fromAccount'],
        'toAccount': e['toAccount'],
        'date': e['date'] ?? widget.date.toIso8601String(),
      });
    }

    result.sort((a, b) => (b['date'] ?? '').compareTo(a['date'] ?? ''));

    setState(() {
      entries = result;
    });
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
      appBar: AppBar(
        backgroundColor: const Color(0xFF2EC4B6),
        foregroundColor: Colors.black,
        title: Text(
          'Ngày ${widget.date.day}/${widget.date.month}/${widget.date.year}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: entries.isEmpty
          ? const Center(
              child: Text(
                'Không có dữ liệu',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: entries.length,
              itemBuilder: (context, index) {
                final e = entries[index];

                final bool isTransfer = e['type'] == 2;
                final bool isExpense = e['type'] == 0;
                final Color color = isTransfer
                    ? Colors.blue
                    : (isExpense ? Colors.red : Colors.green);

                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  child: ListTile(
                    leading: CircleAvatar(
                      radius: 22,
                      backgroundColor: Color(e['categoryColor']).withOpacity(0.2),
                      child: Icon(
                        isTransfer ? Icons.compare_arrows : e['categoryIconData'],
                        color: Color(e['categoryColor']),
                        size: 20,
                      ),
                    ),
                    title: Text(
                      isTransfer
                          ? '${e['fromAccount']} → ${e['toAccount']}'
                          : '${e['categoryName']} - ${isExpense ? 'Chi tiêu' : 'Thu nhập'}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if ((e['note'] ?? '').toString().isNotEmpty)
                          Text(
                            e['note'],
                            style: const TextStyle(fontSize: 12),
                          ),
                        if (isTransfer)
                          Text(
                            '${formatter.format(e['amount'])}₫ → ${formatter.format(e['amount'])}₫',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                      ],
                    ),
                    trailing: Text(
                      isTransfer
                          ? ''
                          : isExpense
                              ? '-${formatter.format(e['amount'])}₫'
                              : '+${formatter.format(e['amount'])}₫',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: color,
                        fontSize: 16,
                      ),
                    ),
                    isThreeLine: true,
                  ),
                );
              },
            ),
    );
  }
}
