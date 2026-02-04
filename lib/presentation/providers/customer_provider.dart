import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/customer.dart';
import '../../domain/repositories/customer_repository.dart';

enum CustomerStatus { initial, loading, loaded, error }

class CustomerProvider extends ChangeNotifier {
  final CustomerRepository repository;
  
  List<Customer> _customers = [];
  Customer? _selectedCustomer;
  CustomerStatus _status = CustomerStatus.initial;
  String? _error;

  CustomerProvider({required this.repository});

  List<Customer> get customers => _customers;
  Customer? get selectedCustomer => _selectedCustomer;
  CustomerStatus get status => _status;
  String? get error => _error;

  Future<void> loadCustomers(String userId) async {
    _status = CustomerStatus.loading;
    notifyListeners();

    final result = await repository.getCustomers(userId);

    result.fold(
      (failure) {
        _status = CustomerStatus.error;
        _error = failure.message;
        notifyListeners();
      },
      (customers) {
        _customers = customers;
        _status = CustomerStatus.loaded;
        notifyListeners();
      },
    );
  }

  Future<bool> addCustomer(Customer customer) async {
    _status = CustomerStatus.loading;
    notifyListeners();

    final result = await repository.createCustomer(customer);

    return result.fold(
      (failure) {
        _status = CustomerStatus.error;
        _error = failure.message;
        notifyListeners();
        return false;
      },
      (_) {
        _customers.insert(0, customer);
        _status = CustomerStatus.loaded;
        notifyListeners();
        return true;
      },
    );
  }

  Future<bool> updateCustomer(Customer customer) async {
    _status = CustomerStatus.loading;
    notifyListeners();

    final result = await repository.updateCustomer(customer);

    return result.fold(
      (failure) {
        _status = CustomerStatus.error;
        _error = failure.message;
        notifyListeners();
        return false;
      },
      (_) {
        final index = _customers.indexWhere((c) => c.id == customer.id);
        if (index != -1) {
          _customers[index] = customer;
        }
        _status = CustomerStatus.loaded;
        notifyListeners();
        return true;
      },
    );
  }

  Future<void> deleteCustomer(String id) async {
    final result = await repository.deleteCustomer(id);

    result.fold(
      (failure) {
        _error = failure.message;
        notifyListeners();
      },
      (_) {
        _customers.removeWhere((c) => c.id == id);
        notifyListeners();
      },
    );
  }

  void selectCustomer(Customer customer) {
    _selectedCustomer = customer;
    notifyListeners();
  }
}
