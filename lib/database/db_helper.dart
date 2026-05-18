import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_dev/sqflite_dev.dart';
import 'package:intl/intl.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('eduwallet.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    final db = await openDatabase(path, version: 1, onCreate: _createDB);

    db.enableWorkbench(
      webDebug: !kReleaseMode,
      webDebugName: 'EduWallet',
      webDebugPort: 8080,
    );

    return db;
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        email TEXT UNIQUE NOT NULL,
        first_name TEXT NOT NULL,
        middle_name TEXT,
        last_name TEXT NOT NULL,
        student_id TEXT NOT NULL,
        phone_number TEXT NOT NULL,
        birthday TEXT NOT NULL,
        password TEXT NOT NULL,
        balance REAL DEFAULT 0.0
      )
    ''');

    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        email TEXT NOT NULL,
        title TEXT NOT NULL,
        type TEXT NOT NULL,
        amount REAL NOT NULL,
        date TEXT NOT NULL,
        FOREIGN KEY (email) REFERENCES users (email) ON DELETE CASCADE
      )
    ''');
  }

  Future<bool> registerUser({
    required String email,
    required String firstName,
    String? middleName,
    required String lastName,
    required String studentId,
    required String phoneNumber,
    required String birthday,
    required String password,
  }) async {
    try {
      final nameRegExp = RegExp(r"^[a-zA-Z\s\-]+$");

      if (!nameRegExp.hasMatch(firstName) ||
          !nameRegExp.hasMatch(lastName) ||
          (middleName != null &&
              middleName.isNotEmpty &&
              !nameRegExp.hasMatch(middleName))) {
        debugPrint("Registration rejected: Names can only contain letters.");
        return false;
      }

      final db = await instance.database;

      final Map<String, dynamic> row = {
        'email': email,
        'first_name': firstName,
        'middle_name': middleName ?? '',
        'last_name': lastName,
        'student_id': studentId,
        'phone_number': phoneNumber,
        'birthday': birthday,
        'password': password,
        'balance': 0.0,
      };

      final id = await db.insert('users', row);
      return id > 0;
    } catch (e) {
      debugPrint("Registration error: $e");
      return false;
    }
  }

  Future<bool> checkLogin(String email, String password) async {
    try {
      final db = await instance.database;
      final res = await db.query(
        'users',
        where: 'LOWER(email) = ? AND password = ?',
        whereArgs: [email.toLowerCase(), password],
      );
      return res.isNotEmpty;
    } catch (e) {
      debugPrint("Login verification error: $e");
      return false;
    }
  }

  Future<Map<String, dynamic>?> getUserData(String email) async {
    try {
      final db = await instance.database;
      final res = await db.query(
        'users',
        where: 'LOWER(email) = ?',
        whereArgs: [email.toLowerCase()],
      );
      return res.isNotEmpty ? res.first : null;
    } catch (e) {
      debugPrint("Error fetching user data: $e");
      return null;
    }
  }

  Future<bool> insertTransaction({
    required String email,
    required String title,
    required String type,
    required double amount,
  }) async {
    try {
      final db = await instance.database;
      final now = DateTime.now().toIso8601String();

      return await db.transaction((txn) async {
        await txn.insert('transactions', {
          'email': email,
          'title': title,
          'type': type,
          'amount': amount,
          'date': now,
        });

        if (type == 'Cash In') {
          await txn.rawUpdate(
            'UPDATE users SET balance = balance + ? WHERE email = ?',
            [amount, email],
          );
        } else if (type == 'Cash Out' || type == 'Payment') {
          await txn.rawUpdate(
            'UPDATE users SET balance = balance - ? WHERE email = ?',
            [amount, email],
          );
        }
        return true;
      });
    } catch (e) {
      debugPrint("Transaction insertion error: $e");
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> getTransactionHistory(String email) async {
    try {
      final db = await instance.database;
      return await db.query(
        'transactions',
        where: 'email = ?',
        whereArgs: [email],
        orderBy: 'date DESC',
      );
    } catch (e) {
      debugPrint("Error fetching transaction history: $e");
      return [];
    }
  }

  Future<bool> verifyRecipient({
    required String email,
    required String firstName,
    required String lastName,
  }) async {
    final db = await instance.database;
    final res = await db.query(
      'users',
      where:
          'LOWER(email) = ? AND LOWER(first_name) = ? AND LOWER(last_name) = ?',
      whereArgs: [
        email.toLowerCase(),
        firstName.toLowerCase(),
        lastName.toLowerCase(),
      ],
    );
    return res.isNotEmpty;
  }

  Future<bool> transferMoney({
    required String senderEmail,
    required String receiverEmail,
    required double amount,
  }) async {
    final db = await instance.database;

    return await db
        .transaction((txn) async {
          final senderRes = await txn.query(
            'users',
            columns: ['balance', 'first_name', 'last_name'],
            where: 'email = ?',
            whereArgs: [senderEmail],
          );

          if (senderRes.isEmpty) return false;
          double senderBalance = (senderRes.first['balance'] as num).toDouble();

          if (senderBalance < amount) {
            return false;
          }

          final receiverRes = await txn.query(
            'users',
            columns: ['first_name', 'last_name'],
            where: 'email = ?',
            whereArgs: [receiverEmail],
          );
          if (receiverRes.isEmpty) return false;

          String senderFullName =
              "${senderRes.first['first_name']} ${senderRes.first['last_name']}";
          String receiverFullName =
              "${receiverRes.first['first_name']} ${receiverRes.first['last_name']}";

          await txn.rawUpdate(
            'UPDATE users SET balance = balance - ? WHERE email = ?',
            [amount, senderEmail],
          );

          await txn.rawUpdate(
            'UPDATE users SET balance = balance + ? WHERE email = ?',
            [amount, receiverEmail],
          );

          final now = DateTime.now().toIso8601String();

          await txn.insert('transactions', {
            'email': senderEmail,
            'title': 'Sent to $receiverFullName',
            'type': 'Transfer Out',
            'amount': amount,
            'date': now,
          });

          await txn.insert('transactions', {
            'email': receiverEmail,
            'title': 'Received from $senderFullName',
            'type': 'Transfer In',
            'amount': amount,
            'date': now,
          });

          return true;
        })
        .catchError((e) {
          debugPrint("Transfer process exception: $e");
          return false;
        });
  }

  Future<String> getFormattedUserBalance(String email) async {
    final db = await instance.database;

    final List<Map<String, dynamic>> result = await db.query(
      'users',
      columns: ['balance'],
      where: 'email = ?',
      whereArgs: [email],
    );

    double rawBalance = 0.0;
    if (result.isNotEmpty && result.first['balance'] != null) {
      rawBalance = (result.first['balance'] as num).toDouble();
    }

    final balanceFormatter = NumberFormat("#,##0.00", "en_US");
    return balanceFormatter.format(rawBalance);
  }

  Future<String> changeUserPassword({
    required String email,
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final db = await instance.database;

      final res = await db.query(
        'users',
        columns: ['password'],
        where: 'LOWER(email) = ? AND password = ?',
        whereArgs: [email.toLowerCase(), currentPassword],
      );

      if (res.isEmpty) {
        return "Incorrect current password.";
      }

      int rowsAffected = await db.update(
        'users',
        {'password': newPassword},
        where: 'LOWER(email) = ?',
        whereArgs: [email.toLowerCase()],
      );

      return rowsAffected > 0
          ? "Success"
          : "Failed to record your new password updates.";
    } catch (e) {
      debugPrint("Database exception at password modifier: $e");
      return "A secure database storage error occurred.";
    }
  }
}
