import 'package:flutter/material.dart';

class MonthPickerDialog extends StatefulWidget {
  final Function(int year, int month) onConfirm;

  const MonthPickerDialog({
    super.key,
    required this.onConfirm,
  });

  @override
  State<MonthPickerDialog> createState() =>
      _MonthPickerDialogState();
}

class _MonthPickerDialogState extends State<MonthPickerDialog> {
  int selectedYear = DateTime.now().year;
  int selectedMonth = DateTime.now().month;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          /// HEADER///
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            decoration: const BoxDecoration(
              color: Color(0xFF2EC4B6),
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                /// NĂM///
                DropdownButton<int>(
                  value: selectedYear,
                  underline: const SizedBox(),
                  dropdownColor: Colors.white,
                  items: List.generate(10, (index) {
                    final year =
                        DateTime.now().year - 5 + index;
                    return DropdownMenuItem(
                      value: year,
                      child: Text(
                        year.toString(),
                        style: const TextStyle(color: Colors.black),
                      ),
                    );
                  }),
                  onChanged: (value) {
                    setState(() => selectedYear = value!);
                  },
                ),

                const Spacer(),

                /// TIÊU ĐỀ///
                Text(
                  'Chọn tháng / $selectedYear',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),

                const Spacer(),
              ],
            ),
          ),

          const SizedBox(height: 12),

          ///GRID THÁNG///
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: GridView.builder(
              shrinkWrap: true,
              itemCount: 12,
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 2,
              ),
              itemBuilder: (context, index) {
                final month = index + 1;
                final isSelected = month == selectedMonth;

                return GestureDetector(
                  onTap: () {
                    setState(() => selectedMonth = month);
                  },
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF2EC4B6)
                          : Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Thg $month',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color:
                            isSelected ? Colors.black : Colors.black87,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 16),

          /// BUTTONS///
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'Hủy',
                    style: TextStyle(color: Color(0xFF2EC4B6)),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    widget.onConfirm(
                      selectedYear,
                      selectedMonth,
                    );
                    Navigator.pop(context);
                  },
                  child: const Text(
                    'Xác nhận',
                    style: TextStyle(color: Color(0xFF2EC4B6)),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
