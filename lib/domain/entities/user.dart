import 'package:equatable/equatable.dart';

class User extends Equatable {
  final String id;
  final String email;
  final String name;
  final String? companyName;
  final String? phone;
  final String? address;
  final String? profileImage;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isSynced;

  const User({
    required this.id,
    required this.email,
    required this.name,
    this.companyName,
    this.phone,
    this.address,
    this.profileImage,
    required this.createdAt,
    required this.updatedAt,
    this.isSynced = false,
  });

  @override
  List<Object?> get props => [
        id,
        email,
        name,
        companyName,
        phone,
        address,
        profileImage,
        createdAt,
        updatedAt,
        isSynced,
      ];
}
