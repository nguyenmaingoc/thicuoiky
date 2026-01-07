import 'package:flutter/material.dart';

class EmptyExpense extends StatelessWidget {
  const EmptyExpense({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'Chưa có dữ liệu',
        style: TextStyle(
          fontSize: 16,
          color: Colors.grey,
        ),
      ),
    );
  }
}
