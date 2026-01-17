import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() {
    return _instance;
  }

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'shop_database.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE cart_items(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        product_id INTEGER NOT NULL,
        title TEXT NOT NULL,
        price REAL NOT NULL,
        quantity INTEGER NOT NULL DEFAULT 1,
        image TEXT
      )
    ''');
  }

  // Insert cart item
  Future<int> insertCartItem(Map<String, dynamic> cartItem) async {
    Database db = await database;

    // Check if item already exists
    List<Map<String, dynamic>> existing = await db.query(
      'cart_items',
      where: 'product_id = ?',
      whereArgs: [cartItem['product_id']],
    );

    if (existing.isNotEmpty) {
      // Update quantity if item exists
      int currentQuantity = existing[0]['quantity'] as int;
      return await db.update(
        'cart_items',
        {'quantity': currentQuantity + 1},
        where: 'product_id = ?',
        whereArgs: [cartItem['product_id']],
      );
    } else {
      // Insert new item
      return await db.insert('cart_items', cartItem);
    }
  }

  // Get all cart items
  Future<List<Map<String, dynamic>>> getCartItems() async {
    Database db = await database;
    return await db.query('cart_items');
  }

  // Update cart item quantity
  Future<int> updateCartItemQuantity(int productId, int quantity) async {
    Database db = await database;
    if (quantity <= 0) {
      return await deleteCartItem(productId);
    }
    return await db.update(
      'cart_items',
      {'quantity': quantity},
      where: 'product_id = ?',
      whereArgs: [productId],
    );
  }

  // Delete cart item
  Future<int> deleteCartItem(int productId) async {
    Database db = await database;
    return await db.delete(
      'cart_items',
      where: 'product_id = ?',
      whereArgs: [productId],
    );
  }

  // Clear all cart items
  Future<int> clearCart() async {
    Database db = await database;
    return await db.delete('cart_items');
  }

  // Get cart item count
  Future<int> getCartItemCount() async {
    Database db = await database;
    var result =
        await db.rawQuery('SELECT SUM(quantity) as total FROM cart_items');
    int? count = result[0]['total'] as int?;
    return count ?? 0;
  }

  // Get total price
  Future<double> getTotalPrice() async {
    Database db = await database;
    var result = await db
        .rawQuery('SELECT SUM(price * quantity) as total FROM cart_items');
    double? total = result[0]['total'] as double?;
    return total ?? 0.0;
  }
}
