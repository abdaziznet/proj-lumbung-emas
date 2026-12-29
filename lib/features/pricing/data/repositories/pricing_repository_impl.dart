import 'package:dartz/dartz.dart';
import 'package:lumbungemas/core/errors/failures.dart';
import 'package:lumbungemas/features/pricing/data/datasources/pricing_local_datasource.dart';
import 'package:lumbungemas/features/pricing/data/models/daily_price_model.dart';
import 'package:lumbungemas/features/pricing/domain/entities/daily_price.dart';
import 'package:lumbungemas/features/pricing/domain/repositories/pricing_repository.dart';

class PricingRepositoryImpl implements PricingRepository {
  PricingRepositoryImpl({required PricingLocalDataSource localDataSource})
    : _localDataSource = localDataSource;

  final PricingLocalDataSource _localDataSource;

  @override
  Future<Either<Failure, List<DailyPrice>>> getCurrentPrices(
    String userId,
  ) async {
    try {
      final models = await _localDataSource.getCurrentPrices(userId);
      return Right(models.map((model) => model.toEntity()).toList());
    } catch (error) {
      return Left(LocalDatabaseFailure(message: error.toString()));
    }
  }

  @override
  Future<Either<Failure, List<DailyPrice>>> getPriceHistory({
    required String userId,
    required String brand,
    required String metalType,
    DateTime? from,
    DateTime? to,
  }) async {
    try {
      final models = await _localDataSource.getCurrentPrices(userId);
      final result =
          models
              .where((model) {
                if (model.brand.toLowerCase() != brand.toLowerCase() ||
                    model.metalType.toLowerCase() != metalType.toLowerCase()) {
                  return false;
                }
                if (from != null &&
                    model.priceDate < from.millisecondsSinceEpoch) {
                  return false;
                }
                if (to != null && model.priceDate > to.millisecondsSinceEpoch) {
                  return false;
                }
                return true;
              })
              .map((model) => model.toEntity())
              .toList()
            ..sort((a, b) => b.priceDate.compareTo(a.priceDate));
      return Right(result);
    } catch (error) {
      return Left(LocalDatabaseFailure(message: error.toString()));
    }
  }

  @override
  Future<Either<Failure, DailyPrice>> updatePrice({
    required String userId,
    required DailyPrice price,
  }) async {
    try {
      final model = DailyPriceModel.fromEntity(price);
      final saved = await _localDataSource.savePrice(userId, model);
      return Right(saved.toEntity());
    } catch (error) {
      return Left(LocalDatabaseFailure(message: error.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deletePrice({
    required String userId,
    required String brand,
    required String metalType,
  }) async {
    try {
      await _localDataSource.deletePrice(
        userId: userId,
        brand: brand,
        metalType: metalType,
      );
      return const Right(null);
    } catch (error) {
      return Left(LocalDatabaseFailure(message: error.toString()));
    }
  }
}
