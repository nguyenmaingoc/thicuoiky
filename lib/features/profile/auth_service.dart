import 'package:quanlichitieucanhan/database/app_database.dart';

class AuthService {
  static int? _currentUserId;

  // ================= REGISTER =================
  static Future<bool> register(String email, String password) async {
    final db = await AppDatabase().database;

    try {
      await db.insert('users', {
        'email': email,
        'password': password,
        'gender': 'Khác',
        'createdAt': DateTime.now().toIso8601String(),
      });
      return true;
    } catch (_) {
      return false; 
    }
  }

  // ================= LOGIN =================
  static Future<bool> login(String email, String password) async {
    final db = await AppDatabase().database;

    final res = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
    );

    if (res.isNotEmpty) {
      _currentUserId = res.first['id'] as int;
      return true;
    }
    return false;
  }

  // ================= CURRENT USER =================
  static Future<Map<String, dynamic>?> currentUser() async {
    if (_currentUserId == null) return null;

    final db = await AppDatabase().database;
    final res = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [_currentUserId],
    );

    if (res.isEmpty) {
      _currentUserId = null;
      return null;
    }

    return res.first;
  }

  static int? get currentUserId => _currentUserId;

  // ================= UPDATE GENDER =================
  static Future<void> updateGender(String gender) async {
    if (_currentUserId == null) return;

    final db = await AppDatabase().database;
    await db.update(
      'users',
      {'gender': gender},
      where: 'id = ?',
      whereArgs: [_currentUserId],
    );
  }

  // ================= LOGOUT =================
  static void logout() {
    _currentUserId = null;
  }

  // ================= DELETE ACCOUNT =================
  static Future<void> deleteAccount() async {
    if (_currentUserId == null) return;

    final db = await AppDatabase().database;
    await db.delete(
      'users',
      where: 'id = ?',
      whereArgs: [_currentUserId],
    );

    logout();
  }

  // ================= CHANGE PASSWORD =================
  static Future<String?> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    if (_currentUserId == null) return 'Chưa đăng nhập';

    final db = await AppDatabase().database;

    final res = await db.query(
      'users',
      where: 'id = ? AND password = ?',
      whereArgs: [_currentUserId, oldPassword],
    );

    if (res.isEmpty) {
      return 'Mật khẩu hiện tại không đúng';
    }

    await db.update(
      'users',
      {'password': newPassword},
      where: 'id = ?',
      whereArgs: [_currentUserId],
    );

    return null; 
  }
}
