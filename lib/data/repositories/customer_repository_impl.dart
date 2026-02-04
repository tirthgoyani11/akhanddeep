import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/customer.dart';
import '../../domain/repositories/customer_repository.dart';
import '../datasources/local/customer_local_datasource.dart';
import '../models/customer_model.dart';

class CustomerRepositoryImpl implements CustomerRepository {
  final CustomerLocalDataSource localDataSource;

  CustomerRepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Failure, List<Customer>>> getCustomers(String userId) async {
    try {
      final customers = await localDataSource.getCustomersByUserId(userId);
      return Right(customers);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Customer>> getCustomerById(String id) async {
    try {
      final customer = await localDataSource.getCustomer(id);
      if (customer != null) {
        return Right(customer);
      }
      return const Left(DatabaseFailure('Customer not found'));
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }
  
  @override
  Future<Either<Failure, void>> createCustomer(Customer customer) async {
    try {
      final model = CustomerModel.fromEntity(customer);
      await localDataSource.cacheCustomer(model);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }
  
  @override
  Future<Either<Failure, void>> updateCustomer(Customer customer) async {
    try {
      final model = CustomerModel.fromEntity(customer);
      await localDataSource.updateCustomer(model);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }
  
  @override
  Future<Either<Failure, void>> deleteCustomer(String id) async {
    try {
      await localDataSource.deleteCustomer(id);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }
}
