import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart' as p;

class AppDatabase {
  static final AppDatabase _instance = AppDatabase._();
  static Database? _database;

  AppDatabase._() {
    sqfliteFfiInit();
  }

  factory AppDatabase() => _instance;

  Future<Database> get database async {
    if (_database != null) return _database!;
    final dbFactory = databaseFactoryFfi;

    final dbPath = p.join(await databaseFactoryFfi.getDatabasesPath(), 'expense_app.db');

    _database = await dbFactory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: 7,
        onCreate: _createDB,
        onUpgrade: _onUpgrade,
      ),
    );
    return _database!;
  }

  // ================== CREATE DB ==================
  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        type INTEGER NOT NULL,
        icon TEXT,
        color INTEGER
      )
    ''');

    await db.execute('''
      CREATE TABLE expenses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        amount REAL NOT NULL,
        categoryId INTEGER,
        type INTEGER,
        date TEXT,
        note TEXT,
        account TEXT,
        FOREIGN KEY (categoryId) REFERENCES categories(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE accounts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        balance REAL DEFAULT 0,
        currency TEXT DEFAULT 'VND'
      )
    ''');

    await db.execute('''
      CREATE TABLE transfers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        fromAccountId INTEGER NOT NULL,
        toAccountId INTEGER NOT NULL,
        amount REAL NOT NULL,
        date TEXT,
        note TEXT
      )
    ''');
    await db.execute('''
    CREATE TABLE users (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      email TEXT UNIQUE,
      password TEXT,
      createdAt TEXT,
      gender TEXT
    )
  ''');
  

  }

  // ================== UPGRADE DB ==================
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.delete('categories');
    }
    if (oldVersion < 3) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS accounts (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          balance REAL DEFAULT 0,
          currency TEXT DEFAULT 'VND'
        )
      ''');
    }
    if (oldVersion < 4) {
      await db.execute("ALTER TABLE expenses ADD COLUMN account TEXT");
    }
    if (oldVersion < 5) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS transfers (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          fromAccountId INTEGER NOT NULL,
          toAccountId INTEGER NOT NULL,
          amount REAL NOT NULL,
          date TEXT,
          note TEXT
        )
      ''');
    }
    if (oldVersion < 6) {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        email TEXT UNIQUE,
        password TEXT,
        createdAt TEXT
      )
    ''');
    }
    if (oldVersion < 7) {
    await db.execute("ALTER TABLE users ADD COLUMN gender TEXT");
    }

  }

  // ================== CATEGORY CRUD ==================
  Future<List<Map<String, dynamic>>> getCategories(int type) async {
    final db = await database;
    return await db.query('categories', where: 'type = ?', whereArgs: [type], orderBy: 'id ASC');
  }

  Future<int> insertCategory(String name, int type, {required String icon, int? color}) async {
    final db = await database;
    return await db.insert('categories', {
      'name': name,
      'type': type,
      'icon': icon,
      'color': color ?? 0xFFB0BEC5,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<int> updateCategory(int id, String newName, {String? icon, int? color}) async {
    final db = await database;
    final data = {'name': newName, if (icon != null) 'icon': icon, if (color != null) 'color': color};
    return await db.update('categories', data, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteCategory(int id) async {
    final db = await database;
    return await db.delete('categories', where: 'id = ?', whereArgs: [id]);
  }

  // ================== ACCOUNT CRUD ==================
  Future<List<Map<String, dynamic>>> getAccounts() async {
    final db = await database;
    return await db.query('accounts', orderBy: 'id ASC');
  }

  Future<int> insertAccount({required String name, double balance = 0, String currency = 'VND'}) async {
    final db = await database;
    return await db.insert('accounts', {
      'name': name,
      'balance': balance,
      'currency': currency,
    });
  }

  Future<int> updateAccount({required int id, String? name, double? balance, String? currency}) async {
    final db = await database;
    final data = {if (name != null) 'name': name, if (balance != null) 'balance': balance, if (currency != null) 'currency': currency};
    return await db.update('accounts', data, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteAccount(int id) async {
    final db = await database;
    return await db.delete('accounts', where: 'id = ?', whereArgs: [id]);
  }

  Future<Map<String, dynamic>?> getAccountByName(String name) async {
    final db = await database;
    final res = await db.query('accounts', where: 'name = ?', whereArgs: [name]);
    if (res.isEmpty) return null;
    return res.first;
  }

  // ================== EXPENSE CRUD ==================
  Future<int> insertExpense({
    required double amount,
    required int categoryId,
    required int type,
    required DateTime date,
    String note = '',
    String? account,
  }) async {
    final db = await database;
    final id = await db.insert('expenses', {
      'amount': amount,
      'categoryId': categoryId,
      'type': type,
      'date': date.toIso8601String(),
      'note': note,
      'account': account,
    });

    if (account != null) {
      await db.rawUpdate(
        'UPDATE accounts SET balance = balance + ? WHERE name = ?',
        [type == 0 ? -amount : amount, account],
      );
    }

    return id;
  }

  Future<List<Map<String, dynamic>>> getExpensesByMonth({required int year, required int month}) async {
    final db = await database;
    return await db.rawQuery('''
      SELECT
        e.id,
        e.amount,
        e.type,
        e.date,
        e.note,
        e.account,
        e.categoryId,
        c.name AS categoryName,
        c.icon AS categoryIcon,
        c.color AS categoryColor
      FROM expenses e
      LEFT JOIN categories c ON e.categoryId = c.id
      WHERE strftime('%Y', e.date) = ? AND strftime('%m', e.date) = ?
      ORDER BY e.date DESC
    ''', [year.toString(), month.toString().padLeft(2, '0')]);
  }

  Future<int> deleteExpense(int id) async {
    final db = await database;
    return await db.delete('expenses', where: 'id = ?', whereArgs: [id]);
  }

  // ================== TRANSFER CRUD ==================
  Future<int> insertTransfer({
    required int fromAccountId,
    required int toAccountId,
    required double amount,
    required DateTime date,
    String note = '',
  }) async {
    final db = await database;
    final id = await db.insert('transfers', {
      'fromAccountId': fromAccountId,
      'toAccountId': toAccountId,
      'amount': amount,
      'date': date.toIso8601String(),
      'note': note,
    });

    await db.rawUpdate('UPDATE accounts SET balance = balance - ? WHERE id = ?', [amount, fromAccountId]);
    await db.rawUpdate('UPDATE accounts SET balance = balance + ? WHERE id = ?', [amount, toAccountId]);
    return id;
  }

  Future<List<Map<String, dynamic>>> getTransfersByDate(DateTime date) async {
    final db = await database;
    return await db.rawQuery('''
      SELECT t.id, t.amount, t.date, t.note, a1.name AS fromAccount, a2.name AS toAccount
      FROM transfers t
      LEFT JOIN accounts a1 ON t.fromAccountId = a1.id
      LEFT JOIN accounts a2 ON t.toAccountId = a2.id
      WHERE date(t.date) = date(?)
      ORDER BY t.date DESC
    ''', [date.toIso8601String()]);
  }
  /// Xóa một bản ghi chuyển khoản theo ID
  Future<void> deleteTransfer(int id) async {
    final db = await database;
    await db.delete(
      'transfers',           // tên bảng chuyển khoản trong DB của bạn
      where: 'id = ?',
      whereArgs: [id],
    );
  }
  // ================== ACCOUNT GET BY ID ==================
  Future<Map<String, dynamic>?> getAccountById(int id) async {
    final db = await database;
    final res = await db.query('accounts', where: 'id = ?', whereArgs: [id]);
    if (res.isEmpty) return null;
    return res.first;
  }
  /// Lấy danh sách chuyển khoản theo tháng
    Future<List<Map<String, dynamic>>> getTransfersByMonth({
      required int year,
      required int month,
    }) async {
      final db = await database;
      final start = DateTime(year, month, 1);
      final end = DateTime(year, month + 1, 0, 23, 59, 59); // cuối tháng

      final result = await db.rawQuery('''
        SELECT t.id, t.amount, t.date, t.note,
              f.name AS fromAccountName,
              tA.name AS toAccountName
        FROM transfers t
        JOIN accounts f ON t.fromAccountId = f.id
        JOIN accounts tA ON t.toAccountId = tA.id
        WHERE date(t.date) BETWEEN ? AND ?
      ''', [start.toIso8601String(), end.toIso8601String()]);

      return result;
    }
    /// Cập nhật thông tin chuyển khoản
    Future<void> updateTransfer({
    required int id,
    required int fromAccountId,
    required int toAccountId,
    required double amount,
    required DateTime date,
    String note = '',
  }) async {
    final db = await database;
    
    // Cập nhật số dư tài khoản cũ trước
    final old = await db.query('transfers', where: 'id = ?', whereArgs: [id]);
    if (old.isNotEmpty) {
      final oldFromId = old.first['fromAccountId'] as int;
      final oldToId = old.first['toAccountId'] as int;
      final oldAmount = (old.first['amount'] as num).toDouble();

      // Trả lại số dư cũ
      await db.rawUpdate('UPDATE accounts SET balance = balance + ? WHERE id = ?', [oldAmount, oldFromId]);
      await db.rawUpdate('UPDATE accounts SET balance = balance - ? WHERE id = ?', [oldAmount, oldToId]);
    }

    // Cập nhật chuyển khoản mới
    await db.update(
      'transfers',
      {
        'fromAccountId': fromAccountId,
        'toAccountId': toAccountId,
        'amount': amount,
        'date': date.toIso8601String(),
        'note': note,
      },
      where: 'id = ?',
      whereArgs: [id],
    );

    // Cộng số dư mới
    await db.rawUpdate('UPDATE accounts SET balance = balance - ? WHERE id = ?', [amount, fromAccountId]);
    await db.rawUpdate('UPDATE accounts SET balance = balance + ? WHERE id = ?', [amount, toAccountId]);
  }



  // ================== EXPENSE UPDATE ==================
  Future<int> updateExpense({
    required int id,
    required double amount,
    required DateTime date,
    String? note,
    required String account,
    required int type,
  }) async {
    final db = await database;

    // Cập nhật số dư tài khoản trước khi update
    final old = await db.query(
      'expenses',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (old.isNotEmpty) {
      final oldAmount = old.first['amount'] as num;
      final oldType = old.first['type'] as int;

      // Trừ số dư cũ
      final delta = (oldType == 0 ? -oldAmount : oldAmount);
      await db.rawUpdate(
        'UPDATE accounts SET balance = balance - ? WHERE name = ?',
        [delta, account],
      );
    }
    
    // Cập nhật expense
    final res = await db.update(
      'expenses',
      {
        'amount': amount,
        'date': date.toIso8601String(),
        'note': note,
      },
      where: 'id = ?',
      whereArgs: [id],
    );

    // Cộng lại số dư mới
    final newDelta = (type == 0 ? -amount : amount);
    await db.rawUpdate(
      'UPDATE accounts SET balance = balance + ? WHERE name = ?',
      [newDelta, account],
    );

    return res;
  }


  // ================== ENTRIES THEO NGÀY ==================
  Future<List<Map<String, dynamic>>> getEntriesByDate(DateTime date) async {
    final db = await database;

    final expenses = await db.rawQuery('''
      SELECT
        e.id, e.amount, e.type, e.date, e.note, e.account,
        e.categoryId, c.name AS categoryName, c.icon AS categoryIcon, c.color AS categoryColor,
        NULL AS fromAccount, NULL AS toAccount
      FROM expenses e
      LEFT JOIN categories c ON e.categoryId = c.id
      WHERE date(e.date) = date(?)
      ORDER BY e.date DESC
    ''', [date.toIso8601String()]);

    final transfers = await db.rawQuery('''
      SELECT
        t.id, t.amount, 2 AS type, t.date, t.note,
        NULL AS account, NULL AS categoryId, NULL AS categoryName, NULL AS categoryIcon,
        0xFF2196F3 AS categoryColor, a1.name AS fromAccount, a2.name AS toAccount
      FROM transfers t
      LEFT JOIN accounts a1 ON t.fromAccountId = a1.id
      LEFT JOIN accounts a2 ON t.toAccountId = a2.id
      WHERE date(t.date) = date(?)
      ORDER BY t.date DESC
    ''', [date.toIso8601String()]);

    return [...expenses, ...transfers];
  }
}
