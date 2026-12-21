import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/budget_model.dart';
import '../models/transaction_model.dart';
import '../models/user_model.dart';

/// Singleton helper that manages the local SQLite database.
/// Contains 3 simple tables: users, transactions, and budgets.
class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'budget_planner.db');

    return openDatabase(
      path,
      version: 1,
      onConfigure: (db) async => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password_hash TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        title TEXT NOT NULL,
        amount REAL NOT NULL,
        type TEXT NOT NULL,
        category TEXT NOT NULL,
        date TEXT NOT NULL,
        note TEXT,
        receipt_path TEXT,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE budgets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        category TEXT NOT NULL,
        monthly_limit REAL NOT NULL,
        month_year TEXT NOT NULL,
        UNIQUE(user_id, category, month_year),
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');
  }

  // -------------------- USERS --------------------

  Future<int> insertUser(UserModel user) async {
    final db = await database;
    return db.insert('users', user.toMap());
  }

  Future<UserModel?> getUserByEmail(String email) async {
    final db = await database;
    final rows = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email.toLowerCase().trim()],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return UserModel.fromMap(rows.first);
  }

  Future<UserModel?> getUserById(int id) async {
    final db = await database;
    final rows = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return UserModel.fromMap(rows.first);
  }

  // -------------------- TRANSACTIONS --------------------

  Future<int> insertTransaction(TransactionModel tx) async {
    final db = await database;
    return db.insert('transactions', tx.toMap());
  }

  Future<List<TransactionModel>> getTransactions(int userId) async {
    final db = await database;
    final rows = await db.query(
      'transactions',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'date DESC, id DESC',
    );
    return rows.map(TransactionModel.fromMap).toList();
  }

  Future<int> updateTransaction(TransactionModel tx) async {
    final db = await database;
    return db.update(
      'transactions',
      tx.toMap(),
      where: 'id = ? AND user_id = ?',
      whereArgs: [tx.id, tx.userId],
    );
  }

  Future<int> deleteTransaction(int id, int userId) async {
    final db = await database;
    return db.delete(
      'transactions',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, userId],
    );
  }

  // -------------------- BUDGETS --------------------

  /// Inserts a new monthly budget or replaces the existing limit for that category.
  Future<int> upsertBudget(BudgetModel budget) async {
    final db = await database;
    return db.insert(
      'budgets',
      budget.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<BudgetModel>> getBudgetsForMonth(
    int userId,
    String monthYear,
  ) async {
    final db = await database;
    final rows = await db.query(
      'budgets',
      where: 'user_id = ? AND month_year = ?',
      whereArgs: [userId, monthYear],
      orderBy: 'category ASC',
    );
    return rows.map(BudgetModel.fromMap).toList();
  }

  Future<int> deleteBudget(int id, int userId) async {
    final db = await database;
    return db.delete(
      'budgets',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, userId],
    );
  }
}

