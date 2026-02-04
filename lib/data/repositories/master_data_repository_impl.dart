import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/master_data.dart';
import '../../domain/repositories/master_data_repository.dart';

class MasterDataRepositoryImpl implements MasterDataRepository {
  @override
  Future<Either<Failure, List<SolarPanel>>> getSolarPanels() async {
    try {
      // Simulate network/db delay
      await Future.delayed(const Duration(milliseconds: 500));
      
      final panels = [
        const SolarPanel(
          id: 'waaree-540-mono',
          brand: 'Waaree',
          model: 'Bi-540',
          wattage: 540,
          pricePerWatt: 22.0,
          warrantyYears: 25,
          type: PanelType.monocrystalline,
        ),
        const SolarPanel(
          id: 'adani-535-mono',
          brand: 'Adani',
          model: 'Encore',
          wattage: 535,
          pricePerWatt: 21.5,
          warrantyYears: 25,
          type: PanelType.monocrystalline,
        ),
        const SolarPanel(
          id: 'vikram-400-poly',
          brand: 'Vikram',
          model: 'Eldora',
          wattage: 400,
          pricePerWatt: 18.0,
          warrantyYears: 25,
          type: PanelType.polycrystalline,
        ),
      ];
      
      return Right(panels);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<Inverter>>> getInverters() async {
    try {
      // Simulate network/db delay
      await Future.delayed(const Duration(milliseconds: 500));
      
      final inverters = [
        const Inverter(
          id: 'growatt-3kw',
          brand: 'Growatt',
          model: 'MIC 3000TL-X',
          capacityKw: 3.0,
          price: 25000,
          warrantyYears: 10,
          type: InverterType.string,
        ),
        const Inverter(
          id: 'havells-3kw',
          brand: 'Havells',
          model: 'Enviro GT 3300',
          capacityKw: 3.3,
          price: 28000,
          warrantyYears: 10,
          type: InverterType.string,
        ),
         const Inverter(
          id: 'growatt-5kw',
          brand: 'Growatt',
          model: 'MIN 5000TL-X',
          capacityKw: 5.0,
          price: 35000,
          warrantyYears: 10,
          type: InverterType.string,
        ),
        const Inverter(
          id: 'havells-5kw',
          brand: 'Havells',
          model: 'Enviro GT 5500',
          capacityKw: 5.5,
          price: 38000,
          warrantyYears: 10,
          type: InverterType.string,
        ),
      ];
      
      return Right(inverters);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
