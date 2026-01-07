import 'package:flutter/material.dart';
import 'month_picker_dialog.dart';
import 'day_detail_screen.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  int selectedMonth = DateTime.now().month;
  int selectedYear = DateTime.now().year;

  void _openMonthPicker() {
    showDialog(
      context: context,
      builder: (_) => MonthPickerDialog(
        onConfirm: (year, month) {
          setState(() {
            selectedYear = year;
            selectedMonth = month;
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final firstDay =
        DateTime(selectedYear, selectedMonth, 1);
    final daysInMonth =
        DateUtils.getDaysInMonth(selectedYear, selectedMonth);
    final startWeekday = firstDay.weekday;
    final totalCells = (startWeekday - 1) + daysInMonth;

    return Scaffold(
      body: Column(
        children: [
          ///HEADER///
          Container(
            padding: const EdgeInsets.fromLTRB(8, 40, 16, 16),
            color: const Color(0xFF2EC4B6),
            child: Row(
              children: [
                ///BACK///
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  color: Colors.black,
                  onPressed: () => Navigator.pop(context),
                ),

                /// TITLE + COMBOBOX///
                Expanded(
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      const Text(
                        'Lịch',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: GestureDetector(
                          onTap: _openMonthPicker,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Tháng $selectedMonth / $selectedYear',
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: Colors.black,
                                ),
                              ),
                              const Icon(
                                Icons.arrow_drop_down,
                                color: Colors.black,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          ///THỨ///
          Container(
            height: 48,
            child: Row(
              children: const [
                _Weekday('T2'),
                _Weekday('T3'),
                _Weekday('T4'),
                _Weekday('T5'),
                _Weekday('T6'),
                _Weekday('T7'),
                _Weekday('CN'),
              ],
            ),
          ),

          const Divider(height: 1),

          /// NGÀY///
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: totalCells,
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
              ),
              itemBuilder: (context, index) {
                if (index < startWeekday - 1) {
                  return const SizedBox();
                }

                final day = index - (startWeekday - 2);
                final date = DateTime(
                  selectedYear,
                  selectedMonth,
                  day,
                );

                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            DayDetailScreen(date: date),
                      ),
                    );
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      day.toString(),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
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

class _Weekday extends StatelessWidget {
  final String text;
  const _Weekday(this.text);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Center(
        child: Text(
          text,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
