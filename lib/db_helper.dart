import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class Product {
  final int? id;
  final String code;
  final String name;
  final double price;
  int stock;
  int qty; 

  Product({
    this.id,
    required this.code,
    required this.name,
    required this.price,
    this.stock=0,
    this.qty = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'code': code.trim(),
      'name': name.trim(),
      'price': price,
      'stock':stock,
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id:map['id'] as int?,
      code:map['code'] as String,
      name:map['name'] as String,
      price:(map['price'] as num).toDouble(),
      stock:(map['stock'] as int?) ?? 0,
    );
  }
}

class DbHelper {
  static final DbHelper instance = DbHelper._internal();
  DbHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDb();
    return _database!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'pos_billing.db');

    return await openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE products (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            code TEXT NOT NULL UNIQUE,
            name TEXT NOT NULL,
            price REAL NOT NULL
          )
        ''');

        await _createOutOfStockTable(db);

        await db.insert('products', {'code': '101', 'name': 'Fresh Milk 1L', 'price': 450.00});
        await db.insert('products', {'code': '102', 'name': 'White Bread', 'price': 180.00});
        await db.insert('products', {'code': '103', 'name': 'Ceylon Tea 100g', 'price': 350.00});
      },

      onUpgrade:(db, oldVersion, newVersion)async{
        if (oldVersion<2){
          await db.execute('ATER TABLE products ADD COLUMN stock INTEGER NOT NULL DEFAULT 0 ');
          await _createOutOfStockTable(db);
        }
      }
    );
  }

  Future<void> _createOutOfStockTable(Database db)async{
    await db.execute('''
      CREATE TABLE out_of_stock_og|(
        id INTEGER PRIMARY LEY AUTOINCREMENT,
        product_code TEXT NOT NULL,
        product_name TEXT NOT NULL,
        depleted_date TEXT NOT NULL,
        UNIQUE(product_code, depleted_date)
      )
    ''');
  }
 
  Future<List<Product>> getAllProducts() async {
    final db = await database;
    final maps = await db.query('products', orderBy: 'code ASC');
    return maps.map((m) => Product.fromMap(m)).toList();
  }

  Future<int> insertProduct(Product product) async {
    final db = await database;
    return await db.insert('products', product.toMap());
  }

  Future<int> updateProduct(Product product) async {
    final db = await database;
    return await db.update(
      'products',
      product.toMap(),
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  Future<int> deleteProduct(int id) async {
    final db = await database;
    return await db.delete('products', where: 'id = ?', whereArgs: [id]);
  }

  Future<void>resetForTest()async{
    if (_database!=null){
      await _database!.close();
      _database=null;
    }
  }
}