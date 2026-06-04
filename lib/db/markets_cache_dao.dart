import 'package:crytoapp/models/Cryptocurrency.dart';
import 'package:crytoapp/db/app_database.dart';

import 'package:sqflite/sqflite.dart';

class MarketsCacheDao {
  Future<void> clearMarketsCache() async {
    final db = await AppDatabase.instance.database;
    if (db == null) return; // Skip on Web (Edge)
    await db.delete('markets_cache');
  }

  Future<void> insertMarketsCache(List<CryptoCurrency> markets) async {
    final db = await AppDatabase.instance.database;
    if (db == null) return; // Skip on Web (Edge)

    final batch = db.batch();

    for (final m in markets) {
      batch.insert(
        'markets_cache',
        {
          'id': m.id,
          'symbol': m.symbol,
          'name': m.name,
          'image': m.image,
          'currentPrice': m.currentPrice,
          'marketCap': m.marketCap,
          'marketCapRank': m.marketCapRank,
          'priceChangePercentage24': m.priceChangePercentage24,
          'circulatingSupply': m.circulatingSupply,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
  }

  Future<List<CryptoCurrency>> getMarketsCache() async {
    final db = await AppDatabase.instance.database;
    if (db == null) return []; // Return empty list on Web (Edge)

    final rows = await db.query('markets_cache');

    return rows.map((map) {
      return CryptoCurrency(
        id: map['id'] as String?,
        symbol: map['symbol'] as String?,
        name: map['name'] as String?,
        image: map['image'] as String?,
        currentPrice: ((map['currentPrice'] ?? 0) as num).toDouble(),
        marketCap: ((map['marketCap'] ?? 0) as num).toDouble(),
        marketCapRank: ((map['marketCapRank'] ?? 0) as num).toInt(),
        priceChangePercentage24:
            ((map['priceChangePercentage24'] ?? 0) as num).toDouble(),
        circulatingSupply: ((map['circulatingSupply'] ?? 0) as num).toDouble(),
      );
    }).toList();
  }
}
