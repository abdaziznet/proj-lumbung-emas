import 'package:sqflite/sqflite.dart';
import 'package:lumbungemas/core/data/local_app_database.dart';
import 'package:lumbungemas/features/portfolio/data/models/metal_asset_model.dart';
import 'package:lumbungemas/features/portfolio/data/models/portfolio_summary_model.dart';

abstract interface class PortfolioLocalDataSource {
  Future<List<MetalAssetModel>> getPortfolio(String userId);
  Future<PortfolioSummaryModel> getPortfolioSummary(String userId);
  Future<MetalAssetModel> saveTransaction(MetalAssetModel model);
  Future<void> deleteTransaction(String userId, String transactionId);
}

class PortfolioLocalDataSourceImpl implements PortfolioLocalDataSource {
  PortfolioLocalDataSourceImpl(this._database);

  final LocalAppDatabase _database;

  @override
  Future<List<MetalAssetModel>> getPortfolio(String userId) async {
    final rows = await (await _database.database).query(
      'transactions',
      where: 'user_id = ? AND is_deleted = 0',
      whereArgs: [userId],
      orderBy: 'purchase_date DESC, created_at DESC',
    );
    return rows.map(MetalAssetModel.fromDatabaseMap).toList();
  }

  @override
  Future<PortfolioSummaryModel> getPortfolioSummary(String userId) async {
    final db = await _database.database;
    final transactionRows = await db.query(
      'transactions',
      where: 'user_id = ? AND is_deleted = 0',
      whereArgs: [userId],
    );
    final priceRows = await db.query(
      'daily_prices',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    final pricesByBrandAndMetal = {
      for (final row in priceRows)
        '${row['brand'].toString().toLowerCase()}|${row['metal_type']}':
            (row['sell_price'] as num).toDouble(),
    };
    final pricesByMetal = <String, double>{};
    for (final row in priceRows) {
      pricesByMetal.putIfAbsent(
        row['metal_type']! as String,
        () => (row['sell_price'] as num).toDouble(),
      );
    }

    var totalInvested = 0.0;
    var totalAssetsValue = 0.0;
    var goldValue = 0.0;
    var silverValue = 0.0;
    for (final row in transactionRows) {
      final asset = MetalAssetModel.fromDatabaseMap(row);
      final marketPrice =
          pricesByBrandAndMetal['${asset.brand.toLowerCase()}|${asset.metalType}'] ??
          pricesByMetal[asset.metalType];
      final currentValue = marketPrice == null || marketPrice <= 0
          ? asset.totalPurchaseValue
          : asset.weightGram * marketPrice;
      totalInvested += asset.totalPurchaseValue;
      totalAssetsValue += currentValue;
      if (asset.metalType.toUpperCase() == 'GOLD') {
        goldValue += currentValue;
      } else if (asset.metalType.toUpperCase() == 'SILVER') {
        silverValue += currentValue;
      }
    }

    final profitLoss = totalAssetsValue - totalInvested;
    final summary = PortfolioSummaryModel(
      userId: userId,
      totalAssetsValue: totalAssetsValue,
      totalInvested: totalInvested,
      totalProfitLoss: profitLoss,
      profitLossPercentage: totalInvested == 0
          ? 0
          : profitLoss / totalInvested * 100,
      goldValue: goldValue,
      silverValue: silverValue,
      totalTransactions: transactionRows.length,
      lastCalculated: DateTime.now().millisecondsSinceEpoch,
    );
    await db.insert(
      'portfolio_summaries',
      summary.toDatabaseMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return summary;
  }

  @override
  Future<MetalAssetModel> saveTransaction(MetalAssetModel model) async {
    if (model.userId.trim().isEmpty) {
      throw ArgumentError.value(model.userId, 'userId', 'must not be empty');
    }
    final row = model.toDatabaseMap()
      ..remove('current_price_per_gram')
      ..remove('current_market_value')
      ..remove('profit_loss')
      ..remove('profit_loss_percentage');
    await (await _database.database).insert(
      'transactions',
      row,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return model;
  }

  @override
  Future<void> deleteTransaction(String userId, String transactionId) async {
    await (await _database.database).update(
      'transactions',
      {'is_deleted': 1, 'updated_at': DateTime.now().millisecondsSinceEpoch},
      where: 'user_id = ? AND transaction_id = ?',
      whereArgs: [userId, transactionId],
    );
  }
}
