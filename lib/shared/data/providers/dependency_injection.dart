import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:logger/logger.dart';
import 'package:lumbungemas/core/data/local_app_database.dart';
import 'package:lumbungemas/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:lumbungemas/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:lumbungemas/features/auth/domain/repositories/auth_repository.dart';
import 'package:lumbungemas/features/portfolio/data/datasources/portfolio_local_datasource.dart';
import 'package:lumbungemas/features/portfolio/data/repositories/portfolio_repository_impl.dart';
import 'package:lumbungemas/features/portfolio/domain/repositories/portfolio_repository.dart';
import 'package:lumbungemas/features/pricing/data/datasources/pricing_local_datasource.dart';
import 'package:lumbungemas/features/pricing/data/repositories/pricing_repository_impl.dart';
import 'package:lumbungemas/features/pricing/domain/repositories/pricing_repository.dart';

final loggerProvider = Provider<Logger>((ref) => Logger());

final localAppDatabaseProvider = Provider<LocalAppDatabase>((ref) {
  final database = LocalAppDatabase();
  ref.onDispose(database.close);
  return database;
});

final firebaseAuthProvider = Provider<FirebaseAuth>(
  (ref) => FirebaseAuth.instance,
);

final googleSignInProvider = Provider<GoogleSignIn>(
  (ref) => GoogleSignIn(scopes: const ['email', 'profile']),
);

final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  return AuthRemoteDataSourceImpl(
    firebaseAuth: ref.watch(firebaseAuthProvider),
    googleSignIn: ref.watch(googleSignInProvider),
  );
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    remoteDataSource: ref.watch(authRemoteDataSourceProvider),
  );
});

final portfolioLocalDataSourceProvider = Provider<PortfolioLocalDataSource>(
  (ref) => PortfolioLocalDataSourceImpl(ref.watch(localAppDatabaseProvider)),
);

final portfolioRepositoryProvider = Provider<PortfolioRepository>((ref) {
  return PortfolioRepositoryImpl(
    localDataSource: ref.watch(portfolioLocalDataSourceProvider),
  );
});

final pricingLocalDataSourceProvider = Provider<PricingLocalDataSource>(
  (ref) => PricingLocalDataSourceImpl(ref.watch(localAppDatabaseProvider)),
);

final pricingRepositoryProvider = Provider<PricingRepository>((ref) {
  return PricingRepositoryImpl(
    localDataSource: ref.watch(pricingLocalDataSourceProvider),
  );
});
