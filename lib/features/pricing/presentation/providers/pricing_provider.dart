import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import 'package:lumbungemas/core/constants/app_constants.dart';
import 'package:lumbungemas/features/auth/presentation/providers/auth_provider.dart';
import 'package:lumbungemas/features/pricing/domain/entities/daily_price.dart';
import 'package:lumbungemas/features/pricing/domain/usecases/delete_price.dart';
import 'package:lumbungemas/features/pricing/domain/usecases/get_current_prices.dart';
import 'package:lumbungemas/features/pricing/domain/usecases/update_price.dart';
import 'package:lumbungemas/shared/data/providers/dependency_injection.dart';
import 'package:uuid/uuid.dart';

/// State for pricing feature
class PricingState {
  final List<DailyPrice> prices;
  final bool isLoading;
  final String? error;

  static const Object _noChange = Object();

  PricingState({this.prices = const [], this.isLoading = false, this.error});

  PricingState copyWith({
    List<DailyPrice>? prices,
    bool? isLoading,
    Object? error = _noChange,
  }) {
    return PricingState(
      prices: prices ?? this.prices,
      isLoading: isLoading ?? this.isLoading,
      error: identical(error, _noChange) ? this.error : error as String?,
    );
  }

  /// Get price for specific brand and metal type
  DailyPrice? getPrice(String brand, String metalType) {
    try {
      return prices.firstWhere(
        (p) =>
            p.brand.toUpperCase() == brand.toUpperCase() &&
            p.metalType.apiValue == metalType.toUpperCase(),
      );
    } catch (_) {
      return null;
    }
  }
}

/// Notifier for pricing feature
class PricingNotifier extends StateNotifier<PricingState> {
  final GetCurrentPricesUseCase _getCurrentPricesUseCase;
  final Ref _ref;

  PricingNotifier({
    required GetCurrentPricesUseCase getCurrentPricesUseCase,
    required Ref ref,
  }) : _getCurrentPricesUseCase = getCurrentPricesUseCase,
       _ref = ref,
       super(PricingState()) {
    loadPrices();
  }

  void _emitState(PricingState next, {required String operation}) {
    try {
      state = next;
    } on StateNotifierListenerError catch (error) {
      debugPrint('[PricingNotifier] Listener error during $operation');
      for (var index = 0; index < error.errors.length; index++) {
        debugPrint('[PricingNotifier] ${error.errors[index]}');
        final stackTrace = error.stackTraces[index];
        if (stackTrace != null) debugPrintStack(stackTrace: stackTrace);
      }
    }
  }

  Future<void> loadPrices() async {
    final user = _ref.read(currentUserProvider);
    if (user == null) {
      _emitState(PricingState(), operation: 'clear unauthenticated prices');
      return;
    }
    _emitState(state.copyWith(isLoading: true, error: null), operation: 'load');

    try {
      final result = await _getCurrentPricesUseCase(user.userId);
      result.fold(
        (failure) => _emitState(
          state.copyWith(isLoading: false, error: failure.message),
          operation: 'load failure',
        ),
        (prices) => _emitState(
          state.copyWith(isLoading: false, prices: prices),
          operation: 'load success',
        ),
      );
    } catch (e) {
      _emitState(
        state.copyWith(isLoading: false, error: 'Gagal memuat harga: $e'),
        operation: 'load exception',
      );
    }
  }

  Future<bool> updateTodayPrice({
    required String brand,
    required MetalType metalType,
    required double buyPrice,
    required double sellPrice,
    String? updatedBy,
  }) async {
    final user = _ref.read(currentUserProvider);
    if (user == null) return false;
    _emitState(state.copyWith(isLoading: true, error: null), operation: 'save');

    try {
      final updatePriceUseCase = UpdatePriceUseCase(
        _ref.read(pricingRepositoryProvider),
      );

      final now = DateTime.now();
      final result = await updatePriceUseCase(
        userId: user.userId,
        price: DailyPrice(
          priceId: const Uuid().v4(),
          brand: brand,
          metalType: metalType,
          buyPrice: buyPrice,
          sellPrice: sellPrice,
          priceDate: now,
          createdAt: now,
          updatedBy: updatedBy,
        ),
      );

      var isSuccess = false;
      result.fold(
        (failure) => _emitState(
          state.copyWith(isLoading: false, error: failure.message),
          operation: 'save failure',
        ),
        (_) => isSuccess = true,
      );

      if (isSuccess) {
        await loadPrices();
      }

      return isSuccess;
    } catch (e) {
      _emitState(
        state.copyWith(isLoading: false, error: 'Gagal menyimpan harga: $e'),
        operation: 'save exception',
      );
      return false;
    }
  }

  Future<bool> deletePrice({
    required String brand,
    required MetalType metalType,
  }) async {
    final user = _ref.read(currentUserProvider);
    if (user == null) return false;
    _emitState(
      state.copyWith(isLoading: true, error: null),
      operation: 'delete',
    );

    try {
      final deletePriceUseCase = DeletePriceUseCase(
        _ref.read(pricingRepositoryProvider),
      );

      final result = await deletePriceUseCase(
        userId: user.userId,
        brand: brand,
        metalType: metalType.apiValue,
      );

      var isSuccess = false;
      result.fold(
        (failure) => _emitState(
          state.copyWith(isLoading: false, error: failure.message),
          operation: 'delete failure',
        ),
        (_) => isSuccess = true,
      );

      if (isSuccess) {
        await loadPrices();
      }

      return isSuccess;
    } catch (e) {
      _emitState(
        state.copyWith(isLoading: false, error: 'Gagal menghapus harga: $e'),
        operation: 'delete exception',
      );
      return false;
    }
  }
}

/// Provider for pricing notifier
final pricingProvider = StateNotifierProvider<PricingNotifier, PricingState>((
  ref,
) {
  final repository = ref.watch(pricingRepositoryProvider);
  final notifier = PricingNotifier(
    getCurrentPricesUseCase: GetCurrentPricesUseCase(repository),
    ref: ref,
  );
  ref.listen(currentUserProvider, (previous, next) {
    if (previous?.userId != next?.userId) {
      if (next == null) {
        notifier._emitState(PricingState(), operation: 'reset on sign out');
      } else {
        notifier.loadPrices();
      }
    }
  });
  return notifier;
});

/// Provider for Antam Gold price
final antamGoldPriceProvider = Provider<DailyPrice?>((ref) {
  return ref.watch(pricingProvider).getPrice('Antam', 'GOLD');
});

/// Provider for Antam Silver price
final antamSilverPriceProvider = Provider<DailyPrice?>((ref) {
  return ref.watch(pricingProvider).getPrice('Antam', 'SILVER');
});
