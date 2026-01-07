import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../database/app_database.dart';

class AddAmountScreen extends StatefulWidget {
  final int categoryId;
  final String categoryName;
  final int type; 

  const AddAmountScreen({
    super.key,
    required this.categoryId,
    required this.categoryName,
    required this.type,
  });

  @override
  State<AddAmountScreen> createState() => _AddAmountScreenState();
}

class _AddAmountScreenState extends State<AddAmountScreen> {
  String amount = '0';
  final TextEditingController noteController = TextEditingController();
  DateTime selectedDate = DateTime.now();

  // ================= FORMAT =================
  String _clean(String v) => v.replaceAll('.', '').replaceAll(',', '');

  String _format(String v) {
    final n = double.tryParse(v) ?? 0;
    return NumberFormat('#,###', 'vi_VN').format(n);
  }

  // ================= INPUT =================
  void _append(String value) {
    if (value == '.') return; 
    setState(() {
      var clean = _clean(amount);
      if (clean == '0') clean = '';
      clean += value;
      amount = _format(clean);
    });
  }

  void _backspace() {
    setState(() {
      var clean = _clean(amount);
      if (clean.isNotEmpty) {
        clean = clean.substring(0, clean.length - 1);
      }
      if (clean.isEmpty) clean = '0';
      amount = _format(clean);
    });
  }

  void _operate(String _) {
  }

  // ================= DATE =================
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => selectedDate = picked);
  }

  // ================= SAVE =================
  Future<void> _confirm() async {
    final value = double.tryParse(_clean(amount)) ?? 0;
    if (value <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập số tiền hợp lệ')),
      );
      return;
    }

    await AppDatabase().insertExpense(
      amount: value,
      categoryId: widget.categoryId,
      type: widget.type,
      date: selectedDate,
      note: noteController.text,
      account: null,
    );

    Navigator.pop(context, value); 
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    final keys = [
      '1','2','3','+',
      '4','5','6','-',
      '7','8','9','⌫',
      '000','0','.','✓'
    ];

    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      child: SizedBox(
        width: 360,
        height: MediaQuery.of(context).size.height * 0.75,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.red),
                  onPressed: () => Navigator.pop(context, 0.0),
                ),
              ),

              Text(
                widget.categoryName,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),

              Container(
                alignment: Alignment.centerRight,
                child: Text(
                  amount,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 6),

              TextField(
                controller: noteController,
                decoration: const InputDecoration(
                  hintText: 'Ghi chú...',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 6),

              ElevatedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.today, size: 18),
                label: Text(
                  DateFormat('dd/MM/yyyy').format(selectedDate),
                  style: const TextStyle(fontSize: 14),
                ),
              ),
              const SizedBox(height: 6),

              Expanded(
                child: GridView.builder(
                  itemCount: keys.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: 4,
                    crossAxisSpacing: 4,
                    childAspectRatio: 1.6,
                  ),
                  itemBuilder: (_, i) {
                    final k = keys[i];
                    return ElevatedButton(
                      onPressed: () {
                        if (k == '⌫') _backspace();
                        else if (k == '✓') _confirm();
                        else if (k == '+' || k == '-') _operate(k);
                        else _append(k);
                      },
                      child: Text(
                        k,
                        style: const TextStyle(fontSize: 16),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );

  }
}
