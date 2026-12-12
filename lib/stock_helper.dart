import 'package:sqflite/sqflite.dart';
import 'db_helper.dart';

class StockHelper{
  static final StockHelper instance=StockHelper.internal();
  StockHelper.internal();

  Future<List<Product>> deductedStockAfterSale(List<Product> cartItems)async{
    final db=await DbHelper.instance.database;
    final today=DateTime.now().toIso8601String().substring(0,10);
    final List<Product> newlyEmpty=[];
    
    await db.transaction((txn) async{
      for (final item in cartItems){
        final newStock=(item.stock-item.qty).clamp(0,999999);

        await txn.update(
          'products',
          {'stock':newStock},
          where:'id=?',
          whereArgs:[item.id],
        );

        if (newStock==0){
          newlyEmpty.add(item);
          await txn.insert(
            'out_of_stock_log',
            {
              'product_code':item.code,
              'product_name':item.name,
              'depleted_date':today,
            },
            conflictAlgorithm:ConflictAlgorithm.ignore,
          );vs
        }
      }

    });

    return newEmpty;
  }

  Future<void>restockProduct(Product, product, int addedQty)async{
    final db=await DbHelper.instance.database;
    final updatedStock=product.stock+addedQty;

    await db.update(
      'products',
      {'stock':updatedStock},
      where:'id=?',
      whereArgs:[product.id],
    );

    if (updatedStock>0){
      await db.delete(
        'out_of_stock_log',
        where:'product_code=?',
        whereArgs:[product.code],
      );
    }
  }

  Future<List>>getTodayEmptyStocks()async{
    final db=await DbHelper.instance.database;
    final today=DateTime.now().toIso8601String().substring(0,10);

    return await db.query(
      'out_of_stock_log',
      where:'depleted_date=?',
      whereArgs:[today],
      orderBy:'id DESC',
    );
  }
}