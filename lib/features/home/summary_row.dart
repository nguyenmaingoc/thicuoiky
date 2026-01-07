import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class SummaryRow extends StatelessWidget {
  final double totalExpense;
  final double totalIncome;
  final double balance;

  const SummaryRow({
    super.key,
    required this.totalExpense,
    required this.totalIncome,
    required this.balance,
  });

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat("#,###", "vi_VN");

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _SummaryItem(title: 'Chi tiêu', value: totalExpense),
        _SummaryItem(title: 'Thu nhập', value: totalIncome),
        _SummaryItem(title: 'Số dư', value: balance),
      ],
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final String title;
  final double value;

  const _SummaryItem({
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat("#,###", "vi_VN");

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          title,
          style: const TextStyle(color: Colors.black, fontSize: 16),
        ),
        const SizedBox(height: 4),
        Text(
          '${formatter.format(value)}₫',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: Colors.black,
          ),
        ),
      ],
    );
  }
}