import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../database/app_database.dart';
import '../add/add_account_screen.dart';
import '../add/account_manage_screen.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  // ================== STATE ==================
  String selectedTab = 'Phân tích';

  int monthOffset = 0;
  bool loading = true;

  double totalExpense = 0;
  double totalIncome = 0;

  // ===== NET WORTH STATE=====
  List<Map<String, dynamic>> accounts = [];
  int? selectedAccountId;
  double totalAsset = 0;
  double totalDebt = 0;
  double netWorth = 0;

  static const Color kTeal = Color(0xFF2EC4B6);
  static const Color kGray = Color(0xFFE0E0E0);
  static const Color kBg = Color(0xFFF6FFFD);

  @override
  void initState() {
    super.initState();
    _loadMonthlyData();
    _loadAccounts(); 
  }

  // ================== LOAD MONTHLY ==================
  Future<void> _loadMonthlyData() async {
    setState(() => loading = true);

    final db = await AppDatabase().database;

    final now = DateTime.now();
    final date = DateTime(now.year, now.month + monthOffset, 1);

    final start = DateTime(date.year, date.month, 1);
    final end = DateTime(date.year, date.month + 1, 0, 23, 59, 59);

    final res = await db.rawQuery('''
      SELECT type, SUM(amount) as total
      FROM expenses
      WHERE date(date) BETWEEN ? AND ?
      GROUP BY type
    ''', [
      start.toIso8601String(),
      end.toIso8601String(),
    ]);

    double expense = 0;
    double income = 0;

    for (final r in res) {
      if (r['type'] == 0) {
        expense = (r['total'] as num?)?.toDouble() ?? 0;
      } else if (r['type'] == 1) {
        income = (r['total'] as num?)?.toDouble() ?? 0;
      }
    }

    setState(() {
      totalExpense = expense;
      totalIncome = income;
      loading = false;
    });
  }

  // ================== LOAD ACCOUNTS==================
 Future<void> _loadAccounts() async {
  final db = await AppDatabase().database;
  final res = await db.query('accounts', orderBy: 'id ASC');

  setState(() {
    accounts = res;
    if (res.isNotEmpty) {
      selectedAccountId ??= res.first['id'] as int; 
    }
  });

  _calculateNetWorth();
}

  // ================== CALCULATE NET WORTH (THÊM) ==================
  void _calculateNetWorth() {
    if (selectedAccountId == null || accounts.isEmpty) return;

    final acc =
        accounts.firstWhere((a) => a['id'] == selectedAccountId);

    final balance = (acc['balance'] as num).toDouble();

    setState(() {
      if (balance >= 0) {
        totalAsset = balance;
        totalDebt = 0;
      } else {
        totalAsset = 0;
        totalDebt = balance.abs();
      }
      netWorth = totalAsset - totalDebt;
    });
  }

  String _money(double v) => NumberFormat.currency(
        locale: 'vi_VN',
        symbol: '₫',
      ).format(v);

  // ================== UI ==================
  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final labelDate = DateTime(now.year, now.month + monthOffset, 1);

    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kTeal,
        centerTitle: true,
        title: const Text(
          'Báo cáo',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          // ===== TOP TABS =====
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: ['Phân tích', 'Tài khoản'].map((t) {
                final sel = t == selectedTab;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: GestureDetector(
                    onTap: () => setState(() => selectedTab = t),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: sel ? Colors.teal : Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Text(
                        t,
                        style: TextStyle(
                          color: sel ? Colors.white : Colors.black87,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          // ===== CONTENT =====
          Expanded(
            child: selectedTab == 'Phân tích'
                ? loading
                    ? const Center(child: CircularProgressIndicator())
                    : ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          _monthlyStatisticCard(labelDate),
                          const SizedBox(height: 16),
                          _monthlyBudgetCard(),
                        ],
                      )
                : _accountView(),
          ),
        ],
      ),
    );
  }

  // ================== ACCOUNT VIEW ==================
  Widget _accountView() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _netWorthCard(),
        const SizedBox(height: 12),
        _accountSelector(), // 👈 THÊM
        const SizedBox(height: 16),
        _actionButtons(),
      ],
    );
  }

  // ================== DROPDOWN ACCOUNT==================
  Widget _accountSelector() {
    if (accounts.isEmpty) return const SizedBox();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          isExpanded: true,
          value: selectedAccountId,
          items: accounts.map((a) {
            return DropdownMenuItem<int>(
              value: a['id'],
              child: Text(a['name']),
            );
          }).toList(),
          onChanged: (v) {
            selectedAccountId = v;
            _calculateNetWorth();
          },
        ),
      ),
    );
  }

  // ================= CARD GIÁ TRỊ RÒNG =================
  Widget _netWorthCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kTeal,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Giá trị ròng', style: TextStyle(fontSize: 14)),
                const SizedBox(height: 6),
                _moneyText(netWorth, size: 20),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: _infoColumn('Tài sản', totalAsset)),
                    Expanded(child: _infoColumn('Nợ phải trả', totalDebt)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          const Opacity(
            opacity: 0.25,
            child: Icon(Icons.account_balance_wallet, size: 64),
          ),
        ],
      ),
    );
  }

  // ================= BUTTONS =================
  Widget _actionButtons() {
    return Row(
      children: [
        Expanded(
          child: _actionButton(
            icon: Icons.add,
            title: 'Thêm tài khoản',
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AddAccountScreen(),
                ),
              );
              _loadAccounts(); 
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _actionButton(
            icon: Icons.settings,
            title: 'Quản lý tài khoản',
            onTap: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AccountManageScreen(),
                ),
              );
              _loadAccounts(); 
            },
          ),
        ),
      ],
    );
  }

  Widget _actionButton({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20),
            const SizedBox(width: 6),
            Text(title,
                style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  // ================== COMMON ==================
  Widget _infoColumn(String title, double value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 13)),
        const SizedBox(height: 4),
        _moneyText(value),
      ],
    );
  }

  Widget _moneyText(double value, {double size = 16}) {
    return Text(
      NumberFormat.currency(locale: 'vi_VN', symbol: '₫').format(value),
      style: TextStyle(fontSize: size, fontWeight: FontWeight.bold),
    );
  }

  Widget _monthlyStatisticCard(DateTime date) {
  return _card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _cardTitle('Thống kê hàng tháng'),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _statItem('Chi tiêu', _money(totalExpense))),
            Expanded(child: _statItem('Thu nhập', _money(totalIncome))),
            Expanded(
              child: _statItem(
                'Số dư',
                _money(totalIncome - totalExpense),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left),
              onPressed: () {
                monthOffset--;
                _loadMonthlyData();
              },
            ),
            Text(
              DateFormat('MM/yyyy').format(date),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right),
              onPressed: () {
                monthOffset++;
                _loadMonthlyData();
              },
            ),
          ],
        ),
      ],
    ),
  );
}
    // ================== CARD WRAPPER ==================
  Widget _card({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: child,
    );
  }

  // ================== CARD TITLE ==================
  Widget _cardTitle(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  // ================== STAT ITEM ==================
  Widget _statItem(String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 13),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }


  Widget _monthlyBudgetCard() {
  final double percent = totalIncome == 0
      ? 0.0
      : (totalExpense / totalIncome).clamp(0.0, 1.0);

  return _card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _cardTitle('Ngân sách hàng tháng'),
        const SizedBox(height: 16),
        Row(
          children: [
            SizedBox(
              width: 120,
              height: 120,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    value: percent,
                    strokeWidth: 60,
                    backgroundColor: kGray,
                    color: percent >= 1 ? Colors.red : kTeal,
                  ),
                  Text(
                    '${(percent * 100).toStringAsFixed(0)}%',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _infoColumn('Còn lại', totalIncome - totalExpense),
                  const SizedBox(height: 6),
                  _infoColumn('Ngân sách', totalIncome),
                  const SizedBox(height: 6),
                  _infoColumn('Chi tiêu', totalExpense),
                ],
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

}
