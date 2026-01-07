import 'package:flutter/material.dart';
import '../../database/app_database.dart';
import 'category_setting_screen.dart';
import 'add_amount_screen.dart';
import 'transfer_popup.dart';
import 'add_amount_popup.dart';

class AddScreen extends StatefulWidget {
  const AddScreen({super.key});

  @override
  State<AddScreen> createState() => _AddScreenState();
}

class _AddScreenState extends State<AddScreen> {
  int selectedType = 0; 
  List<Map<String, dynamic>> categories = [];

  Map<String, dynamic>? fromAccountData;
  Map<String, dynamic>? toAccountData;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  /// ===== LOAD CATEGORIES =====
  Future<void> _loadCategories() async {
    if (selectedType == 2) {
      setState(() => categories = []);
      return;
    }

    final data = await AppDatabase().getCategories(selectedType);

    if (data.isEmpty) {
      for (final cat in _defaultCategories(selectedType)) {
        await AppDatabase().insertCategory(
          cat['name'],
          selectedType,
          icon: cat['icon'],
          color: cat['color'],
        );
      }
    }

    final allData = await AppDatabase().getCategories(selectedType);

    setState(() {
      categories = allData.map((e) => {
            'id': e['id'],
            'name': e['name'],
            'icon': e['icon'],
            'color': e['color'],
          }).toList();

      categories.add({
        'id': -1,
        'name': 'Thêm',
        'icon': 'add',
        'color': 0xFFE0E0E0,
      });
    });
  }

  List<Map<String, dynamic>> _defaultCategories(int type) {
    if (type == 0) {
      return [
        {
          'name': 'Mua sắm',
          'icon': Icons.shopping_cart.codePoint.toString(),
          'color': 0xFFE57373
        },
        {
          'name': 'Đồ ăn',
          'icon': Icons.fastfood.codePoint.toString(),
          'color': 0xFFFFB74D
        },
      ];
    } else {
      return [
        {
          'name': 'Lương',
          'icon': Icons.payments.codePoint.toString(),
          'color': 0xFF4CAF50
        },
      ];
    }
  }

  IconData _iconFromString(String s) {
    final code = int.tryParse(s);
    if (code != null) return IconData(code, fontFamily: 'MaterialIcons');
    if (s == 'add') return Icons.add;
    return Icons.category;
  }

  void _onTypeSelected(int type) {
    setState(() => selectedType = type);
    _loadCategories();
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  /// ===== CHỌN TÀI KHOẢN CHO CHUYỂN KHOẢN =====
  Future<void> _selectAccount(bool isFrom) async {
    final acc = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => const TransferPopup(),
    );

    if (acc == null) return;

    if (isFrom && toAccountData != null && acc['id'] == toAccountData!['id']) {
      _showError('Không thể chọn cùng tài khoản');
      return;
    }
    if (!isFrom && fromAccountData != null && acc['id'] == fromAccountData!['id']) {
      _showError('Không thể chọn cùng tài khoản');
      return;
    }

    setState(() {
      if (isFrom) {
        fromAccountData = acc;
      } else {
        toAccountData = acc;
      }
    });

    if (fromAccountData != null && toAccountData != null) {
      _openTransferAmountPopup();
    }
  }

  /// ===== POPUP CHUYỂN KHOẢN =====
  Future<void> _openTransferAmountPopup() async {
    final amount = await showDialog<double>(
      context: context,
      builder: (_) => AddAmountPopup(initialValue: 0),
    );

    if (amount == null || amount <= 0) return;

    if (amount > (fromAccountData!['balance'] as num)) {
      _showError('Số dư không đủ');
      return;
    }

    final newFromBalance = (fromAccountData!['balance'] as num) - amount;
    final newToBalance = (toAccountData!['balance'] as num) + amount;

    await AppDatabase().updateAccount(
      id: fromAccountData!['id'],
      balance: newFromBalance.toDouble(),
    );

    await AppDatabase().updateAccount(
      id: toAccountData!['id'],
      balance: newToBalance.toDouble(),
    );

    await AppDatabase().insertTransfer(
      fromAccountId: fromAccountData!['id'],
      toAccountId: toAccountData!['id'],
      amount: amount.toDouble(),
      date: DateTime.now(),
      note: '',
    );

    final updatedFrom = await AppDatabase().getAccountById(fromAccountData!['id']);
    final updatedTo = await AppDatabase().getAccountById(toAccountData!['id']);
    setState(() {
      fromAccountData = updatedFrom;
      toAccountData = updatedTo;
    });

    _showError('Chuyển khoản thành công!');
  }

  /// ===== VIEW CHUYỂN KHOẢN =====
  Widget _transferView() {
    return Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _accountButton(
            fromAccountData != null
                ? '${fromAccountData!['name']} → ${(fromAccountData!['balance'] as num).toStringAsFixed(0)} ${fromAccountData!['currency']}'
                : 'Lựa chọn',
            () => _selectAccount(true),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Icon(Icons.arrow_forward),
          ),
          _accountButton(
            toAccountData != null
                ? '${toAccountData!['name']} → ${(toAccountData!['balance'] as num).toStringAsFixed(0)} ${toAccountData!['currency']}'
                : 'Lựa chọn',
            () => _selectAccount(false),
          ),
        ],
      ),
    );
  }

  /// ===== BUTTONS =====
  Widget _accountButton(String text, VoidCallback onTap) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 32),
      ),
      onPressed: onTap,
      child: Text(text),
    );
  }

  Widget _typeButton(String text, int type) {
    final selected = selectedType == type;
    return GestureDetector(
      onTap: () => _onTypeSelected(type),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        decoration: BoxDecoration(
          color: selected ? Colors.teal : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: selected ? Colors.white : Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  /// ===== BUILD MAIN =====
  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final count = (width ~/ 90).clamp(3, 6);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Thêm', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: const Color(0xFF2EC4B6),
      ),
      body: Column(
        children: [
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _typeButton('Chi tiêu', 0),
              const SizedBox(width: 10),
              _typeButton('Thu nhập', 1),
              const SizedBox(width: 10),
              _typeButton('Chuyển khoản', 2),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: selectedType == 2
                ? _transferView()
                : GridView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: categories.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: count,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 0.85,
                    ),
                    itemBuilder: (_, i) {
                      final c = categories[i];
                      return GestureDetector(
                        onTap: () async {
                          if (c['id'] == -1) {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) =>
                                      CategorySettingScreen(type: selectedType)),
                            );
                            _loadCategories();
                          } else {
                            final amount = await showDialog<double>(
                              context: context,
                              builder: (_) => AddAmountScreen(
                                categoryId: c['id'],       
                                categoryName: c['name'],   
                                type: selectedType,         
                              ),
                            );

                            if (amount != null && amount > 0) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Đã thêm giao dịch')),
                              );
                              _loadCategories();
                            }
                          }
                        },
                        child: Column(
                          children: [
                            CircleAvatar(
                              radius: 26,
                              backgroundColor: Color(c['color']).withOpacity(0.2),
                              child: Icon(
                                _iconFromString(c['icon']),
                                color: Color(c['color']),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              c['name'],
                              style: const TextStyle(fontSize: 12),
                            ),
                          ],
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
