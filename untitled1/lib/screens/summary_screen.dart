import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fl_chart/fl_chart.dart';

import '../provider/expense_provider.dart';
import '../models/expense.dart';

class SummaryScreen extends StatefulWidget {
  const SummaryScreen({super.key});

  @override
  State<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends State<SummaryScreen> {
  double? _monthlyBudget;

  @override
  void initState() {
    super.initState();
    _loadBudget();
  }

  Future<void> _loadBudget() async {
    final prefs = await SharedPreferences.getInstance();
    final budgetString = prefs.getString('profile_budget');

    if (budgetString != null) {
      setState(() {
        _monthlyBudget = double.tryParse(budgetString);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final expenses = context.watch<ExpenseProvider>().items;

    // Filter: only current month + year
    final now = DateTime.now();
    final currentMonthExpenses = expenses.where((Expense e) {
      return e.date.year == now.year && e.date.month == now.month;
    }).toList();

    // Group by category
    final Map<String, double> summary = {};
    for (final e in currentMonthExpenses) {
      summary[e.category] = (summary[e.category] ?? 0) + e.amount;
    }

    final double total = summary.values.fold(0.0, (sum, value) => sum + value);

    double budgetUsedPercent = 0;
    double remainingBudget = 0;

    if (_monthlyBudget != null && _monthlyBudget! > 0) {
      budgetUsedPercent = (total / _monthlyBudget!).clamp(0.0, 1.0);
      remainingBudget = _monthlyBudget! - total;
    }

    // ----- Data for bar chart -----
    final categories = summary.keys.toList();
    final maxAmount = summary.values.isEmpty
        ? 0.0
        : summary.values.reduce((a, b) => a > b ? a : b);

    final barGroups = List.generate(categories.length, (index) {
      final amount = summary[categories[index]]!;
      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: amount,
            width: 18,
            borderRadius: BorderRadius.circular(6),
            color: Colors.deepPurple,
          ),
        ],
      );
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Monthly Summary",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.deepPurple,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: summary.isEmpty
            ? const Center(
                child: Text(
                  "No expenses for this month yet",
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ------------------ TOTAL SPENDING ------------------
                  const Text(
                    "Total Spending (This Month)",
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    "Rs ${total.toStringAsFixed(0)}",
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple,
                    ),
                  ),

                  const SizedBox(height: 25),

                  // ------------------ BUDGET SECTION ------------------
                  if (_monthlyBudget != null) ...[
                    const Text(
                      "Budget Usage",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),

                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: budgetUsedPercent,
                        minHeight: 10,
                        backgroundColor: Colors.grey[300],
                        color: budgetUsedPercent >= 1
                            ? Colors.red
                            : Colors.deepPurple,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      "Used: ${(budgetUsedPercent * 100).toStringAsFixed(1)}%",
                      style: TextStyle(
                        fontSize: 16,
                        color: budgetUsedPercent >= 1
                            ? Colors.red
                            : Colors.black87,
                      ),
                    ),

                    Text(
                      remainingBudget >= 0
                          ? "Remaining Budget: Rs ${remainingBudget.toStringAsFixed(0)}"
                          : "Exceeded by: Rs ${remainingBudget.abs().toStringAsFixed(0)}",
                      style: TextStyle(
                        fontSize: 16,
                        color: remainingBudget >= 0 ? Colors.green : Colors.red,
                      ),
                    ),

                    const SizedBox(height: 30),
                  ],

                  // ------------------ BAR CHART ------------------
                  if (summary.isNotEmpty) ...[
                    const Text(
                      "Spending by Category (Chart)",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 220,
                      child: Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 2,
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: BarChart(
                            BarChartData(
                              maxY: (maxAmount == 0 ? 1 : maxAmount) * 1.2,
                              gridData: FlGridData(show: false),
                              borderData: FlBorderData(show: false),
                              titlesData: FlTitlesData(
                                leftTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    reservedSize: 40,
                                    interval: maxAmount == 0
                                        ? 1
                                        : (maxAmount / 4).ceilToDouble(),
                                    getTitlesWidget: (value, meta) {
                                      return Text(
                                        value.toInt().toString(),
                                        style: const TextStyle(fontSize: 10),
                                      );
                                    },
                                  ),
                                ),
                                bottomTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    getTitlesWidget: (value, meta) {
                                      final i = value.toInt();
                                      if (i < 0 || i >= categories.length) {
                                        return const SizedBox.shrink();
                                      }
                                      return Padding(
                                        padding: const EdgeInsets.only(top: 4),
                                        child: Text(
                                          categories[i],
                                          style: const TextStyle(fontSize: 10),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                topTitles: AxisTitles(
                                  sideTitles: SideTitles(showTitles: false),
                                ),
                                rightTitles: AxisTitles(
                                  sideTitles: SideTitles(showTitles: false),
                                ),
                              ),
                              barGroups: barGroups,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // ------------------ CATEGORY BREAKDOWN LIST ------------------
                  const Text(
                    "By Category",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),

                  Expanded(
                    child: ListView(
                      children: summary.entries.map((entry) {
                        final category = entry.key;
                        final amount = entry.value;
                        final percent = total == 0 ? 0.0 : amount / total;

                        return Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 2,
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.category,
                                  color: Colors.deepPurple,
                                ),
                                const SizedBox(width: 15),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        category,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(10),
                                        child: LinearProgressIndicator(
                                          value: percent,
                                          minHeight: 6,
                                          backgroundColor: Colors.grey[300],
                                          color: Colors.deepPurple,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 15),
                                Text(
                                  "Rs ${amount.toStringAsFixed(0)}",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.deepPurple,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
