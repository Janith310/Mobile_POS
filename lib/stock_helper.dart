import 'package:sqflite/sqflite.dart';
import 'db_helper.dart';

class StockHelper{
  static final StockHelper instance=StockHelper.internal();
  StockHelper.internal();

  Future<List<Product>> deductedStockAfterSale(List<Product> cartItems)async{
    final db=await DbHelper.instance.database;
    final today=DateTime.now().toIso8601String().subString(0,10);
    final List<Product> newlyEmpty=[];
    
    await db.transaction((txn) async{
      for (final item in cartItems){
        final newStock=(item.stock-item.qty).clamp(0,999999);

        await txn.update(
          'products',
          {'stock:newStock'},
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
            confictAlgorithm:ConflictAlgorithm.ignore,
          );
        }
      }

    });

    return newEmpty;
  }
}