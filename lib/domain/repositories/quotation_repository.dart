import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/quotation.dart';

abstract class QuotationRepository {
  Future<Either<Failure, String>> createQuotation(Quotation quotation);
  Future<Either<Failure, List<Quotation>>> getQuotations(String customerId);
  Future<Either<Failure, List<Quotation>>> getAllQuotationsForUser(String userId);
  Future<Either<Failure, void>> deleteQuotation(String id);
}
