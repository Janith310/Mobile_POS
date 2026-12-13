import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:flutter_application_1/db_helper.dart';
import 'package:flutter_application_1/stock_helper.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;

  });

  setUp(() async {
    final db = await DbHelper.instance.database;
    await db.delete('products');
    await db.delete('out_of_stock_log');
  });

  tearDownAll(() async {
    await DbHelper.instance.resetForTest();
  });