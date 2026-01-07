import 'package:flutter/material.dart';
import '../../database/app_database.dart';
import 'add_category_screen.dart'; 

class CategorySettingScreen extends StatefulWidget {
  final int type; 
  const CategorySettingScreen({super.key, required this.type});

  @override
  State<CategorySettingScreen> createState() => _CategorySettingScreenState();
}

class _CategorySettingScreenState extends State<CategorySettingScreen> {
  late int selectedType;
  List<Map<String, dynamic>> categories = [];
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    selectedType = widget.type; 
    _loadCategories();
  }

  // ================= FIX ICON MẶC ĐỊNH =================
  Future<void> _fixDefaultIcons(int type) async {
    final data = await AppDatabase().getCategories(type);
    final defaults = _defaultCategories(type);

    for (int i = 0; i < data.length && i < defaults.length; i++) {
      final cat = data[i];
      if (cat['icon'] == null || cat['icon'] == 'category') {
        await AppDatabase().updateCategory(
          cat['id'],
          cat['name'],
          icon: defaults[i]['icon'],
        );
      }
    }
  }

  // ================= LOAD CATEGORIES =================
  Future<void> _loadCategories() async {
    final data = await AppDatabase().getCategories(selectedType);

    if (data.isEmpty) {
      final defaultCategories = _defaultCategories(selectedType);
      for (var cat in defaultCategories) {
        await AppDatabase().insertCategory(
          cat['name'],
          selectedType,
          icon: cat['icon'], 
          color: cat['color'],
        );
      }
    } else {
      await _fixDefaultIcons(selectedType);
    }

    final allData = await AppDatabase().getCategories(selectedType);
    setState(() {
      categories = allData;
    });
  }

  // ================= DELETE CATEGORY =================
  Future<void> _deleteCategory(int id) async {
    await AppDatabase().deleteCategory(id);
    _loadCategories();
  }

  // ================= EDIT CATEGORY =================
  Future<void> _editCategory(int id, String newName) async {
    if (newName.trim().isEmpty) return;
    await AppDatabase().updateCategory(id, newName.trim());
    _loadCategories();
  }

  // ================= DEFAULT CATEGORIES =================
  List<Map<String, dynamic>> _defaultCategories(int type) {
    if (type == 0) {
      return [
        {'name': 'Mua sắm', 'icon': Icons.shopping_cart.codePoint.toString(), 'color': 0xFFE57373},
        {'name': 'Đồ ăn', 'icon': Icons.fastfood.codePoint.toString(), 'color': 0xFFFFB74D},
        {'name': 'Điện thoại', 'icon': Icons.phone_android.codePoint.toString(), 'color': 0xFF64B5F6},
        {'name': 'Giải trí', 'icon': Icons.movie.codePoint.toString(), 'color': 0xFFBA68C8},
        {'name': 'Giáo dục', 'icon': Icons.school.codePoint.toString(), 'color': 0xFF4DB6AC},
        {'name': 'Sắc đẹp', 'icon': Icons.brush.codePoint.toString(), 'color': 0xFFF06292},
        {'name': 'Thể thao', 'icon': Icons.sports_soccer.codePoint.toString(), 'color': 0xFF81C784},
        {'name': 'Xã hội', 'icon': Icons.people.codePoint.toString(), 'color': 0xFF9575CD},
        {'name': 'Quần áo', 'icon': Icons.checkroom.codePoint.toString(), 'color': 0xFFA1887F},
        {'name': 'Thiết bị điện tử', 'icon': Icons.devices.codePoint.toString(), 'color': 0xFF90A4AE},
        {'name': 'Du lịch', 'icon': Icons.flight.codePoint.toString(), 'color': 0xFF4FC3F7},
        {'name': 'Thú cưng', 'icon': Icons.pets.codePoint.toString(), 'color': 0xFFFF8A65},
        {'name': 'Sửa chữa', 'icon': Icons.build.codePoint.toString(), 'color': 0xFFBCAAA4},
        {'name': 'Nhà ở', 'icon': Icons.home.codePoint.toString(), 'color': 0xFF81D4FA},
        {'name': 'Quà tặng', 'icon': Icons.card_giftcard.codePoint.toString(), 'color': 0xFFFFB74D},
        {'name': 'Rau quả', 'icon': Icons.eco.codePoint.toString(), 'color': 0xFFAED581},
        {'name': 'Hoa quả', 'icon': Icons.local_florist.codePoint.toString(), 'color': 0xFF81C784},
        {'name': 'Đồ ăn nhẹ', 'icon': Icons.restaurant.codePoint.toString(), 'color': 0xFFFFCC80},
        {'name': 'Trẻ em', 'icon': Icons.child_care.codePoint.toString(), 'color': 0xFF4DD0E1},
      ];
    } else {
      return [
        {'name': 'Lương', 'icon': Icons.payments.codePoint.toString(), 'color': 0xFF4CAF50},
        {'name': 'Khoản đầu tư', 'icon': Icons.trending_up.codePoint.toString(), 'color': 0xFF81C784},
        {'name': 'Bán thời gian', 'icon': Icons.work.codePoint.toString(), 'color': 0xFF64B5F6},
        {'name': 'Giải thưởng', 'icon': Icons.emoji_events.codePoint.toString(), 'color': 0xFFFFB74D},
      ];
    }
  }

  // ================= TYPE SELECT =================
  void _onTypeSelected(int type) {
    setState(() => selectedType = type);
    _loadCategories();
  }

  // ================= ICON CONVERT =================
  IconData _iconFromString(String s) {
    final code = int.tryParse(s);
    if (code != null) return IconData(code, fontFamily: 'MaterialIcons');
    return Icons.category; 
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Cài đặt danh mục',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF2EC4B6),
      ),
      body: Column(
        children: [
          const SizedBox(height: 12),
          // ===== CHỌN LOẠI DANH MỤC =====
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _typeButton('Chi tiêu', 0),
              const SizedBox(width: 12),
              _typeButton('Thu nhập', 1),
            ],
          ),
          const SizedBox(height: 12),
          // ===== DANH SÁCH DANH MỤC =====
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final cat = categories[index];
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor:
                          Color(cat['color'] ?? 0xFFB0BEC5).withOpacity(0.2),
                      child: Icon(
                        _iconFromString(cat['icon']),
                        color: Color(cat['color'] ?? 0xFFB0BEC5),
                      ),
                    ),
                    title: Text(cat['name']),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.teal),
                          onPressed: () {
                            _controller.text = cat['name'];
                            showDialog(
                              context: context,
                              builder: (_) => AlertDialog(
                                title: const Text('Chỉnh sửa danh mục'),
                                content: TextField(
                                  controller: _controller,
                                  decoration: const InputDecoration(
                                      hintText: 'Tên danh mục'),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text('Hủy'),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      _editCategory(cat['id'], _controller.text);
                                      Navigator.pop(context);
                                    },
                                    child: const Text('Lưu'),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () async {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (_) => AlertDialog(
                                title: const Text('Xác nhận xóa'),
                                content: Text(
                                    'Bạn có chắc muốn xóa "${cat['name']}"?'),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, false),
                                    child: const Text('Hủy'),
                                  ),
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, true),
                                    child: const Text('Xóa'),
                                  ),
                                ],
                              ),
                            );
                            if (confirm == true) _deleteCategory(cat['id']);
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          // ===== BUTTON THÊM DANH MỤC =====
          Padding(
            padding: const EdgeInsets.all(12),
            child: ElevatedButton.icon(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        AddCategoryScreen(selectedType: selectedType),
                  ),
                );
                _loadCategories();
              },
              icon: const Icon(Icons.add),
              label: const Text('Thêm danh mục'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                foregroundColor: Colors.black,
                minimumSize: const Size(350, 40),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
            ),
          )
        ],
      ),
    );
  }

  // ===== BUTTON LOẠI DANH MỤC =====
  Widget _typeButton(String text, int type) {
    final bool isSelected = selectedType == type;
    return GestureDetector(
      onTap: () => _onTypeSelected(type),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 14),
        decoration: BoxDecoration(
          color: isSelected ? Colors.teal : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
