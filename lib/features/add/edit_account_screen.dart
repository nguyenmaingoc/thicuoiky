import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../database/app_database.dart';

class EditAccountScreen extends StatefulWidget {
  final Map<String, dynamic> account;

  const EditAccountScreen({super.key, required this.account});

  @override
  State<EditAccountScreen> createState() => _EditAccountScreenState();
}

class _EditAccountScreenState extends State<EditAccountScreen> {
  late TextEditingController _nameController;
  late TextEditingController _balanceController;
  late TextEditingController _currencyController;

  final NumberFormat formatter = NumberFormat("#,###", "vi_VN");
  static const emerald = Color(0xFF2EC4B6);

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.account['name']);
    final balance = widget.account['balance'] as num;
    _balanceController = TextEditingController(text: formatter.format(balance));
    _currencyController = TextEditingController(text: widget.account['currency']);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _balanceController.dispose();
    _currencyController.dispose();
    super.dispose();
  }

  /// ================= SAVE ACCOUNT =================
  Future<void> _saveAccount() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng nhập tên tài khoản')),
      );
      return;
    }

    // Xoá dấu phân cách để convert về double
    final balance =
        double.tryParse(_balanceController.text.replaceAll('.', '')) ?? 0;
    final currency = _currencyController.text.trim().isEmpty
        ? 'VND'
        : _currencyController.text.trim();

    await AppDatabase().updateAccount(
      id: widget.account['id'],
      name: name,
      balance: balance,
      currency: currency,
    );

    Navigator.pop(context, true); // reload danh sách tài khoản
  }

  /// ================= OPEN AMOUNT POPUP =================
  Future<void> _openAmountDialog() async {
    final initialValue =
        double.tryParse(_balanceController.text.replaceAll('.', '')) ?? 0;

    final result = await showDialog<double>(
      context: context,
      builder: (_) => _AmountDialog(initialValue: initialValue),
    );

    if (result != null) {
      setState(() {
        _balanceController.text = formatter.format(result);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: emerald,
        iconTheme: const IconThemeData(color: Colors.black),
        centerTitle: true,
        title: const Text(
          'Sửa tài khoản',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Biểu tượng mặc định
            CircleAvatar(
              radius: 36,
              backgroundColor: emerald.withOpacity(0.2),
              child:
                  const Icon(Icons.account_balance_wallet, size: 36, color: emerald),
            ),
            const SizedBox(height: 16),

            // Tên tài khoản
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Tên tài khoản',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            // Số dư (bảng tính popup)
            TextField(
              controller: _balanceController,
              readOnly: true,
              decoration: const InputDecoration(
                labelText: 'Số dư',
                border: OutlineInputBorder(),
              ),
              onTap: _openAmountDialog,
            ),
            const SizedBox(height: 16),

            // Loại tiền
            TextField(
              controller: _currencyController,
              decoration: const InputDecoration(
                labelText: 'Loại tiền',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),

            // Nút lưu
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                      foregroundColor: Colors.black,
                      minimumSize: const Size(350, 40),
                      padding:
                          const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
              onPressed: _saveAccount,
              child: const Text('Lưu'),
            ),
          ],
        ),
      ),
    );
  }
}

/// ================= SIMPLE CALCULATOR DIALOG =================
class _AmountDialog extends StatefulWidget {
  final double initialValue;
  const _AmountDialog({required this.initialValue});

  @override
  State<_AmountDialog> createState() => _AmountDialogState();
}

class _AmountDialogState extends State<_AmountDialog> {
  late double value;

  @override
  void initState() {
    super.initState();
    value = widget.initialValue;
  }

  void _add(String v) {
    setState(() {
      final current = (value * 100).round(); // xử lý phần thập phân
      if (v == '0' && current == 0) return;
      value = double.parse(((current * 10 + int.parse(v)) / 100).toString());
    });
  }

  void _backspace() {
    setState(() {
      final current = (value * 100).round();
      final newValue = current ~/ 10;
      value = newValue / 100;
    });
  }

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat("#,###", "vi_VN");

    final buttons = [
      '1', '2', '3', '+',
      '4', '5', '6', '-',
      '7', '8', '9', '⌫',
      '000', '0', '.', '✓'
    ];

    return Dialog(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              formatter.format(value),
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: buttons.map((b) {
                return ElevatedButton(
                  onPressed: () {
                    if (b == '⌫') {
                      _backspace();
                    } else if (b == '✓') {
                      Navigator.pop(context, value);
                    } else if (b == '+') {
                      setState(() => value += 1000); // ví dụ thêm 1000
                    } else if (b == '-') {
                      setState(() => value -= 1000);
                      if (value < 0) value = 0;
                    } else if (b == '000') {
                      setState(() => value *= 1000);
                    } else if (b == '.') {
                      // không hỗ trợ phần thập phân
                    } else {
                      _add(b);
                    }
                  },
                  child: Text(b),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.black,
                    minimumSize: const Size(350, 40),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
