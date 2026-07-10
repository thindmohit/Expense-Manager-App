import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:fl_chart/fl_chart.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    final ref = FirebaseDatabase.instance
        .ref("users")
        .child(uid)
        .child("transactions");

    return Scaffold(
      appBar: AppBar(
        title: const Text("Analytics"),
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

          List<MapEntry<dynamic, dynamic>>
          transactions = data?.entries.toList() ?? [];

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
                const SizedBox(height: 20),

                SizedBox(
                  height: 250,
                  child: PieChart(
                    PieChartData(
                      sections: [
                        PieChartSectionData(
                          value: income,
                          color: Colors.green,
                          title: "Income",
                          radius: 90,
                        ),
                        PieChartSectionData(
                          value: expense,
                          color: Colors.red,
                          title: "Expense",
                          radius: 90,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                Card(
                  child: ListTile(
                    leading: const Icon(
                      Icons.arrow_downward,
                      color: Colors.green,
                    ),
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
                    leading: const Icon(
                      Icons.arrow_upward,
                      color: Colors.red,
                    ),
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
                    leading: const Icon(
                      Icons.account_balance_wallet,
                      color: Colors.blue,
                    ),
                    title: const Text("Balance"),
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