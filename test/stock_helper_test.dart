import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:flutter_application_1/db_helper.dart';
import 'package:flutter_application_1/stock_helper.dart';

void main() {
  // Initialize FFI once for desktop VM SQLite execution
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });