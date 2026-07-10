import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class ReportScreen extends StatelessWidget {
  const ReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    final ref = FirebaseDatabase.instance
        .ref("users")
        .child(uid)
        .child("transactions");

    return Scaffold(
      appBar: AppBar(
        title: const Text("Monthly Report"),
        backgroundColor: Colors.green,
      ),
      body: StreamBuilder<DatabaseEvent>(
        stream: ref.onValue,
        builder: (context, snapshot) {
          Map<dynamic, dynamic>? data;

          if (snapshot.hasData &&
              snapshot.data!.snapshot.value != null) {
            data = snapshot.data!.snapshot.value
            as Map<dynamic, dynamic>;
          }

          List<MapEntry<dynamic, dynamic>> transactions =
              data?.entries.toList() ?? [];

          double income = 0;
          double expense = 0;

          for (var item in transactions) {
            bool isIncome =
                item.value["isIncome"] ?? false;

            double amount =
            (item.value["amount"] as num)
                .toDouble();

            if (isIncome) {
              income += amount;
            } else {
              expense += amount;
            }
          }

          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Card(
                  child: ListTile(
                    title: const Text("Total Income"),
                    trailing: Text(
                      "₹${income.toStringAsFixed(2)}",
                      style: const TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                Card(
                  child: ListTile(
                    title: const Text("Total Expense"),
                    trailing: Text(
                      "₹${expense.toStringAsFixed(2)}",
                      style: const TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                Card(
                  child: ListTile(
                    title: const Text("Net Savings"),
                    trailing: Text(
                      "₹${(income - expense).toStringAsFixed(2)}",
                      style: const TextStyle(
                        color: Colors.blue,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}