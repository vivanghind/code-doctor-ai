import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'dart:async';

class DBHelper {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await initDb();
    return _database!;
  }
  static Future<void> clearDatabase() async {
    final db = await database;
    await db.delete('user');
    await db.delete('orders');
  }
  static Future<Database> initDb() async {
    String path = join(await getDatabasesPath(), 'app.db');
    return openDatabase(
      path,
      version: 3,  // Update the version if schema changes
      onCreate: (db, version) async {
        await db.execute(
            '''
          CREATE TABLE user(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            first_name TEXT,
            last_name TEXT,
            email TEXT,
            token TEXT,
            resetmobile TEXT
          )
          '''
        );

        await db.execute(
            '''
          CREATE TABLE orders(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            order_id TEXT UNIQUE,
            order_data TEXT
          )
          '''
        );
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute("ALTER TABLE user ADD COLUMN first_name TEXT");
        }
      },
    );
  }

  // Save user data
  static Future<int> saveUser(Map<String, dynamic> userData) async {
    final db = await database;
    return await db.insert(
      'user',
      userData,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Save order data
  static Future<int> saveOrder(String orderId, String orderData) async {
    final db = await database;
    return await db.insert(
      'orders',
      {'order_id': orderId, 'order_data': orderData},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
  static Future<void> saveAllOrders(List<Map<String, String>> orders) async {
    final db = await database;
    final batch = db.batch();
    for (var order in orders) {
      batch.insert(
        'orders',
        {'order_id': order['orderNumber']!, 'order_data': order['order_data']!},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }
  // Fetch user data
  static Future<Map<String, dynamic>?> getUser() async {
    final db = await database;
    final result = await db.query('user');
    if (result.isNotEmpty) {
      return result.first;
    }
    return null;
  }

  // Fetch order details by order ID
  static Future<Map<String, dynamic>?> getOrder(String orderId) async {
    final db = await database;
    final result = await db.query('orders', where: 'order_id = ?', whereArgs: [orderId]);
    if (result.isNotEmpty) {
      return result.first;
    }
    return null;
  }
  static Future<List<Map<String, dynamic>>> getAllOrders() async {
    final db = await database;
    return await db.query('orders');
  }
  static Future<int> updateOrder(String orderId, String updatedOrderData) async {
    final db = await database;
    return await db.update(
      'orders',
      {'order_data': updatedOrderData},
      where: 'order_id = ?',
      whereArgs: [orderId],
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
  // Delete user data
  static Future<void> deleteUser() async {
    final db = await database;
    await db.delete('user');
  }
}
