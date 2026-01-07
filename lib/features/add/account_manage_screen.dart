import 'package:flutter/material.dart';
import '../../database/app_database.dart';
import 'add_account_screen.dart';
import 'edit_account_screen.dart';

class AccountManageScreen extends StatefulWidget {
  const AccountManageScreen({super.key});

  @override
  State<AccountManageScreen> createState() => _AccountManageScreenState();
}

class _AccountManageScreenState extends State<AccountManageScreen> {
  List<Map<String, dynamic>> accounts = [];
  bool isLoading = true; 

  @override
  void initState() {
    super.initState();
    _loadAccounts();
  }

  Future<void> _loadAccounts() async {
    setState(() {
      isLoading = true;
    });

    try {
      final data = await AppDatabase().getAccounts();
      print('Accounts loaded: $data'); 
      setState(() {
        accounts = data;
      });
    } catch (e) {
      print('Error loading accounts: $e');
      setState(() {
        accounts = [];
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _deleteAccount(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Xác nhận'),
        content: const Text('Bạn có chắc muốn xóa tài khoản này?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Hủy')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Xóa')),
        ],
      ),
    );

    if (confirm == true) {
      await AppDatabase().deleteAccount(id);
      _loadAccounts();
    }
  }

  @override
  Widget build(BuildContext context) {
    const emerald = Color(0xFF2EC4B6);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: emerald,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Quản lý tài khoản',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: accounts.isEmpty
                      ? const Center(
                          child: Text(
                            'Chưa có tài khoản',
                            style: TextStyle(color: Colors.grey),
                          ),
                        )
                      : ListView.builder(
                          itemCount: accounts.length,
                          itemBuilder: (_, i) {
                            final acc = accounts[i];
                            final name = acc['name'] ?? 'Không có tên';
                            final balance =
                                (acc['balance'] as num?)?.toStringAsFixed(0) ??
                                    '0';
                            final currency = acc['currency'] ?? '';
                            return Card(
                              margin: const EdgeInsets.symmetric(
                                  vertical: 4, horizontal: 8),
                              child: ListTile(
                                title: Text(name,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold)),
                                subtitle: Text('Số dư: $balance $currency'),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit,
                                          color: Colors.orange),
                                      onPressed: () async {
                                        await Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                EditAccountScreen(
                                                    account: acc),
                                          ),
                                        );
                                        _loadAccounts(); 
                                      },
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete,
                                          color: Colors.red),
                                      onPressed: () =>
                                          _deleteAccount(acc['id']),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                      foregroundColor: Colors.black,
                      minimumSize: const Size(350, 40),
                      padding:
                          const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AddAccountScreen(),
                        ),
                      );
                      _loadAccounts(); 
                    },
                    child: const Text('+ Thêm'),
                  ),
                ),
              ],
            ),
    );
  }
}
