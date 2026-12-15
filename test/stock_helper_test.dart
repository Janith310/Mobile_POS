import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:flutter_application_1/db_helper.dart';
import 'package:flutter_application_1/stock_helper.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory=databaseFactoryFfi;

  });

  setUp(() async {
    final db = await DbHelper.instance.database;
    await db.delete('products');
    await db.delete('out_of_stock_log');
  });

  tearDownAll(() async {
    await DbHelper.instance.resetForTest();
  });

  group('StockHelper Unit Tests', () {
    test('deductStockAfterSale reduces stock and logs items that reach 0',
        () async {
      // 1. Arrange: Insert two products (one will remain in stock, one will hit 0)
      final milkId = await DbHelper.instance.insertProduct(
        Product(code: '101', name: 'Fresh Milk 1L', price: 450.0, stock: 10),
      );
      final breadId = await DbHelper.instance.insertProduct(
        Product(code: '102', name: 'White Bread', price: 180.0, stock: 3),
      );

      final cart = [
        Product(
            id: milkId,
            code: '101',
            name: 'Fresh Milk 1L',
            price: 450.0,
            stock: 10,
            qty: 4),
        Product(
            id: breadId,
            code: '102',
            name: 'White Bread',
            price: 180.0,
            stock: 3,
            qty: 3),
      ];

      
      final newlyEmpty = await StockHelper.instance.deductStockAfterSale(cart);

      
      expect(newlyEmpty.length, 1);
      expect(newlyEmpty.first.code, '102');

      final updatedProducts = await DbHelper.instance.getAllProducts();
      final milk = updatedProducts.firstWhere((p) => p.code == '101');
      final bread = updatedProducts.firstWhere((p) => p.code == '102');

      expect(milk.stock, 6);
      expect(bread.stock, 0);

      final emptyReport = await StockHelper.instance.getTodayEmptyStocks();
      expect(emptyReport.length, 1);
      expect(emptyReport.first['product_code'], '102');
      expect(emptyReport.first['product_name'], 'White Bread');
    });

    test('restockProduct adds inventory and clears item from out_of_stock_log',
        () async {
      final teaId = await DbHelper.instance.insertProduct(
        Product(code: '103', name: 'Ceylon Tea', price: 350.0, stock: 2),
      );
      final depletedItem = Product(
        id: teaId,
        code: '103',
        name: 'Ceylon Tea',
        price: 350.0,
        stock: 2,
        qty: 2,
      );

      await StockHelper.instance.deductStockAfterSale([depletedItem]);
      expect((await StockHelper.instance.getTodayEmptyStocks()).length, 1);

      // 2. Act: Restock 15 units
      depletedItem.stock = 0;
      await StockHelper.instance.restockProduct(depletedItem, 15);

      // 3. Assert: Stock is 15 and item is removed from today's empty stock log
      final products = await DbHelper.instance.getAllProducts();
      expect(products.first.stock, 15);
      expect(await StockHelper.instance.getTodayEmptyStocks(), isEmpty);
    });
  });
}