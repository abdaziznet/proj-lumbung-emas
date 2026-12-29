import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class ProviderGoldPrice {
  const ProviderGoldPrice({required this.buyPrice, required this.sellPrice});

  /// Retail price per gram, used by the app as buy price.
  final double buyPrice;

  /// Provider buyback price per gram, used by the app as sell price.
  final double sellPrice;
}

class MetalPriceApiDataSource {
  MetalPriceApiDataSource({Dio? dio}) : _dio = dio ?? Dio();

  static const _pricesUrl =
      'https://logam-mulia-api.iamutaki.workers.dev/api/prices/galeri24';
  static const _bsiPricesUrl =
      'https://logam-mulia-api.iamutaki.workers.dev/api/prices/bankbsi';
  static const _emaskuPricesUrl =
      'https://logam-mulia-api.iamutaki.workers.dev/api/prices/hartadinataabadi';

  final Dio _dio;

  Future<
    ({
      ProviderGoldPrice antam,
      ProviderGoldPrice galeri24,
      ProviderGoldPrice bsi,
      ProviderGoldPrice ubs,
      ProviderGoldPrice emasku,
    })
  >
  getProviderGoldPrices() async {
    try {
      final responses = await Future.wait([
        _getRecords(_pricesUrl),
        _getRecords(_bsiPricesUrl),
        _getRecords(_emaskuPricesUrl),
      ]);
      final providerRecords = responses[0];
      final bsiRecords = responses[1];
      final emaskuRecords = responses[2];
      final antamHalfGram = _findGoldRecord(
        providerRecords,
        materialType: 'ANTAM',
        weight: 0.5,
      );
      final galeri24OneGram = _findGoldRecord(
        providerRecords,
        materialType: 'GALERI 24',
        weight: 1,
      );
      final ubsOneGram = _findGoldRecord(
        providerRecords,
        materialType: 'UBS',
        weight: 1,
      );
      final bsiOneGram = _findGoldRecord(
        bsiRecords,
        materialType: 'EMAS',
        weight: 1,
      );
      final emaskuOneGram = _findGoldRecord(
        emaskuRecords,
        materialType: 'EMASKU',
        weight: 1,
        zeroBuybackDeduction: 131000,
      );

      final antam = ProviderGoldPrice(
        buyPrice: antamHalfGram.buyPrice * 2 - 138000,
        sellPrice: antamHalfGram.sellPrice * 2 - 12000,
      );
      debugPrint(
        '[Price API] ANTAM source=0.5gr x2 - 138000 buy adjustment, - 12000 buyback adjustment; buy=${antam.buyPrice.toStringAsFixed(0)} sell=${antam.sellPrice.toStringAsFixed(0)}',
      );
      debugPrint(
        '[Price API] Galeri 24 source=1gr; buy=${galeri24OneGram.buyPrice.toStringAsFixed(0)} sell=${galeri24OneGram.sellPrice.toStringAsFixed(0)}',
      );
      debugPrint(
        '[Price API] UBS source=1gr; buy=${ubsOneGram.buyPrice.toStringAsFixed(0)} sell=${ubsOneGram.sellPrice.toStringAsFixed(0)}',
      );
      debugPrint(
        '[Price API] BSI source=1gr; buy=${bsiOneGram.buyPrice.toStringAsFixed(0)} sell=${bsiOneGram.sellPrice.toStringAsFixed(0)}',
      );
      debugPrint(
        '[Price API] EmasKu source=1gr; buy=${emaskuOneGram.buyPrice.toStringAsFixed(0)} sell=${emaskuOneGram.sellPrice.toStringAsFixed(0)}',
      );
      if (_hasZeroBuybackRecord(emaskuRecords, 'EMASKU', 1)) {
        debugPrint(
          '[Price API] EmasKu buyback fallback applied: sellPrice - 131000',
        );
      }

      return (
        antam: antam,
        galeri24: galeri24OneGram,
        bsi: bsiOneGram,
        ubs: ubsOneGram,
        emasku: emaskuOneGram,
      );
    } catch (error) {
      debugPrint('[Price API] Request/parse failed: $error');
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> _getRecords(String url) async {
    debugPrint('[Price API] GET $url');
    final response = await _dio.get<Map<String, dynamic>>(url);
    final body = response.data;
    if (body == null || body['success'] != true || body['data'] is! List) {
      throw FormatException('Format respons API tidak valid dari $url.');
    }

    final records = (body['data'] as List)
        .whereType<Map<String, dynamic>>()
        .toList();
    debugPrint(
      '[Price API] Response HTTP ${response.statusCode}; records=${records.length}; url=$url',
    );
    return records;
  }

  ProviderGoldPrice _findGoldRecord(
    Iterable<Map<String, dynamic>> records, {
    required String materialType,
    required double weight,
    double? zeroBuybackDeduction,
  }) {
    for (final record in records) {
      final matches =
          record['material']?.toString().toLowerCase() == 'gold' &&
          record['materialType']?.toString().trim().toUpperCase() ==
              materialType &&
          (record['weight'] as num?)?.toDouble() == weight &&
          record['weightUnit']?.toString().trim().toLowerCase() == 'gr';
      if (!matches) continue;

      final buyPrice = (record['sellPrice'] as num?)?.toDouble();
      final rawBuybackPrice = (record['buybackPrice'] as num?)?.toDouble();
      final sellPrice =
          rawBuybackPrice == 0 &&
              zeroBuybackDeduction != null &&
              buyPrice != null
          ? buyPrice - zeroBuybackDeduction
          : rawBuybackPrice;
      if (buyPrice == null ||
          sellPrice == null ||
          buyPrice <= 0 ||
          sellPrice <= 0) {
        throw FormatException(
          'Harga $materialType $weight gr dari API tidak valid.',
        );
      }
      return ProviderGoldPrice(buyPrice: buyPrice, sellPrice: sellPrice);
    }

    throw FormatException('Harga $materialType $weight gr tidak ditemukan.');
  }

  bool _hasZeroBuybackRecord(
    Iterable<Map<String, dynamic>> records,
    String materialType,
    double weight,
  ) {
    return records.any(
      (record) =>
          record['material']?.toString().toLowerCase() == 'gold' &&
          record['materialType']?.toString().trim().toUpperCase() ==
              materialType &&
          (record['weight'] as num?)?.toDouble() == weight &&
          record['weightUnit']?.toString().trim().toLowerCase() == 'gr' &&
          (record['buybackPrice'] as num?)?.toDouble() == 0,
    );
  }
}
