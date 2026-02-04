import 'package:sqflite/sqflite.dart';
import 'database_helper.dart';
import '../../models/customer_model.dart';

abstract class CustomerLocalDataSource {
  Future<void> cacheCustomer(CustomerModel customer);
  Future<CustomerModel?> getCustomer(String id);
  Future<List<CustomerModel>> getCustomersByUserId(String userId);
  Future<void> updateCustomer(CustomerModel customer);
  Future<void> deleteCustomer(String id);
}

class CustomerLocalDataSourceImpl implements CustomerLocalDataSource {
  final DatabaseHelper databaseHelper;

  CustomerLocalDataSourceImpl({required this.databaseHelper});

  @override
  Future<void> cacheCustomer(CustomerModel customer) async {
    final db = await databaseHelper.database;
    await db.insert(
      'customers',
      customer.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<CustomerModel?> getCustomer(String id) async {
    final db = await databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'customers',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return CustomerModel.fromJson(maps.first);
    }
    return null;
  }

  @override
  Future<List<CustomerModel>> getCustomersByUserId(String userId) async {
    final db = await databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'customers',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
    );

    return List.generate(maps.length, (i) => CustomerModel.fromJson(maps[i]));
  }

  @override
  Future<void> updateCustomer(CustomerModel customer) async {
    final db = await databaseHelper.database;
    await db.update(
      'customers',
      customer.toJson(),
      where: 'id = ?',
      whereArgs: [customer.id],
    );
  }

  @override
  Future<void> deleteCustomer(String id) async {
    final db = await databaseHelper.database;
    await db.delete(
      'customers',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
