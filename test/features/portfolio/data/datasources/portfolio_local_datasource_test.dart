import 'package:flutter_test/flutter_test.dart';
import 'package:lumbungemas/core/data/local_app_database.dart';
import 'package:lumbungemas/features/portfolio/data/datasources/portfolio_local_datasource.dart';
import 'package:lumbungemas/features/portfolio/data/models/metal_asset_model.dart';
import 'package:lumbungemas/features/pricing/data/datasources/pricing_local_datasource.dart';
import 'package:lumbungemas/features/pricing/data/models/daily_price_model.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late LocalAppDatabase database;
  late PortfolioLocalDataSource portfolio;
  late PricingLocalDataSource pricing;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() {
    database = LocalAppDatabase(databasePath: inMemoryDatabasePath);
    portfolio = PortfolioLocalDataSourceImpl(database);
    pricing = PricingLocalDataSourceImpl(database);
  });

  tearDown(() async => database.close());

  test(
    'persists transactions and scopes reads and deletes to one UID',
    () async {
      await portfolio.saveTransaction(_transaction('a', 'tx-a'));
      await portfolio.saveTransaction(_transaction('b', 'tx-b'));

      expect(
        (await portfolio.getPortfolio('a')).map((item) => item.transactionId),
        ['tx-a'],
      );
      await portfolio.deleteTransaction('a', 'tx-a');
      expect(await portfolio.getPortfolio('a'), isEmpty);
      expect((await portfolio.getPortfolio('b')).single.transactionId, 'tx-b');
    },
  );

  test('price upsert recalculates summary for the same account', () async {
    await portfolio.saveTransaction(_transaction('a', 'tx-a'));
    await pricing.savePrice('a', _price('Antam', 1500));
    var summary = await portfolio.getPortfolioSummary('a');
    expect(summary.totalAssetsValue, 3000);
    expect(summary.totalInvested, 2000);

    await pricing.savePrice('a', _price('ANTAM', 1750));
    summary = await portfolio.getPortfolioSummary('a');
    expect(summary.totalAssetsValue, 3500);
    expect((await pricing.getCurrentPrices('a')).length, 1);
    expect(await pricing.getCurrentPrices('b'), isEmpty);
  });

  test('deleting local data removes only selected account rows', () async {
    await portfolio.saveTransaction(_transaction('a', 'tx-a'));
    await portfolio.saveTransaction(_transaction('b', 'tx-b'));
    await pricing.savePrice('a', _price('Antam', 1500));
    await pricing.savePrice('b', _price('Antam', 1700));

    await database.deleteUserData('a');
    expect(await portfolio.getPortfolio('a'), isEmpty);
    expect(await pricing.getCurrentPrices('a'), isEmpty);
    expect((await portfolio.getPortfolio('b')).single.transactionId, 'tx-b');
    expect((await pricing.getCurrentPrices('b')).single.sellPrice, 1700);
  });
}

MetalAssetModel _transaction(String userId, String id) => MetalAssetModel(
  transactionId: id,
  userId: userId,
  brand: 'Antam',
  metalType: 'GOLD',
  weightGram: 2,
  purchasePricePerGram: 1000,
  totalPurchaseValue: 2000,
  purchaseDate: 100,
  createdAt: 100,
  updatedAt: 100,
);

DailyPriceModel _price(String brand, double sellPrice) => DailyPriceModel(
  priceId: 'price-$brand',
  brand: brand,
  metalType: 'GOLD',
  buyPrice: sellPrice - 100,
  sellPrice: sellPrice,
  priceDate: 200,
  createdAt: 200,
);
