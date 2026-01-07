import 'package:flutter/material.dart';
import 'summary_row.dart';

class HomeHeader extends StatelessWidget {
  final int month;
  final int year;
  final VoidCallback onPickMonth;
  final VoidCallback onSearch;
  final VoidCallback onCalendar;
  final VoidCallback onMenu;

  // Các tham số tổng
  final double totalExpense;
  final double totalIncome;
  final double balance;

  const HomeHeader({
    super.key,
    required this.month,
    required this.year,
    required this.onPickMonth,
    required this.onSearch,
    required this.onCalendar,
    required this.onMenu,
    required this.totalExpense,
    required this.totalIncome,
    required this.balance,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF2EC4B6),
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 48,
            child: Stack(
              children: [
                /// MENU///
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    icon: const Icon(Icons.menu),
                    onPressed: onMenu,
                  ),
                ),

                /// TITLE///
                const Align(
                  alignment: Alignment.center,
                  child: Text(
                    'Sổ Thu Chi',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ),

                /// ACTIONS///
                Align(
                  alignment: Alignment.centerRight,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.calendar_today),
                        onPressed: onCalendar,
                        color: Colors.black,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          ///MONTH + SUMMARY///
          Row(
            children: [
              /// THÁNG / NĂM///
              Expanded(
                flex: 2,
                child: GestureDetector(
                  onTap: onPickMonth,
                  child: Row(
                    children: [
                      Text(
                        'Tháng $month / $year',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Colors.black,
                        ),
                      ),
                      const Icon(Icons.arrow_drop_down, color: Colors.black),
                    ],
                  ),
                ),
              ),

              /// SUMMARY///
              Expanded(
                flex: 3,
                child: SummaryRow(
                  totalExpense: totalExpense,
                  totalIncome: totalIncome,
                  balance: balance,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}