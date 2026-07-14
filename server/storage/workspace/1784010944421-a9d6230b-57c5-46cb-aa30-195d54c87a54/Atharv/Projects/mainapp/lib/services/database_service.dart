import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/user_model.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  /// **✅ Get Database Instance**
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  /// **✅ Initialize Database**
  Future<Database> _initDB() async {
    String path = join(await getDatabasesPath(), 'app_data.db');
    return await openDatabase(
      path,
      version: 1, // Keeping version 1 as it's a new DB
      onCreate: (db, version) async {
        await _createTables(db);
      },
    );
  }

  /// **✅ Create Tables**
  Future<void> _createTables(Database db) async {
    // **User Table**
    await db.execute('''
      CREATE TABLE user (
        id INTEGER PRIMARY KEY,
        username TEXT NOT NULL,
        token TEXT NOT NULL,
        new_product_creation INTEGER NOT NULL,
        existing_product_edit INTEGER NOT NULL
      )
    ''');

    // **Product SO Table**
    await db.execute('''
      CREATE TABLE product_so (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        product_no TEXT NOT NULL,
        company_id TEXT NOT NULL,
        category_id TEXT NOT NULL,
        product_name TEXT NOT NULL,
        is_confirm INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // **Product Details SO Table**
    await db.execute('''
      CREATE TABLE product_details_so (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        product_no TEXT NOT NULL,
        product_name TEXT NOT NULL,
        color_id TEXT NOT NULL,
        color_code TEXT NOT NULL,
        size_id TEXT NOT NULL,
        size_code TEXT NOT NULL,
        purchase_rate TEXT NOT NULL,
        selling_rate TEXT NOT NULL,
        roll_quantity TEXT NOT NULL,
        is_confirm INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  // ────────────────────────────────────────────────────────────────────────────────
  // 🚀 **USER TABLE FUNCTIONS**
  // ────────────────────────────────────────────────────────────────────────────────

  /// **✅ Check if User is Logged In**
  Future<bool> isUserLoggedIn() async {
    final db = await instance.database;
    List<Map<String, dynamic>> users = await db.query('user');
    return users.isNotEmpty;
  }

  /// **✅ Insert User Data**
  Future<void> insertUser(UserModel user) async {
    final db = await instance.database;
    await db.insert(
      'user',
      user.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    print("✅ User inserted into `user` table");
  }

  /// **✅ Get User Data**
  Future<UserModel?> getUser() async {
    final db = await instance.database;
    List<Map<String, dynamic>> users = await db.query('user');

    if (users.isNotEmpty) {
      return UserModel.fromMap(users.first);
    }
    return null;
  }

  /// **✅ Logout User**
  Future<void> logoutUser() async {
    final db = await instance.database;
    await db.delete('user');
    print("✅ User logged out and removed from `user` table");
  }

  // ────────────────────────────────────────────────────────────────────────────────
  // 🚀 **PRODUCT SO TABLE FUNCTIONS**
  // ────────────────────────────────────────────────────────────────────────────────

  /// **✅ Insert Product into `product_so`**
  Future<void> insertProductSo({
    required String productNo,
    required String companyId,
    required String categoryId,
    required String productName,
    required bool isConfirm,
  }) async {
    final db = await instance.database;
    await db.insert(
      'product_so',
      {
        'product_no': productNo,
        'company_id': companyId,
        'category_id': categoryId,
        'product_name': productName,
        'is_confirm': isConfirm ? 1 : 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    print("✅ Product inserted into `product_so`");
  }

  /// **✅ Fetch All Products from `product_so`**
  Future<List<Map<String, dynamic>>> fetchAllProductsSo() async {
    final db = await instance.database;
    return await db.query('product_so');
  }

  /// **✅ Fetch Product by Product No**
  Future<Map<String, dynamic>?> fetchProductByNo(String productNo) async {
    final db = await instance.database;
    List<Map<String, dynamic>> result = await db
        .query('product_so', where: 'product_no = ?', whereArgs: [productNo]);

    return result.isNotEmpty ? result.first : null;
  }

  /// **✅ Delete Product from `product_so`**
  Future<void> deleteProductSo(String productNo) async {
    final db = await instance.database;
    await db
        .delete('product_so', where: 'product_no = ?', whereArgs: [productNo]);
    print("❌ Product deleted from `product_so`");
  }

  // ────────────────────────────────────────────────────────────────────────────────
  // 🚀 **PRODUCT DETAILS SO TABLE FUNCTIONS**
  // ────────────────────────────────────────────────────────────────────────────────

  /// **✅ Insert Product Details into `product_details_so`**
  Future<void> insertProductDetailsSo({
    required String productNo,
    required String colorId,
    required String colorCode,
    required String sizeId,
    required String sizeCode,
    required String purchaseRate,
    required String sellingRate,
    required String rollQuantity,
    required bool isConfirm,
  }) async {
    final db = await database;

    await db.transaction((txn) async {
      await txn.insert(
        'product_details_so',
        {
          'product_no': productNo,
          'color_id': colorId,
          'color_code': colorCode,
          'size_id': sizeId,
          'size_code': sizeCode,
          'purchase_rate': purchaseRate.isNotEmpty ? purchaseRate : "0",
          'selling_rate': sellingRate.isNotEmpty ? sellingRate : "0",
          'roll_quantity': rollQuantity.isNotEmpty ? rollQuantity : "0",
          'is_confirm': isConfirm ? 1 : 0,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    });

    print("✅ Product details inserted into `product_details_so`");
  }

  /// **✅ Fetch All Product Details**
  Future<List<Map<String, dynamic>>> fetchAllProductDetails() async {
    final db = await database;
    return await db.rawQuery('SELECT * FROM product_details_so');
  }

  /// **✅ Fetch Product Details by Product No**
  Future<List<Map<String, dynamic>>> fetchProductDetailsByNo(
      String productNo) async {
    final db = await instance.database;

    // ✅ Ensure latest data is fetched
    await db.rawQuery("PRAGMA wal_checkpoint(FULL);");
    await Future.delayed(Duration(milliseconds: 300)); // Allow DB commit time

    List<Map<String, dynamic>> results = await db.query(
      'product_details_so',
      where: 'product_no = ?',
      whereArgs: [productNo],
    );

    print("✅ Fetching Updated Product Details: $results");
    return results;
  }

  /// **✅ Update Product Details (is_confirm field only)**
  Future<void> updateProductDetails({
    required String productNo,
    required bool isConfirm,
  }) async {
    final db = await instance.database;
    await db.update(
      'product_details_so',
      {'is_confirm': isConfirm ? 1 : 0},
      where: 'product_no = ?',
      whereArgs: [productNo],
    );
    print("✅ Product details updated in `product_details_so`");
  }

  /// **✅ Delete Product Details by Product No**
  Future<void> deleteProductDetails(String productNo) async {
    final db = await database;

    await db.transaction((txn) async {
      await txn.delete('product_details_so',
          where: 'product_no = ?', whereArgs: [productNo]);
    });

    print("❌ Product details deleted from `product_details_so`");
  }

  /// **✅ Update Product Details (PR, SR, Roll Quantity) in SQLite**
  Future<void> updateProductDetailsValue({
    required String productNo,
    required String colorId,
    required String sizeId,
    required String purchaseRate,
    required String sellingRate,
    required String rollQuantity,
  }) async {
    final db = await database;

    await db.transaction((txn) async {
      int result = await txn.update(
        'product_details_so',
        {
          'purchase_rate': purchaseRate.isNotEmpty ? purchaseRate : "0",
          'selling_rate': sellingRate.isNotEmpty ? sellingRate : "0",
          'roll_quantity': rollQuantity.isNotEmpty ? rollQuantity : "0",
        },
        where: 'product_no = ? AND color_id = ? AND size_id = ?',
        whereArgs: [productNo, colorId, sizeId],
      );

      if (result > 0) {
        print(
            "✅ SQLite Update Success: PR=$purchaseRate, SR=$sellingRate, Roll=$rollQuantity");
      } else {
        print("❌ SQLite Update Failed: No matching row found! Check IDs.");
      }
    });
  }

  /// **🔹 Delete a specific product detail from SQLite**
  Future<void> deleteProductDetailByAttributes({
    required String productNo,
    required String colorCode,
    required String sizeCode,
  }) async {
    final db = await database;

    await db.transaction((txn) async {
      await txn.delete(
        'product_details_so',
        where: 'product_no = ? AND color_code = ? AND size_code = ?',
        whereArgs: [productNo, colorCode, sizeCode],
      );
    });

    print("❌ Product Row Deleted: $productNo - $colorCode - $sizeCode");
  }

  /// **✅ Update Product Name in SQLite**
  Future<void> updateProductName({
    required String productNo,
    required String productName,
  }) async {
    final db = await database;

    await db.transaction((txn) async {
      int result = await txn.update(
        'product_details_so', // ✅ Table where Product Name is stored
        {'product_name': productName},
        where: 'product_no = ?',
        whereArgs: [productNo],
      );

      if (result > 0) {
        print("✅ Product Name Updated in SQLite: $productName");
      } else {
        print("❌ Failed to Update Product Name! Product No: $productNo");
      }
    });
  }
}
