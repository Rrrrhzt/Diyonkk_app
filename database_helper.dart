import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/models.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('diyonak.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    // جدول المستخدمين
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL,
        password TEXT NOT NULL
      )
    ''');

    // جدول العملاء
    await db.execute('''
      CREATE TABLE customers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        total_debit REAL DEFAULT 0.0,
        total_credit REAL DEFAULT 0.0
      )
    ''');

    // جدول الديون
    await db.execute('''
      CREATE TABLE debts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        customer_id INTEGER NOT NULL,
        amount REAL NOT NULL,
        date TEXT NOT NULL,
        note TEXT,
        is_paid INTEGER DEFAULT 0,
        type TEXT NOT NULL,
        FOREIGN KEY (customer_id) REFERENCES customers (id) ON DELETE CASCADE
      )
    ''');
  }

  // --- عمليات المستخدم ---
  Future<int> registerUser(AppUser user) async {
    final db = await instance.database;
    return await db.insert('users', user.toMap());
  }

  Future<AppUser?> loginUser(String username, String password) async {
    final db = await instance.database;
    final maps = await db.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
    );

    if (maps.isNotEmpty) {
      return AppUser.fromMap(maps.first);
    }
    return null;
  }

  // --- عمليات العملاء ---
  Future<int> addCustomer(Customer customer) async {
    final db = await instance.database;
    return await db.insert('customers', customer.toMap());
  }

  Future<List<Customer>> getAllCustomers() async {
    final db = await instance.database;
    final result = await db.query('customers', orderBy: 'name ASC');
    return result.map((json) => Customer.fromMap(json)).toList();
  }

  Future<int> deleteCustomer(int id) async {
    final db = await instance.database;
    return await db.delete('customers', where: 'id = ?', whereArgs: [id]);
  }

  // --- عمليات الديون ---
  Future<int> addDebt(Debt debt) async {
    final db = await instance.database;
    int id = await db.insert('debts', debt.toMap());
    await _updateCustomerTotals(debt.customerId);
    return id;
  }

  Future<int> updateDebt(Debt debt) async {
    final db = await instance.database;
    int count = await db.update(
      'debts',
      debt.toMap(),
      where: 'id = ?',
      whereArgs: [debt.id],
    );
    await _updateCustomerTotals(debt.customerId);
    return count;
  }

  Future<int> deleteDebt(int debtId, int customerId) async {
    final db = await instance.database;
    int count = await db.delete('debts', where: 'id = ?', whereArgs: [debtId]);
    await _updateCustomerTotals(customerId);
    return count;
  }

  Future<List<Debt>> getDebtsByCustomer(int customerId) async {
    final db = await instance.database;
    final result = await db.query(
      'debts',
      where: 'customer_id = ?',
      whereArgs: [customerId],
      orderBy: 'date DESC',
    );
    return result.map((json) => Debt.fromMap(json)).toList();
  }

  // تحديث إجمالي المبالغ للعميل تلقائياً
  Future<void> _updateCustomerTotals(int customerId) async {
    final db = await instance.database;
    
    final debitResult = await db.rawQuery(
      'SELECT SUM(amount) as total FROM debts WHERE customer_id = ? AND type = "debit"',
      [customerId]
    );
    final creditResult = await db.rawQuery(
      'SELECT SUM(amount) as total FROM debts WHERE customer_id = ? AND type = "credit"',
      [customerId]
    );

    double totalDebit = debitResult.first['total'] != null ? (debitResult.first['total'] as num).toDouble() : 0.0;
    double totalCredit = creditResult.first['total'] != null ? (creditResult.first['total'] as num).toDouble() : 0.0;

    await db.update(
      'customers',
      {'total_debit': totalDebit, 'total_credit': totalCredit},
      where: 'id = ?',
      whereArgs: [customerId],
    );
  }

  // إجمالي كل الديون في النظام
  Future<Map<String, double>> getGlobalTotals() async {
    final db = await instance.database;
    final debitResult = await db.rawQuery('SELECT SUM(total_debit) as total FROM customers');
    final creditResult = await db.rawQuery('SELECT SUM(total_credit) as total FROM customers');

    return {
      'total_debit': debitResult.first['total'] != null ? (debitResult.first['total'] as num).toDouble() : 0.0,
      'total_credit': creditResult.first['total'] != null ? (creditResult.first['total'] as num).toDouble() : 0.0,
    };
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
