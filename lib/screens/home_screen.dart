import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

import '../widgets/dashboard_card.dart';
import 'add_transaction_screen.dart';
import 'analytics_screen.dart';
import 'login_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final uid = FirebaseAuth.instance.currentUser!.uid;

  late final DatabaseReference ref = FirebaseDatabase.instance
      .ref("users")
      .child(uid)
      .child("transactions");

  int currentIndex = 0;
  String searchText = "";

  Future<void> addTransaction() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AddTransactionScreen(),
      ),
    );

    if (result != null) {
      await ref.push().set(result);
    }
  }

  Future<void> deleteTransaction(String key) async {
    await ref.child(key).remove();
  }

  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
      ),
    );
  }

  IconData getCategoryIcon(String category) {
    switch (category) {
      case "Food":
        return Icons.fastfood;
      case "Travel":
        return Icons.flight;
      case "Shopping":
        return Icons.shopping_bag;
      case "Salary":
        return Icons.payments;
      case "Bills":
        return Icons.receipt_long;
      default:
        return Icons.account_balance_wallet;
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xffF5F7FA),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: addTransaction,
        backgroundColor: Colors.green,
        icon: const Icon(Icons.add),
        label: const Text("Add"),
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        selectedItemColor: Colors.green,
        onTap: (index) {
          setState(() {
            currentIndex = index;
          });

          if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const AnalyticsScreen(),
              ),
            );
          }

          if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ProfileScreen(),
              ),
            );
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: "Home",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.analytics),
            label: "Analytics",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: "Profile",
          ),
        ],
      ),

      body: SafeArea(
        child: StreamBuilder<DatabaseEvent>(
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

            transactions = transactions.where((t) {
              return t.value["title"]
                  .toString()
                  .toLowerCase()
                  .contains(searchText.toLowerCase());
            }).toList();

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

            double balance = income - expense;

            return Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    color: Colors.green,
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(30),
                      bottomRight: Radius.circular(30),
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const CircleAvatar(
                            backgroundColor: Colors.white,
                            child: Icon(
                              Icons.person,
                              color: Colors.green,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "Welcome 👋",
                                  style: TextStyle(
                                    color: Colors.white70,
                                  ),
                                ),
                                Text(
                                  user?.email ?? "",
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight:
                                    FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: logout,
                            icon: const Icon(
                              Icons.logout,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius:
                          BorderRadius.circular(20),
                        ),
                        child: Column(
                          children: [
                            const Text(
                              "Current Balance",
                              style: TextStyle(
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              "₹${balance.toStringAsFixed(2)}",
                              style: const TextStyle(
                                fontSize: 30,
                                fontWeight:
                                FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 15),

                      Row(
                        children: [
                          DashboardCard(
                            title: "Income",
                            amount:
                            "₹${income.toStringAsFixed(0)}",
                            icon: Icons.arrow_downward,
                            color: Colors.green,
                          ),
                          DashboardCard(
                            title: "Expense",
                            amount:
                            "₹${expense.toStringAsFixed(0)}",
                            icon: Icons.arrow_upward,
                            color: Colors.red,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(15),
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: "Search Transaction",
                      prefixIcon:
                      const Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius:
                        BorderRadius.circular(15),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onChanged: (value) {
                      setState(() {
                        searchText = value;
                      });
                    },
                  ),
                ),

                Expanded(
                  child: transactions.isEmpty
                      ? const Center(
                    child: Text(
                      "No Transactions Yet",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight:
                        FontWeight.bold,
                      ),
                    ),
                  )
                      : ListView.builder(
                    itemCount:
                    transactions.length,
                    itemBuilder:
                        (context, index) {
                      final item =
                      transactions[index];

                      final key =
                      item.key.toString();

                      bool isIncome =
                          item.value["isIncome"] ??
                              false;

                      return Card(
                        margin:
                        const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 6,
                        ),
                        shape:
                        RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.circular(
                              15),
                        ),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: isIncome
                                ? Colors.green
                                .shade100
                                : Colors.red
                                .shade100,
                            child: Icon(
                              getCategoryIcon(
                                item.value[
                                "category"],
                              ),
                            ),
                          ),
                          title: Text(
                            item.value["title"],
                          ),
                          subtitle: Text(
                            item.value["category"],
                          ),
                          trailing: Row(
                            mainAxisSize:
                            MainAxisSize.min,
                            children: [
                              Text(
                                "₹${item.value["amount"]}",
                                style: TextStyle(
                                  color: isIncome
                                      ? Colors.green
                                      : Colors.red,
                                  fontWeight:
                                  FontWeight.bold,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                ),
                                onPressed: () {
                                  deleteTransaction(
                                      key);
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}