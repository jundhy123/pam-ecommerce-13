
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'cart_item.dart';

// ID pengguna sementara untuk pengujian keranjang WFASH
const String wfashUserId = 'wfash_guest';

class CartDatabase {
  CartDatabase._();

  static final CartDatabase instance = CartDatabase._();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;

    final dbPath = await getDatabasesPath();

    _database = await openDatabase(
      join(dbPath, 'pam_ecommerce_cart.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE cart_items (
            user_id TEXT NOT NULL,
            product_id INTEGER NOT NULL,
            name TEXT NOT NULL,
            price INTEGER NOT NULL,
            qty INTEGER NOT NULL,
            PRIMARY KEY (user_id, product_id)
          )
        ''');
      },
    );

    return _database!;
  }

  // Mengambil semua produk dalam keranjang pengguna
  Future<List<CartItem>> getItems(String userId) async {
    final db = await database;

    final rows = await db.query(
      'cart_items',
      where: 'user_id = ?',
      whereArgs: [userId],
    );

    return rows.map(CartItem.fromMap).toList();
  }

  // Menambahkan produk ke keranjang
  Future<void> add(String userId, CartItem item) async {
    final db = await database;

    final existing = await db.query(
      'cart_items',
      where: 'user_id = ? AND product_id = ?',
      whereArgs: [userId, item.productId],
    );

    if (existing.isEmpty) {
      await db.insert('cart_items', item.toMap(userId));
    } else {
      final currentQty = existing.first['qty'] as int;

      await db.update(
        'cart_items',
        {'qty': currentQty + item.qty},
        where: 'user_id = ? AND product_id = ?',
        whereArgs: [userId, item.productId],
      );
    }
  }

  // Mengubah jumlah produk
  Future<void> updateQty(
    String userId,
    int productId,
    int qty,
  ) async {
    final db = await database;

    if (qty <= 0) {
      await remove(userId, productId);
      return;
    }

    await db.update(
      'cart_items',
      {'qty': qty},
      where: 'user_id = ? AND product_id = ?',
      whereArgs: [userId, productId],
    );
  }

  // Menghapus satu produk dari keranjang
  Future<void> remove(String userId, int productId) async {
    final db = await database;

    await db.delete(
      'cart_items',
      where: 'user_id = ? AND product_id = ?',
      whereArgs: [userId, productId],
    );
  }

  // Mengosongkan seluruh keranjang pengguna
  Future<void> clear(String userId) async {
    final db = await database;

    await db.delete(
      'cart_items',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }
}
