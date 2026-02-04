import 'package:dartz/dartz.dart';
import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/quotation.dart';
import '../../domain/repositories/quotation_repository.dart';
import '../datasources/local/quotation_local_datasource.dart';
import '../datasources/remote/quotation_remote_datasource.dart';
import '../models/quotation_model.dart';

class QuotationRepositoryImpl implements QuotationRepository {
  final QuotationLocalDataSource localDataSource;
  final QuotationRemoteDataSource remoteDataSource;

  QuotationRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
  });

  @override
  Future<Either<Failure, String>> createQuotation(Quotation quotation) async {
    try {
      final quotationModel = QuotationModel(
        id: quotation.id,
        customerId: quotation.customerId,
        monthlyBillAmount: quotation.monthlyBillAmount,
        systemSizeKw: quotation.systemSizeKw,
        panelId: quotation.panelId,
        panelName: quotation.panelName,
        panelPrice: quotation.panelPrice,
        inverterId: quotation.inverterId,
        inverterName: quotation.inverterName,
        inverterPrice: quotation.inverterPrice,
        totalCost: quotation.totalCost,
        subsidyAmount: quotation.subsidyAmount,
        netCost: quotation.netCost,
        monthlySavings: quotation.monthlySavings,
        roiYears: quotation.roiYears,
        createdAt: quotation.createdAt,
      );

      // 1. Try Remote First
      await remoteDataSource.addQuotation(quotationModel);
      
      // 2. Cache Local
      await localDataSource.cacheQuotation(quotationModel);
      
      return Right(quotation.id);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Quotation>>> getQuotations(String customerId) async {
    try {
      // 1. Try Remote
      final remoteQuotations = await remoteDataSource.getQuotationsForCustomer(customerId);
      
      // 2. Update Cache
      for (final quotation in remoteQuotations) {
        await localDataSource.cacheQuotation(quotation);
      }
      
      return Right(remoteQuotations);
    } catch (e) {
      // 3. Fallback to Local
      try {
        final localQuotations = await localDataSource.getQuotationsForCustomer(customerId);
        return Right(localQuotations);
      } catch (localException) {
        return Left(CacheFailure('Failed to fetch quotations'));
      }
    }
  }
  
  @override
  Future<Either<Failure, List<Quotation>>> getAllQuotationsForUser(String userId) async {
    try {
      // 1. Try Remote
      final remoteQuotations = await remoteDataSource.getAllQuotationsForUser(userId);
      
      // 2. Update Cache
      for (final quotation in remoteQuotations) {
        await localDataSource.cacheQuotation(quotation);
      }
      
      return Right(remoteQuotations);
    } catch (e) {
      // 3. Fallback to Local
      try {
        final localQuotations = await localDataSource.getAllQuotationsForUser(userId);
        return Right(localQuotations);
      } catch (localException) {
        return Left(CacheFailure('Failed to fetch quotations'));
      }
    }
  }
  
  @override
  Future<Either<Failure, void>> deleteQuotation(String id) async {
    try {
      await remoteDataSource.deleteQuotation(id);
      await localDataSource.deleteQuotation(id);
      return const Right(null);
    } catch (e) {
       return Left(ServerFailure(e.toString()));
    }
  }
}
