import 'package:sqflite/sqflite.dart';
import 'database_helper.dart';
import '../../models/quotation_model.dart';
import 'dart:convert';

abstract class QuotationLocalDataSource {
  Future<void> cacheQuotation(QuotationModel quotation);
  Future<void> deleteQuotation(String id);
  Future<List<QuotationModel>> getQuotationsForCustomer(String customerId);
  Future<List<QuotationModel>> getAllQuotationsForUser(String userId);
}

class QuotationLocalDataSourceImpl implements QuotationLocalDataSource {
  final DatabaseHelper databaseHelper;

  QuotationLocalDataSourceImpl({required this.databaseHelper});

  @override
  Future<void> cacheQuotation(QuotationModel quotation) async {
    final db = await databaseHelper.database;
    await db.insert('quotations', quotation.toJson(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<List<QuotationModel>> getQuotationsForCustomer(String customerId) async {
    final db = await databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'quotations',
      where: 'customer_id = ?',
      whereArgs: [customerId],
      orderBy: 'created_at DESC',
    );
    return List.generate(maps.length, (i) => QuotationModel.fromJson(maps[i]));
  }
  
  @override
  Future<List<QuotationModel>> getAllQuotationsForUser(String userId) async {
    final db = await databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'quotations',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'created_at DESC',
    );
    return List.generate(maps.length, (i) => QuotationModel.fromJson(maps[i]));
  }
  
  @override
  Future<void> deleteQuotation(String id) async {
    final db = await databaseHelper.database;
    await db.delete('quotations', where: 'id = ?', whereArgs: [id]);
  }
}
