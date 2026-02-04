import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/user.dart';

abstract class UserRepository {
  Future<Either<Failure, User>> getUser(String id);
  Future<Either<Failure, User>> login(String email, String password);
  Future<Either<Failure, User>> register(User user, String password);
  Future<Either<Failure, void>> logout();
}
