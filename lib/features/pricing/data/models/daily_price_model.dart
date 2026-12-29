import 'package:json_annotation/json_annotation.dart';
import 'package:lumbungemas/core/constants/app_constants.dart';
import 'package:lumbungemas/features/pricing/domain/entities/daily_price.dart';

part 'daily_price_model.g.dart';

/// Daily price data model for JSON serialization
@JsonSerializable()
class DailyPriceModel {
  @JsonKey(name: 'price_id')
  final String priceId;

  @JsonKey(name: 'brand')
  final String brand;

  @JsonKey(name: 'metal_type')
  final String metalType;

  @JsonKey(name: 'buy_price')
  final double buyPrice;

  @JsonKey(name: 'sell_price')
  final double sellPrice;

  @JsonKey(name: 'price_date')
  final int priceDate;

  @JsonKey(name: 'created_at')
  final int createdAt;

  @JsonKey(name: 'updated_by')
  final String? updatedBy;

  const DailyPriceModel({
    required this.priceId,
    required this.brand,
    required this.metalType,
    required this.buyPrice,
    required this.sellPrice,
    required this.priceDate,
    required this.createdAt,
    this.updatedBy,
  });

  /// Convert to domain entity
  DailyPrice toEntity() {
    return DailyPrice(
      priceId: priceId,
      brand: brand,
      metalType: MetalType.fromString(metalType),
      buyPrice: buyPrice,
      sellPrice: sellPrice,
      priceDate: DateTime.fromMillisecondsSinceEpoch(priceDate),
      createdAt: DateTime.fromMillisecondsSinceEpoch(createdAt),
      updatedBy: updatedBy,
    );
  }

  /// Create from domain entity
  factory DailyPriceModel.fromEntity(DailyPrice entity) {
    return DailyPriceModel(
      priceId: entity.priceId,
      brand: entity.brand,
      metalType: entity.metalType.apiValue,
      buyPrice: entity.buyPrice,
      sellPrice: entity.sellPrice,
      priceDate: entity.priceDate.millisecondsSinceEpoch,
      createdAt: entity.createdAt.millisecondsSinceEpoch,
      updatedBy: entity.updatedBy,
    );
  }

  /// JSON serialization
  factory DailyPriceModel.fromJson(Map<String, dynamic> json) =>
      _$DailyPriceModelFromJson(json);

  Map<String, dynamic> toJson() => _$DailyPriceModelToJson(this);

  factory DailyPriceModel.fromDatabaseMap(Map<String, Object?> row) =>
      DailyPriceModel.fromJson(row);

  Map<String, Object?> toDatabaseMap({required String userId}) => {
    ...toJson(),
    'user_id': userId,
  };

  DailyPriceModel copyWith({
    String? priceId,
    String? brand,
    String? metalType,
    double? buyPrice,
    double? sellPrice,
    int? priceDate,
    int? createdAt,
    String? updatedBy,
  }) {
    return DailyPriceModel(
      priceId: priceId ?? this.priceId,
      brand: brand ?? this.brand,
      metalType: metalType ?? this.metalType,
      buyPrice: buyPrice ?? this.buyPrice,
      sellPrice: sellPrice ?? this.sellPrice,
      priceDate: priceDate ?? this.priceDate,
      createdAt: createdAt ?? this.createdAt,
      updatedBy: updatedBy ?? this.updatedBy,
    );
  }
}
