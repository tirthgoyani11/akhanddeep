import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/master_data.dart';

abstract class MasterDataRepository {
  Future<Either<Failure, List<SolarPanel>>> getSolarPanels();
  Future<Either<Failure, List<Inverter>>> getInverters();
}
