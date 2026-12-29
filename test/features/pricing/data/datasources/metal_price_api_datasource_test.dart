import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumbungemas/features/pricing/data/datasources/metal_price_api_datasource.dart';

void main() {
  test('maps all provider prices and doubles ANTAM 0.5 gr prices', () async {
    final dio = Dio()
      ..httpClientAdapter = _JsonResponseAdapter({
        'success': true,
        'data': [
          {
            'material': 'gold',
            'materialType': 'GALERI 24',
            'weight': 1,
            'weightUnit': 'gr',
            'sellPrice': 2318000,
            'buybackPrice': 2184000,
          },
          {
            'material': 'gold',
            'materialType': 'ANTAM',
            'weight': 0.5,
            'weightUnit': 'gr',
            'sellPrice': 1281000,
            'buybackPrice': 1080000,
          },
          {
            'material': 'gold',
            'materialType': 'ANTAM',
            'weight': 1,
            'weightUnit': 'gr',
            'sellPrice': 0,
            'buybackPrice': 0,
          },
          {
            'material': 'silver',
            'materialType': 'ANTAM',
            'weight': 0.5,
            'weightUnit': 'gr',
            'sellPrice': 999,
            'buybackPrice': 888,
          },
          {
            'material': 'gold',
            'materialType': 'UBS',
            'weight': 1,
            'weightUnit': 'gr',
            'sellPrice': 2341000,
            'buybackPrice': 2160000,
          },
          {
            'material': 'gold',
            'materialType': 'Emas',
            'weight': 1,
            'weightUnit': 'gr',
            'sellPrice': 2239000,
            'buybackPrice': 2167000,
          },
          {
            'material': 'gold',
            'materialType': 'EMASKU',
            'weight': 1,
            'weightUnit': 'gr',
            'sellPrice': 2261000,
            'buybackPrice': 0,
          },
        ],
      });

    final prices = await MetalPriceApiDataSource(
      dio: dio,
    ).getProviderGoldPrices();

    expect(prices.galeri24.buyPrice, 2318000);
    expect(prices.galeri24.sellPrice, 2184000);
    expect(prices.antam.buyPrice, 2424000);
    expect(prices.antam.sellPrice, 2148000);
    expect(prices.ubs.buyPrice, 2341000);
    expect(prices.ubs.sellPrice, 2160000);
    expect(prices.bsi.buyPrice, 2239000);
    expect(prices.bsi.sellPrice, 2167000);
    expect(prices.emasku.buyPrice, 2261000);
    expect(prices.emasku.sellPrice, 2130000);
  });
}

class _JsonResponseAdapter implements HttpClientAdapter {
  _JsonResponseAdapter(this.body);

  final Map<String, Object?> body;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return ResponseBody.fromString(
      jsonEncode(body),
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
