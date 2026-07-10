import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import '../models/expense.dart';

class DatabaseService {
  final String uid =
      FirebaseAuth.instance.currentUser!.uid;

  DatabaseReference get ref =>
      FirebaseDatabase.instance
          .ref("users")
          .child(uid)
          .child("expenses");

  Future<void> addExpense(Expense expense) async {
    await ref.push().set({
      "title": expense.title,
      "amount": expense.amount,
      "category": expense.category,
      "createdAt":
      DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<void> deleteExpense(String key) async {
    await ref.child(key).remove();
  }
}