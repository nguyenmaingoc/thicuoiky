import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../database/app_database.dart';
import '../add/add_amount_popup.dart'; // dùng bảng tính giống trang transfer

class EditExpenseScreen extends StatefulWidget {
  final Map<String, dynamic> expense;

  const EditExpenseScreen({super.key, required this.expense});

  @override
  State<EditExpenseScreen> createState() => _EditExpenseScreenState();
}

class _EditExpenseScreenState extends State<EditExpenseScreen> {
  late TextEditingController noteController;
  late TextEditingController amountController;
  late DateTime selectedDate;

  final formatter = NumberFormat("#,###", "vi_VN");
  double amount = 0;

  @override
  void initState() {
    super.initState();
    noteController = TextEditingController(text: widget.expense['note'] ?? '');
    amount = (widget.expense['amount'] as num?)?.toDouble() ?? 0;
    amountController =
        TextEditingController(text: formatter.format(amount));
    selectedDate = DateTime.parse(widget.expense['date']);
  }

  @override
  void dispose() {
    noteController.dispose();
    amountController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => selectedDate = picked);
  }

  Future<void> _openCalculator() async {
    final result = await showDialog<double>(
      context: context,
      builder: (_) => AddAmountPopup(initialValue: amount),
    );

    if (result != null) {
      setState(() {
        amount = result;
        amountController.text = formatter.format(amount);
      });
    }
  }

  Future<void> _saveExpense() async {
    final note = noteController.text.trim();
    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Số tiền phải lớn hơn 0')),
      );
      return;
    }

    // Nếu account null thì chuyển sang rỗng
    final account = widget.expense['account'] ?? '';

    await AppDatabase().updateExpense(
      id: widget.expense['id'],
      amount: amount,
      date: selectedDate,
      note: note,
      account: account,
      type: widget.expense['type'],
    );

    Navigator.pop(context, true);
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Sửa Chi Tiêu',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        backgroundColor: const Color(0xFF2EC4B6),
        centerTitle: true,
        leading: const BackButton(color: Colors.black),
        actions: [
          IconButton(
            icon: const Icon(Icons.check, color: Colors.black),
            onPressed: _saveExpense,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _label('Số tiền'),
            _amountInput(),
            _label('Ngày'),
            _datePicker(),
            _label('Ghi chú'),
            _textInput('Nhập ghi chú', controller: noteController),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(top: 12, bottom: 6),
        child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold)),
      );

  Widget _textInput(String hint, {TextEditingController? controller}) => TextField(
        controller: controller,
        decoration: InputDecoration(
          hintText: hint,
          filled: true,
          fillColor: Colors.grey.shade100,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );

  Widget _datePicker() => InkWell(
        onTap: _pickDate,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade400),
          ),
          child: Text(
            DateFormat('dd/MM/yyyy').format(selectedDate),
            style: const TextStyle(fontSize: 16),
          ),
        ),
      );

  Widget _amountInput() => InkWell(
        onTap: _openCalculator,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade400),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  formatter.format(amount),
                  style: const TextStyle(fontSize: 18),
                ),
              ),
              IconButton(
                onPressed: _openCalculator,
                icon: const Icon(Icons.calculate),
              ),
            ],
          ),
        ),
      );
}
