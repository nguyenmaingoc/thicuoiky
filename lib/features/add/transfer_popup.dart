import 'package:flutter/material.dart';
import '../../database/app_database.dart';
import 'account_manage_screen.dart';

class TransferPopup extends StatefulWidget {
  const TransferPopup({super.key});

  @override
  State<TransferPopup> createState() => _TransferPopupState();
}

class _TransferPopupState extends State<TransferPopup> {
  List<Map<String, dynamic>> accounts = [];

  @override
  void initState() {
    super.initState();
    _loadAccounts();
  }

  Future<void> _loadAccounts() async {
    final data = await AppDatabase().getAccounts();
    setState(() => accounts = data);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      child: SizedBox(
        width: 340,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            /// ===== HEADER =====
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Expanded(
                    child: Text(
                      'Tài khoản',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.settings),
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AccountManageScreen(),
                        ),
                      );
                      _loadAccounts(); 
                    },
                  ),
                ],
              ),
            ),
            const Divider(height: 1),

            /// ===== CONTENT =====
            accounts.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'Chưa có dữ liệu',
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    itemCount: accounts.length,
                    itemBuilder: (_, i) {
                      final acc = accounts[i];
                      return ListTile(
                        title: Text(acc['name']),
                        subtitle: Text(
                          'Số dư: ${(acc['balance'] as num).toStringAsFixed(0)} ${acc['currency']}',
                        ),
                        onTap: () {
                          Navigator.pop(context, acc); 
                        },
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }
}
