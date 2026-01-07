import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../database/app_database.dart';
import '../add/add_amount_popup.dart';

class EditTransferScreen extends StatefulWidget {
  final Map<String, dynamic> transfer;

  const EditTransferScreen({super.key, required this.transfer});

  @override
  State<EditTransferScreen> createState() => _EditTransferScreenState();
}

class _EditTransferScreenState extends State<EditTransferScreen> {
  late double amount;
  late TextEditingController amountController;
  late TextEditingController noteController;
  late DateTime selectedDate;

  // Tài khoản mặc định, không cần chọn
  int? fromAccountId;
  int? toAccountId;
  double fromBalance = 0;
  double toBalance = 0;

  @override
  void initState() {
    super.initState();

    // Số tiền và ghi chú
    amount = (widget.transfer['amount'] as num?)?.toDouble() ?? 0;
    amountController = TextEditingController(text: _formatNumber(amount));
    noteController = TextEditingController(text: widget.transfer['note'] ?? '');

    // Ngày
    final dateRaw = widget.transfer['date'];
    if (dateRaw is String) {
      selectedDate = DateTime.tryParse(dateRaw) ?? DateTime.now();
    } else if (dateRaw is DateTime) {
      selectedDate = dateRaw;
    } else {
      selectedDate = DateTime.now();
    }

    // Lấy id tài khoản, nếu null thì để mặc định 0
    fromAccountId = widget.transfer['fromAccountId'] as int? ?? 0;
    toAccountId = widget.transfer['toAccountId'] as int? ?? 0;

    // Load số dư tài khoản (bất đồng bộ)
    _loadBalances();
  }

  Future<void> _loadBalances() async {
    if (fromAccountId != null && fromAccountId! > 0) {
      final fromAcc = await AppDatabase().getAccountById(fromAccountId!);
      if (fromAcc != null) {
        fromBalance = (fromAcc['balance'] as num?)?.toDouble() ?? 0;
      }
    }
    if (toAccountId != null && toAccountId! > 0) {
      final toAcc = await AppDatabase().getAccountById(toAccountId!);
      if (toAcc != null) {
        toBalance = (toAcc['balance'] as num?)?.toDouble() ?? 0;
      }
    }
    setState(() {});
  }

  @override
  void dispose() {
    amountController.dispose();
    noteController.dispose();
    super.dispose();
  }

  String _formatNumber(double value) {
    final formatter = NumberFormat('#,###');
    return formatter.format(value.toInt());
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
        amountController.text = _formatNumber(amount);
      });
    }
  }

  Future<void> _saveTransfer() async {
    final parsedAmount =
        double.tryParse(amountController.text.replaceAll(',', '')) ?? 0;

    if (parsedAmount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Số tiền phải lớn hơn 0')),
      );
      return;
    }

    // Nếu không có ID tài khoản thì vẫn dùng 0, không báo lỗi
    final fromId = fromAccountId ?? 0;
    final toId = toAccountId ?? 0;

    await AppDatabase().updateTransfer(
      id: widget.transfer['id'] as int,
      fromAccountId: fromId,
      toAccountId: toId,
      amount: parsedAmount,
      date: selectedDate,
      note: noteController.text.trim(),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Lưu thay đổi thành công')),
    );

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    const emerald = Color(0xFF2EC4B6);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Sửa',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        backgroundColor: emerald,
        centerTitle: true,
        actions: [
          IconButton(icon: const Icon(Icons.check), onPressed: _saveTransfer),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Hiển thị tài khoản 1 → tài khoản 2
            Row(
              children: [
                Expanded(
                  child: _accountBox('Tài khoản 1', fromBalance,
                      transferAmount: amount),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Icon(Icons.arrow_forward),
                ),
                Expanded(
                  child: _accountBox('Tài khoản 2', toBalance,
                      transferAmount: amount),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Số tiền
            TextFormField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                labelText: 'Số tiền',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.calculate),
                  onPressed: _openCalculator,
                ),
              ),
              onChanged: (v) {
                final val = double.tryParse(v.replaceAll(',', '')) ?? 0;
                setState(() {
                  amount = val;
                  amountController.text = _formatNumber(amount);
                  amountController.selection = TextSelection.fromPosition(
                    TextPosition(offset: amountController.text.length),
                  );
                });
              },
            ),
            const SizedBox(height: 16),

            // Ngày
            Row(
              children: [
                const Text('Ngày:', style: TextStyle(fontSize: 16)),
                const SizedBox(width: 16),
                TextButton(
                  onPressed: _pickDate,
                  child: Text(
                    DateFormat('dd/MM/yyyy').format(selectedDate),
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Ghi chú
            TextFormField(
              controller: noteController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Ghi chú',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _accountBox(String name, double balance, {double? transferAmount}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(
            _formatNumber(balance),
            style: const TextStyle(color: Colors.grey),
          ),
          if (transferAmount != null && transferAmount > 0)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                _formatNumber(transferAmount),
                style: const TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
