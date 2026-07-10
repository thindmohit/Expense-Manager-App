import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/expense.dart';

class FirestoreService {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  Future<void> addExpense(Expense expense) async {
    await _firestore.collection('expenses').add({
      'title': expense.title,
      'amount': expense.amount,
      'category': expense.category,
      'createdAt': Timestamp.now(),
    });
  }

  Stream<QuerySnapshot> getExpenses() {
    return _firestore
        .collection('expenses')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Future<void> deleteExpense(String docId) async {
    await _firestore
        .collection('expenses')
        .doc(docId)
        .delete();
  }
}