import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../database/app_database.dart';

class AddAccountScreen extends StatefulWidget {
  const AddAccountScreen({super.key});

  @override
  State<AddAccountScreen> createState() => _AddAccountScreenState();
}

class _AddAccountScreenState extends State<AddAccountScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController balanceController =
      TextEditingController(text: '0');

  String currency = 'VND (₫)';
  String type = 'Mặc định';

  final NumberFormat formatter = NumberFormat("#,###", "vi_VN");

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF2EC4B6), 
        leading: const BackButton(color: Colors.black),
        title: const Text(
          'Thêm tài khoản',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.check, color: Colors.black),
            onPressed: _saveAccount,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _label('Tên tài khoản'),
            _input('Nhập tên tài khoản', controller: nameController),

            _label('Kiểu'),
            _dropdown(
              ['Mặc định', 'Ngân hàng', 'Ví điện tử'],
              (v) => setState(() => type = v!),
              type,
            ),

            _label('Tiền tệ'),
            _dropdown(
              ['VND (₫)', 'USD (\$)'],
              (v) => setState(() => currency = v!),
              currency,
            ),

            _label('Số tiền'),
            _amountInput(),

            _label('Biểu tượng'),
            _iconGrid(),

            _label('Ghi chú'),
            _input(''),
          ],
        ),
      ),
    );
  }

  /// ================= SAVE ACCOUNT =================
  Future<void> _saveAccount() async {
    final name = nameController.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng nhập tên tài khoản'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    final balance = double.tryParse(balanceController.text.replaceAll('.', '')) ?? 0;

    await AppDatabase().insertAccount(
      name: name,
      balance: balance,
      currency: currency.split(' ').first,
    );

    Navigator.pop(context, true);
  }

  /// ================= UI HELPERS =================
  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(top: 12, bottom: 6),
        child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold)),
      );

  Widget _input(
    String hint, {
    TextEditingController? controller,
    TextInputType? keyboard,
    bool readOnly = false,
    VoidCallback? onTap,
  }) =>
      TextField(
        controller: controller,
        keyboardType: keyboard,
        readOnly: readOnly,
        onTap: onTap,
        decoration: InputDecoration(
          hintText: hint,
          filled: true,
          fillColor: Colors.grey.shade100,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );

  Widget _dropdown(
    List<String> items,
    ValueChanged<String?> onChanged,
    String value,
  ) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(8),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: value,
            items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
            onChanged: onChanged,
          ),
        ),
      );

  /// ================= AMOUNT INPUT =================
  Widget _amountInput() => _input(
        '0',
        controller: balanceController,
        readOnly: true,
        onTap: _openAmountDialog,
      );

  Future<void> _openAmountDialog() async {
    final result = await showDialog<double>(
      context: context,
      builder: (_) => _AmountDialog(
        initialValue: double.tryParse(balanceController.text.replaceAll('.', '')) ?? 0,
      ),
    );

    if (result != null) {
      setState(() {
        balanceController.text = formatter.format(result);
      });
    }
  }

  /// ================= ICON GRID =================
  Widget _iconGrid() => GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 4,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        children: List.generate(
          12,
          (i) => Container(
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.account_balance_wallet),
          ),
        ),
      );
}

/// ================= POPUP BẢNG TÍNH =================
class _AmountDialog extends StatefulWidget {
  final double initialValue;
  const _AmountDialog({required this.initialValue});

  @override
  State<_AmountDialog> createState() => _AmountDialogState();
}

class _AmountDialogState extends State<_AmountDialog> {
  double value = 0;
  String display = '0';
  final NumberFormat formatter = NumberFormat("#,###", "vi_VN");

  @override
  void initState() {
    super.initState();
    value = widget.initialValue;
    display = formatter.format(value);
  }

  void _press(String v) {
    setState(() {
      switch (v) {
        case '⌫':
          value = value / 10;
          break;
        case '✓':
          Navigator.pop(context, value);
          return;
        default:
          int digit = int.tryParse(v.replaceAll('.', '')) ?? 0;
          value = value * 10 + digit;
      }
      display = formatter.format(value);
    });
  }

  @override
  Widget build(BuildContext context) {
    final buttons = [
      '1','2','3','+',
      '4','5','6','-',
      '7','8','9','⌫',
      '000','0','.','✓'
    ];

    return Dialog(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              display,
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: buttons.map((e) => _btn(e)).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _btn(String text) => ElevatedButton(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(60, 50),
          backgroundColor: const Color(0xFF2EC4B6),
          foregroundColor: Colors.black,
        ),
        onPressed: () => _press(text),
        child: Text(text, style: const TextStyle(fontSize: 16)),
      );
}
