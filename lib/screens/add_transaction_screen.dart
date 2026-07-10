import 'package:flutter/material.dart';
import '../utils/category_data.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  State<AddTransactionScreen> createState() =>
      _AddTransactionScreenState();
}

class _AddTransactionScreenState
    extends State<AddTransactionScreen> {
  final titleController = TextEditingController();
  final amountController = TextEditingController();

  bool isIncome = false;

  String selectedCategory = "Food";

  DateTime selectedDate = DateTime.now();

  void saveTransaction() {
    if (titleController.text.trim().isEmpty ||
        amountController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Fill all fields"),
        ),
      );
      return;
    }

    Navigator.pop(
      context,
      {
        "title": titleController.text.trim(),
        "amount": double.parse(
          amountController.text.trim(),
        ),
        "category": selectedCategory,
        "isIncome": isIncome,
        "date":
        selectedDate.millisecondsSinceEpoch,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F7FA),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding:
                const EdgeInsets.all(25),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.green,
                      Color(0xff00C853),
                    ],
                  ),
                  borderRadius:
                  BorderRadius.only(
                    bottomLeft:
                    Radius.circular(30),
                    bottomRight:
                    Radius.circular(30),
                  ),
                ),
                child: const Column(
                  children: [
                    SizedBox(height: 20),
                    Icon(
                      Icons.account_balance_wallet,
                      color: Colors.white,
                      size: 60,
                    ),
                    SizedBox(height: 10),
                    Text(
                      "Add Transaction",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight:
                        FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding:
                const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: ChoiceChip(
                            label:
                            const Text("Expense"),
                            selected:
                            !isIncome,
                            onSelected: (_) {
                              setState(() {
                                isIncome =
                                false;
                              });
                            },
                          ),
                        ),
                        const SizedBox(
                            width: 10),
                        Expanded(
                          child: ChoiceChip(
                            label:
                            const Text("Income"),
                            selected:
                            isIncome,
                            onSelected: (_) {
                              setState(() {
                                isIncome =
                                true;
                              });
                            },
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(
                        height: 20),

                    TextField(
                      controller:
                      titleController,
                      decoration:
                      InputDecoration(
                        labelText:
                        "Title",
                        prefixIcon:
                        const Icon(
                          Icons.edit,
                        ),
                        filled: true,
                        fillColor:
                        Colors.white,
                        border:
                        OutlineInputBorder(
                          borderRadius:
                          BorderRadius
                              .circular(
                              15),
                          borderSide:
                          BorderSide.none,
                        ),
                      ),
                    ),

                    const SizedBox(
                        height: 15),

                    TextField(
                      controller:
                      amountController,
                      keyboardType:
                      TextInputType
                          .number,
                      decoration:
                      InputDecoration(
                        labelText:
                        "Amount",
                        prefixIcon:
                        const Icon(
                          Icons.currency_rupee,
                        ),
                        filled: true,
                        fillColor:
                        Colors.white,
                        border:
                        OutlineInputBorder(
                          borderRadius:
                          BorderRadius
                              .circular(
                              15),
                          borderSide:
                          BorderSide.none,
                        ),
                      ),
                    ),

                    const SizedBox(
                        height: 20),

                    Align(
                      alignment:
                      Alignment.centerLeft,
                      child: Text(
                        "Category",
                        style:
                        Theme.of(context)
                            .textTheme
                            .titleMedium,
                      ),
                    ),

                    const SizedBox(
                        height: 10),

                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children:
                      CategoryData
                          .categories
                          .map(
                            (category) {
                          return ChoiceChip(
                            label: Text(
                              category["name"],
                            ),
                            selected:
                            selectedCategory ==
                                category[
                                "name"],
                            onSelected:
                                (_) {
                              setState(
                                    () {
                                  selectedCategory =
                                  category[
                                  "name"];
                                },
                              );
                            },
                          );
                        },
                      ).toList(),
                    ),

                    const SizedBox(
                        height: 20),

                    ListTile(
                      tileColor:
                      Colors.white,
                      shape:
                      RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius
                            .circular(
                            15),
                      ),
                      leading:
                      const Icon(
                        Icons.calendar_month,
                      ),
                      title: Text(
                        "${selectedDate.day}/${selectedDate.month}/${selectedDate.year}",
                      ),
                      onTap: () async {
                        DateTime?
                        picked =
                        await showDatePicker(
                          context:
                          context,
                          initialDate:
                          selectedDate,
                          firstDate:
                          DateTime(
                              2024),
                          lastDate:
                          DateTime(
                              2030),
                        );

                        if (picked !=
                            null) {
                          setState(() {
                            selectedDate =
                                picked;
                          });
                        }
                      },
                    ),

                    const SizedBox(
                        height: 30),

                    SizedBox(
                      width:
                      double.infinity,
                      height: 55,
                      child:
                      ElevatedButton(
                        onPressed:
                        saveTransaction,
                        style:
                        ElevatedButton
                            .styleFrom(
                          backgroundColor:
                          Colors.green,
                          shape:
                          RoundedRectangleBorder(
                            borderRadius:
                            BorderRadius
                                .circular(
                                15),
                          ),
                        ),
                        child:
                        const Text(
                          "Save Transaction",
                          style:
                          TextStyle(
                            color:
                            Colors.white,
                            fontSize:
                            18,
                            fontWeight:
                            FontWeight
                                .bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}