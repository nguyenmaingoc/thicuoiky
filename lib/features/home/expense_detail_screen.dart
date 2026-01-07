import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ExpenseDetailScreen extends StatelessWidget {
  final Map<String, dynamic> expense;

  const ExpenseDetailScreen({
    super.key,
    required this.expense,
  });

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat("#,###", "vi_VN");
    final date = DateTime.parse(expense['date']);

    final typeText = expense['type'] == 0
        ? 'Chi tiêu'
        : expense['type'] == 1
            ? 'Thu nhập'
            : 'Chuyển khoản';

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Chi tiết',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF2EC4B6),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ///ICON + TÊN DANH MỤC/TÀI KHOẢN///
            if (expense['type'] != 2) ...[
              Row(
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor:
                        Color(expense['categoryColor']).withOpacity(0.2),
                    child: Icon(
                      expense['categoryIconData'],
                      color: Color(expense['categoryColor']),
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      expense['categoryName'] ?? '',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ] else ...[
              Row(
                children: [
                  const Icon(Icons.compare_arrows, size: 32, color: Colors.teal),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      '${expense['fromAccountName']} → ${expense['toAccountName']}',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 32),

            ///THÔNG TIN CHI TIẾT///
            _detailRow('Kiểu', typeText),
            const SizedBox(height: 16),

            _detailRow(
              'Số tiền',
              '${formatter.format(expense['amount'])}₫',
              valueStyle: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            if (expense['type'] == 2) ...[
              const SizedBox(height: 16),
              _detailRow('Từ TK', expense['fromAccountName']),
              const SizedBox(height: 16),
              _detailRow('Đến TK', expense['toAccountName']),
            ],

            const SizedBox(height: 16),
            _detailRow(
              'Ngày',
              DateFormat('dd/MM/yyyy').format(date),
            ),

            if (expense['note'] != null &&
                expense['note'].toString().isNotEmpty) ...[
              const SizedBox(height: 16),
              _detailRow('Ghi chú', expense['note']),
            ],
          ],
        ),
      ),
    );
  }

  Widget _detailRow(
    String label,
    String value, {
    TextStyle? valueStyle,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 90,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 15,
              color: Colors.grey,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: valueStyle ??
                const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
          ),
        ),
      ],
    );
  }
}
