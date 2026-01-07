import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../database/app_database.dart';

class ChartScreen extends StatefulWidget {
  const ChartScreen({super.key});

  @override
  State<ChartScreen> createState() => _ChartScreenState();
}

class _ChartScreenState extends State<ChartScreen> {
  // ================== STATE ==================
  String selectedType = 'Chi tiêu';
  String selectedPeriod = 'Tháng'; 
  int offset = 0;

  bool loading = true;
  double totalAmount = 0;

  List<Map<String, dynamic>> summary = [];

  // ================== COLORS ==================
  static const Color kTeal = Color(0xFF2EC4B6);
  static const Color kBg = Color(0xFFF6FFFD);

  final List<Color> defaultColors = [
    Colors.teal,
    Colors.blue,
    Colors.orange,
    Colors.purple,
    Colors.redAccent,
    Colors.green,
    Colors.indigo,
    Colors.pink,
    Colors.brown,
    Colors.cyan,
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  // ================== DATE RANGE ==================
  DateTimeRange _getRange() {
    final now = DateTime.now();

    if (selectedPeriod == 'Tuần') {
      final monday =
          now.subtract(Duration(days: now.weekday - 1))
              .add(Duration(days: offset * 7));
      return DateTimeRange(
        start: monday,
        end: monday.add(const Duration(days: 6)),
      );
    }

    if (selectedPeriod == 'Tháng') {
      final date = DateTime(now.year, now.month + offset, 1);
      return DateTimeRange(
        start: date,
        end: DateTime(date.year, date.month + 1, 0),
      );
    }

    final year = now.year + offset;
    return DateTimeRange(
      start: DateTime(year, 1, 1),
      end: DateTime(year, 12, 31),
    );
  }

  String _rangeLabel(DateTimeRange r) {
    if (selectedPeriod == 'Tuần') {
      return 'Tuần ${DateFormat('dd/MM').format(r.start)}'
          ' - ${DateFormat('dd/MM').format(r.end)}';
    }
    if (selectedPeriod == 'Tháng') {
      return DateFormat('MM/yyyy').format(r.start);
    }
    return r.start.year.toString();
  }

  // ================== LOAD DATA ==================
  Future<void> _loadData() async {
    setState(() => loading = true);

    final range = _getRange();
    final db = await AppDatabase().database;
    final type = selectedType == 'Chi tiêu' ? 0 : 1;

    final rows = await db.rawQuery('''
      SELECT 
        e.amount,
        c.name AS categoryName,
        c.icon AS categoryIcon,
        c.color AS categoryColor
      FROM expenses e
      LEFT JOIN categories c ON e.categoryId = c.id
      WHERE date(e.date) BETWEEN ? AND ?
        AND e.type = ?
    ''', [
      range.start.toIso8601String().split('T')[0],
      range.end.toIso8601String().split('T')[0],
      type,
    ]);

    final Map<String, double> sumMap = {};
    final Map<String, Map<String, dynamic>> detailMap = {};

    for (final r in rows) {
      final name = r['categoryName']?.toString() ?? 'Khác';
      final amount = (r['amount'] as num).toDouble();

      sumMap[name] = (sumMap[name] ?? 0) + amount;

      detailMap.putIfAbsent(name, () {
        IconData icon = Icons.category;
        if (r['categoryIcon'] != null) {
          final code = int.tryParse(r['categoryIcon'].toString());
          if (code != null) {
            icon = IconData(code, fontFamily: 'MaterialIcons');
          }
        }
        return {
          'color': r['categoryColor'],
          'icon': icon,
        };
      });
    }

    totalAmount = sumMap.values.fold(0, (a, b) => a + b);

    summary = sumMap.entries.map((e) {
      return {
        'name': e.key,
        'value': e.value,
        'color': detailMap[e.key]!['color'],
        'icon': detailMap[e.key]!['icon'],
      };
    }).toList()
      ..sort((a, b) => b['value'].compareTo(a['value']));

    for (int i = 0; i < summary.length; i++) {
      if (summary[i]['color'] == null ||
          summary[i]['color'] == 0xFFB0BEC5) {
        summary[i]['color'] = defaultColors[i % defaultColors.length].value;
      }
    }

    setState(() => loading = false);
  }

  // ================== UI ==================
  @override
  Widget build(BuildContext context) {
    final range = _getRange();

    return Scaffold(
      backgroundColor: kBg,
      appBar: AppBar(
        backgroundColor: kTeal,
        title: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: selectedType,
            items: const [
              DropdownMenuItem(value: 'Chi tiêu', child: Text('Chi tiêu')),
              DropdownMenuItem(value: 'Thu nhập', child: Text('Thu nhập')),
            ],
            onChanged: (v) {
              setState(() => selectedType = v!);
              _loadData();
            },
          ),
        ),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
               // ===== PERIOD BUTTONS (UI UPDATED) =====
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: ['Tuần', 'Tháng', 'Năm'].map((p) {
                final sel = p == selectedPeriod;

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedPeriod = p;
                        offset = 0;
                      });
                      _loadData();
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16, 
                        vertical: 8,   
                      ),
                      decoration: BoxDecoration(
                        color: sel ? Colors.teal : Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: sel
                            ? [
                                BoxShadow(
                                  color: Colors.teal.withOpacity(0.35),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                )
                              ]
                            : [],
                      ),
                      child: Text(
                        p,
                        style: TextStyle(
                          color: sel ? Colors.white : Colors.black87,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),


                // ===== ARROWS =====
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.chevron_left),
                      onPressed: () {
                        setState(() => offset--);
                        _loadData();
                      },
                    ),
                    Text(
                      _rangeLabel(range),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      icon: const Icon(Icons.chevron_right),
                      onPressed: () {
                        setState(() => offset++);
                        _loadData();
                      },
                    ),
                  ],
                ),

            // ===== PIE + LEGEND =====
        SizedBox(
          height: 220,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // ===== PIE=====
              SizedBox(
                width: 250,
                height: 250,
                child: PieChart(
                  PieChartData(
                    centerSpaceRadius: 40,
                    sectionsSpace: 2,
                    sections: List.generate(summary.length, (i) {
                      final s = summary[i];
                      return PieChartSectionData(
                        value: s['value'],
                        color: defaultColors[i % defaultColors.length],
                        radius: 75,
                        title: '',
                      );
                    }),
                  ),
                ),
              ),

      const SizedBox(width: 40), 

      // ===== LEGEND (RIGHT SIDE) =====
          SizedBox(
            width: 150,
            child: ListView(
              physics: const NeverScrollableScrollPhysics(),
              children: summary.map((s) {
                final percent = totalAmount == 0
                    ? 0
                    : s['value'] / totalAmount * 100;

                final color = defaultColors[
                    summary.indexOf(s) % defaultColors.length];

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${s['name']} ${percent.toStringAsFixed(1)}%',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    ),



                Text(
                  NumberFormat.currency(locale: 'vi_VN', symbol: '₫')
                      .format(totalAmount),
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold),
                ),

                const Divider(),

                // ===== LIST DETAIL =====
                Expanded(
                  child: ListView(
                    children: summary.map((s) {
                      final percent =
                          totalAmount == 0 ? 0 : s['value'] / totalAmount;
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor:
                              Color(s['color']).withOpacity(0.15),
                          child: Icon(s['icon'], color: Color(s['color'])),
                        ),
                        title: Text(
                            '${s['name']} ${(percent * 100).toStringAsFixed(1)}%'),
                        trailing: Text(
                          NumberFormat.currency(
                                  locale: 'vi_VN', symbol: '₫')
                              .format(s['value']),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
    );
  }
}
