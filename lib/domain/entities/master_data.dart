import 'package:equatable/equatable.dart';

enum PanelType { monocrystalline, polycrystalline }
enum InverterType { string, micro, hybrid }

class SolarPanel extends Equatable {
  final String id;
  final String brand;
  final String model;
  final int wattage; // in Watts
  final double pricePerWatt;
  final int warrantyYears;
  final PanelType type;

  const SolarPanel({
    required this.id,
    required this.brand,
    required this.model,
    required this.wattage,
    required this.pricePerWatt,
    required this.warrantyYears,
    required this.type,
  });

  double get price => wattage * pricePerWatt;
  
  String get name => '$brand $model (${wattage}W)';

  @override
  List<Object?> get props => [id, brand, model, wattage, pricePerWatt, warrantyYears, type];
}

class Inverter extends Equatable {
  final String id;
  final String brand;
  final String model;
  final double capacityKw; // in kW
  final double price;
  final int warrantyYears;
  final InverterType type;

  const Inverter({
    required this.id,
    required this.brand,
    required this.model,
    required this.capacityKw,
    required this.price,
    required this.warrantyYears,
    required this.type,
  });
  
  String get name => '$brand $model (${capacityKw}kW)';

  @override
  List<Object?> get props => [id, brand, model, capacityKw, price, warrantyYears, type];
}
