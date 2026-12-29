import 'package:json_annotation/json_annotation.dart';
import 'package:lumbungemas/features/portfolio/domain/entities/portfolio_summary.dart';

part 'portfolio_summary_model.g.dart';

@JsonSerializable()
class PortfolioSummaryModel {
  @JsonKey(name: 'user_id')
  final String userId;

  @JsonKey(name: 'total_assets_value')
  final double totalAssetsValue;

  @JsonKey(name: 'total_invested')
  final double totalInvested;

  @JsonKey(name: 'total_profit_loss')
  final double totalProfitLoss;

  @JsonKey(name: 'profit_loss_percentage')
  final double profitLossPercentage;

  @JsonKey(name: 'gold_value')
  final double goldValue;

  @JsonKey(name: 'silver_value')
  final double silverValue;

  @JsonKey(name: 'total_transactions')
  final int totalTransactions;

  @JsonKey(name: 'last_calculated')
  final int lastCalculated;

  const PortfolioSummaryModel({
    required this.userId,
    required this.totalAssetsValue,
    required this.totalInvested,
    required this.totalProfitLoss,
    required this.profitLossPercentage,
    required this.goldValue,
    required this.silverValue,
    required this.totalTransactions,
    required this.lastCalculated,
  });

  PortfolioSummary toEntity() {
    return PortfolioSummary(
      userId: userId,
      totalAssetsValue: totalAssetsValue,
      totalInvested: totalInvested,
      totalProfitLoss: totalProfitLoss,
      profitLossPercentage: profitLossPercentage,
      goldValue: goldValue,
      silverValue: silverValue,
      totalTransactions: totalTransactions,
      lastCalculated: DateTime.fromMillisecondsSinceEpoch(lastCalculated),
    );
  }

  factory PortfolioSummaryModel.fromJson(Map<String, dynamic> json) =>
      _$PortfolioSummaryModelFromJson(json);

  Map<String, dynamic> toJson() => _$PortfolioSummaryModelToJson(this);

  factory PortfolioSummaryModel.fromDatabaseMap(Map<String, Object?> row) =>
      PortfolioSummaryModel.fromJson(row);

  Map<String, Object?> toDatabaseMap() => toJson();
}
