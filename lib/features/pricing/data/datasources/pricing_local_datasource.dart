import 'package:sqflite/sqflite.dart';
import 'package:lumbungemas/core/data/local_app_database.dart';
import 'package:lumbungemas/features/pricing/data/models/daily_price_model.dart';

abstract interface class PricingLocalDataSource {
  Future<List<DailyPriceModel>> getCurrentPrices(String userId);
  Future<DailyPriceModel> savePrice(String userId, DailyPriceModel model);
  Future<void> deletePrice({
    required String userId,
    required String brand,
    required String metalType,
  });
}

class PricingLocalDataSourceImpl implements PricingLocalDataSource {
  PricingLocalDataSourceImpl(this._database);

  final LocalAppDatabase _database;

  @override
  Future<List<DailyPriceModel>> getCurrentPrices(String userId) async {
    final rows = await (await _database.database).query(
      'daily_prices',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'price_date DESC',
    );
    return rows.map(DailyPriceModel.fromDatabaseMap).toList();
  }

  @override
  Future<DailyPriceModel> savePrice(
    String userId,
    DailyPriceModel model,
  ) async {
    final db = await _database.database;
    final matches = await db.query(
      'daily_prices',
      columns: ['price_id', 'brand', 'created_at'],
      where:
          'user_id = ? AND lower(brand) = lower(?) AND lower(metal_type) = lower(?)',
      whereArgs: [userId, model.brand, model.metalType],
      limit: 1,
    );
    final normalized = matches.isEmpty
        ? model
        : model.copyWith(
            priceId: matches.first['price_id']! as String,
            brand: matches.first['brand']! as String,
            createdAt: matches.first['created_at']! as int,
          );
    await db.insert(
      'daily_prices',
      normalized.toDatabaseMap(userId: userId),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return normalized;
  }

  @override
  Future<void> deletePrice({
    required String userId,
    required String brand,
    required String metalType,
  }) async {
    await (await _database.database).delete(
      'daily_prices',
      where:
          'user_id = ? AND lower(brand) = lower(?) AND lower(metal_type) = lower(?)',
      whereArgs: [userId, brand, metalType],
    );
  }
}
