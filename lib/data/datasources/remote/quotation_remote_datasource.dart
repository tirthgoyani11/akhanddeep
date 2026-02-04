import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/quotation_model.dart';

abstract class QuotationRemoteDataSource {
  Future<void> addQuotation(QuotationModel quotation);
  Future<void> updateQuotation(QuotationModel quotation);
  Future<void> deleteQuotation(String id);
  Future<List<QuotationModel>> getQuotationsForCustomer(String customerId);
  Future<List<QuotationModel>> getAllQuotationsForUser(String userId);
}

class QuotationRemoteDataSourceImpl implements QuotationRemoteDataSource {
  final FirebaseFirestore firestore;

  QuotationRemoteDataSourceImpl({required this.firestore});

  @override
  Future<void> addQuotation(QuotationModel quotation) async {
    await firestore.collection('quotations').doc(quotation.id).set(quotation.toJson());
  }
  
  @override
  Future<void> updateQuotation(QuotationModel quotation) async {
    await firestore.collection('quotations').doc(quotation.id).update(quotation.toJson());
  }

  @override
  Future<void> deleteQuotation(String id) async {
    await firestore.collection('quotations').doc(id).delete();
  }

  @override
  Future<List<QuotationModel>> getQuotationsForCustomer(String customerId) async {
    final snapshot = await firestore
        .collection('quotations')
        .where('customer_id', isEqualTo: customerId)
        .orderBy('created_at', descending: true)
        .get();
        
    return snapshot.docs.map((doc) => QuotationModel.fromJson(doc.data())).toList();
  }
  
  @override
  Future<List<QuotationModel>> getAllQuotationsForUser(String userId) async {
    final snapshot = await firestore
        .collection('quotations')
        .where('user_id', isEqualTo: userId)
        .orderBy('created_at', descending: true)
        .get();
        
    return snapshot.docs.map((doc) => QuotationModel.fromJson(doc.data())).toList();
  }
}
