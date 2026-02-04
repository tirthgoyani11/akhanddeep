import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';
import 'data/datasources/local/database_helper.dart';
import 'data/datasources/local/user_local_datasource.dart';
import 'data/datasources/remote/auth_remote_datasource.dart';
import 'data/datasources/local/customer_local_datasource.dart';
import 'data/repositories/user_repository_impl.dart';
import 'data/repositories/customer_repository_impl.dart';
import 'domain/repositories/user_repository.dart';
import 'domain/repositories/customer_repository.dart';
import 'data/repositories/master_data_repository_impl.dart';
import 'domain/repositories/master_data_repository.dart';
import 'data/datasources/local/quotation_local_datasource.dart';
import 'data/datasources/remote/quotation_remote_datasource.dart';
import 'data/repositories/quotation_repository_impl.dart';
import 'domain/repositories/quotation_repository.dart';

final sl = GetIt.instance; // Service Locator

Future<void> init() async {
  // Check if registered to avoid re-registration in hot reload if called multiple times (though main calls it once)
  
  // ! Features - Core
  sl.registerLazySingleton(() => Logger());
  
  // ! External
  sl.registerLazySingleton(() => DatabaseHelper());
  sl.registerLazySingleton(() => FirebaseAuth.instance);
  sl.registerLazySingleton(() => FirebaseFirestore.instance);
  
  // ! Features - Auth
  sl.registerLazySingleton<UserLocalDataSource>(
    () => UserLocalDataSourceImpl(databaseHelper: sl()),
  );
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(firebaseAuth: sl()),
  );
  sl.registerLazySingleton<UserRepository>(
    () => UserRepositoryImpl(
      localDataSource: sl(),
      remoteDataSource: sl(),
    ),
  );
  
  // ! Features - Customer
  sl.registerLazySingleton<CustomerLocalDataSource>(
    () => CustomerLocalDataSourceImpl(databaseHelper: sl()),
  );
  sl.registerLazySingleton<CustomerRepository>(
    () => CustomerRepositoryImpl(localDataSource: sl()),
  );
  
  // ! Features - Master Data
  sl.registerLazySingleton<MasterDataRepository>(
    () => MasterDataRepositoryImpl(),
  );
  
  // ! Features - Quotation
  sl.registerLazySingleton<QuotationLocalDataSource>(
    () => QuotationLocalDataSourceImpl(databaseHelper: sl()),
  );
  sl.registerLazySingleton<QuotationRemoteDataSource>(
    () => QuotationRemoteDataSourceImpl(firestore: sl()),
  );
  sl.registerLazySingleton<QuotationRepository>(
    () => QuotationRepositoryImpl(
      localDataSource: sl(), 
      remoteDataSource: sl()
    ),
  );
}
