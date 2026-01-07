import 'package:flutter/material.dart';
import '../../database/app_database.dart';

class AddCategoryScreen extends StatefulWidget {
  final int selectedType;
  const AddCategoryScreen({super.key, required this.selectedType});

  @override
  State<AddCategoryScreen> createState() => _AddCategoryScreenState();
}

class _AddCategoryScreenState extends State<AddCategoryScreen> {
  int selectedType = 0;
  final TextEditingController _controller = TextEditingController();

  IconData? selectedIcon;
  Color selectedColor = Colors.teal;

  final Map<String, List<IconData>> iconGroups = {
  'Giải trí': [Icons.movie, Icons.videogame_asset, Icons.sports_esports, Icons.music_note, Icons.theater_comedy],
  'Đồ ăn': [Icons.fastfood, Icons.local_cafe, Icons.local_pizza, Icons.restaurant],
  'Mua sắm': [Icons.shopping_cart, Icons.store, Icons.local_mall, Icons.checkroom, Icons.brush],
  'Cá nhân': [Icons.person, Icons.self_improvement, Icons.favorite, Icons.people],
  'Giáo dục': [Icons.school, Icons.menu_book, Icons.library_books],
  'Thể thao': [Icons.sports_soccer, Icons.sports_basketball, Icons.sports_golf],
  'Văn phòng': [Icons.work, Icons.meeting_room, Icons.print],
  'Sức khỏe': [Icons.health_and_safety, Icons.medical_services, Icons.local_hospital, Icons.eco, Icons.local_florist],
  'Du lịch': [Icons.flight, Icons.hotel, Icons.beach_access],
  'Tài chính': [Icons.account_balance, Icons.attach_money, Icons.trending_up, Icons.home, Icons.payments],
  'Khác': [Icons.category, Icons.extension, Icons.lightbulb, Icons.build, Icons.devices, Icons.pets, Icons.card_giftcard, Icons.emoji_events],
};

  final List<Color> colorOptions = [
    Colors.teal,
    Colors.red,
    Colors.blue,
    Colors.orange,
    Colors.purple,
    Colors.green,
    Colors.brown,
    Colors.pink,
    Colors.yellow,
    Colors.indigo,
  ];

  @override
  void initState() {
    super.initState();
    selectedType = widget.selectedType;
  }

  void _onTypeSelected(int type) {
    setState(() {
      selectedType = type;
    });
  }

  String _iconToString(IconData icon) {
    return icon.codePoint.toString();
  }

  IconData _stringToIcon(String s) {
    final codePoint = int.tryParse(s);
    if (codePoint != null) return IconData(codePoint, fontFamily: 'MaterialIcons');
    return Icons.category; 
  }

  Future<void> _saveCategory() async {
    final name = _controller.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tên danh mục không được để trống')),
      );
      return;
    }

    if (selectedIcon == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn icon cho danh mục')),
      );
      return;
    }

    await AppDatabase().insertCategory(
      name,
      selectedType,
      icon: _iconToString(selectedIcon!),
      color: selectedColor.value,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Thêm danh mục thành công')),
    );

    Navigator.pop(context, true); 
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thêm danh mục', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: const Color(0xFF2EC4B6),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(icon: const Icon(Icons.check), onPressed: _saveCategory),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _typeButton('Chi tiêu', 0),
                const SizedBox(width: 12),
                _typeButton('Thu nhập', 1),
              ],
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                hintText: 'Nhập tên danh mục',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            const Text('Chọn màu cho icon:'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: colorOptions.map((c) {
                return GestureDetector(
                  onTap: () => setState(() => selectedColor = c),
                  child: CircleAvatar(
                    radius: 16,
                    backgroundColor: c,
                    child: selectedColor == c
                        ? const Icon(Icons.check, color: Colors.white, size: 16)
                        : null,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            ...iconGroups.entries.map((entry) {
              final groupName = entry.key;
              final icons = entry.value;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(groupName, style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: icons.map((iconData) {
                      return GestureDetector(
                        onTap: () => setState(() => selectedIcon = iconData),
                        child: CircleAvatar(
                          radius: 25,
                          backgroundColor: selectedIcon == iconData
                              ? Colors.teal.shade200
                              : Colors.grey.shade200,
                          child: Icon(
                            iconData,
                            color: selectedIcon == iconData
                                ? Colors.teal.shade900
                                : Colors.black,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                ],
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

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
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}
