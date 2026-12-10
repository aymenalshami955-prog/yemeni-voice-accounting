

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class WafiDatabase {
  WafiDatabase._();

  static final WafiDatabase instance = WafiDatabase._();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;

    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, 'wafi.db');

    _database = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE transactions (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            customer_name TEXT NOT NULL,
            operation_type TEXT NOT NULL,
            amount INTEGER NOT NULL,
            description TEXT,
            original_text TEXT,
            created_at TEXT NOT NULL
          )
        ''');
      },
    );

    return _database!;
  }

  Future<int> saveTransaction({
    required String customerName,
    required String operationType,
    required int amount,
    String? description,
    String? originalText,
  }) async {
    if (customerName.trim().isEmpty) {
      throw ArgumentError('اسم العميل مطلوب');
    }

    if (amount <= 0) {
      throw ArgumentError('المبلغ يجب أن يكون أكبر من صفر');
    }

    if (!['debt', 'payment'].contains(operationType)) {
      throw ArgumentError('نوع العملية غير صحيح');
    }

    final db = await database;

    return db.insert('transactions', {
      'customer_name': customerName.trim(),
      'operation_type': operationType,
      'amount': amount,
      'description': description,
      'original_text': originalText,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<List<Map<String, Object?>>> getAllTransactions() async {
    final db = await database;

    return db.query(
      'transactions',
      orderBy: 'created_at DESC',
    );
  }

  Future<int> getCustomerBalance(String customerName) async {
    final db = await database;

    final result = await db.rawQuery('''
      SELECT
        COALESCE(SUM(
          CASE
            WHEN operation_type = 'debt' THEN amount
            WHEN operation_type = 'payment' THEN -amount
            ELSE 0
          END
        ), 0) AS balance
      FROM transactions
      WHERE customer_name = ?
    ''', [customerName.trim()]);

    return (result.first['balance'] as num).toInt();
  }

  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }
}
