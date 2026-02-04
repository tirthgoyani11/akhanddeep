import 'package:equatable/equatable.dart';

class Customer extends Equatable {
  final String id;
  final String userId;
  final String name;
  final String? email;
  final String phone;
  final String address;
  final String propertyType; // Residential, Commercial
  final String? city;
  final String? state;
  final String? pincode;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Customer({
    required this.id,
    required this.userId,
    required this.name,
    this.email,
    required this.phone,
    required this.address,
    required this.propertyType,
    this.city,
    this.state,
    this.pincode,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [
        id,
        userId,
        name,
        email,
        phone,
        address,
        propertyType,
        city,
        state,
        pincode,
        createdAt,
        updatedAt,
      ];
}
