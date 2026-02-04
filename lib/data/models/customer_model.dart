import '../../domain/entities/customer.dart';

class CustomerModel extends Customer {
  const CustomerModel({
    required super.id,
    required super.userId,
    required super.name,
    super.email,
    required super.phone,
    required super.address,
    required super.propertyType,
    super.city,
    super.state,
    super.pincode,
    required super.createdAt,
    required super.updatedAt,
  });

  factory CustomerModel.fromJson(Map<String, dynamic> json) {
    return CustomerModel(
      id: json['id'],
      userId: json['user_id'],
      name: json['name'],
      email: json['email'],
      phone: json['phone'],
      address: json['address'],
      propertyType: json['property_type'],
      city: json['city'],
      state: json['state'],
      pincode: json['pincode'],
      createdAt: DateTime.fromMillisecondsSinceEpoch(json['created_at']),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'email': email,
      'phone': phone,
      'address': address,
      'property_type': propertyType,
      'city': city,
      'state': state,
      'pincode': pincode,
      'created_at': createdAt.millisecondsSinceEpoch,
      'updated_at': updatedAt.millisecondsSinceEpoch,
    };
  }

  factory CustomerModel.fromEntity(Customer customer) {
    return CustomerModel(
      id: customer.id,
      userId: customer.userId,
      name: customer.name,
      email: customer.email,
      phone: customer.phone,
      address: customer.address,
      propertyType: customer.propertyType,
      city: customer.city,
      state: customer.state,
      pincode: customer.pincode,
      createdAt: customer.createdAt,
      updatedAt: customer.updatedAt,
    );
  }
}
