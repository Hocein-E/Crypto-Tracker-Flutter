import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class AppDatabase {
  static final AppDatabase instance = AppDatabase._internal();
  AppDatabase._internal();

  static Database? _database;

  Future<Database?> get database async {
    if (kIsWeb) return null; 
    if (_database != null) return _database!;
    _database = await _initDb();
    return _database!;
  }

  Future<Database?> _initDb() async {
    if (kIsWeb) return null;
    try {
      final databasesPath = await getDatabasesPath();
      final path = join(databasesPath, 'crypto_tracker_v2.db'); // Changed name to force fresh start

      return await openDatabase(
        path,
        version: 1,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE markets_cache (
              id TEXT PRIMARY KEY,
              symbol TEXT,
              name TEXT,
              image TEXT,
              currentPrice REAL,
              marketCap REAL,
              marketCapRank INTEGER,
              priceChangePercentage24 REAL,
              circulatingSupply REAL
            );
          ''');
        },
      );
    } catch (e) {
      return null;
    }
  }
}
