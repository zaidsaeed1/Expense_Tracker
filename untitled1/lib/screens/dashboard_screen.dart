import 'dart:io';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';

import '../provider/expense_provider.dart';
import '../models/expense.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _name = 'User';
  int _avatarIndex = 0;
  double? _monthlyBudget;
  String? _imagePath; // profile image path

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _name = prefs.getString('profile_name') ?? 'User';
      _avatarIndex = prefs.getInt('profile_avatar_index') ?? 0;
      _imagePath = prefs.getString('profile_image_path');

      final budgetString = prefs.getString('profile_budget');
      if (budgetString != null) {
        _monthlyBudget = double.tryParse(budgetString);
      }
    });
  }

  Color _avatarColor() {
    switch (_avatarIndex) {
      case 1:
        return Colors.pinkAccent;
      case 2:
        return Colors.teal;
      default:
        return Colors.deepPurple;
    }
  }

  void _logout(BuildContext context) {
    Navigator.pushReplacementNamed(context, '/login');
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return "Good Morning";
    if (hour < 17) return "Good Afternoon";
    return "Good Evening";
  }

  @override
  Widget build(BuildContext context) {
    final expenses = context.watch<ExpenseProvider>().items;
    final now = DateTime.now();

    // Today’s total
    final todayTotal = expenses
        .where(
          (Expense e) =>
              e.date.year == now.year &&
              e.date.month == now.month &&
              e.date.day == now.day,
        )
        .fold<double>(0.0, (sum, e) => sum + e.amount);

    // This month’s total
    final monthTotal = expenses
        .where(
          (Expense e) => e.date.year == now.year && e.date.month == now.month,
        )
        .fold<double>(0.0, (sum, e) => sum + e.amount);

    double budgetUsedPercent = 0;
    double remainingBudget = 0;

    if (_monthlyBudget != null && _monthlyBudget! > 0) {
      budgetUsedPercent = (monthTotal / _monthlyBudget!).clamp(0.0, 1.0);
      remainingBudget = _monthlyBudget! - monthTotal;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Dashboard", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.deepPurple,
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      // ================= DRAWER =================
      drawer: Drawer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Bigger purple header with big avatar + greeting
            Container(
              color: Colors.deepPurple,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.only(
                    top: 32,
                    left: 16,
                    right: 16,
                    bottom: 40, // more height
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        radius: 60, // bigger avatar
                        backgroundColor: _avatarColor(),
                        backgroundImage: _imagePath != null
                            ? FileImage(File(_imagePath!))
                            : null,
                        child: _imagePath == null
                            ? const Icon(
                                Icons.person,
                                size: 60,
                                color: Colors.white,
                              )
                            : null,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        "${_greeting()}, $_name",
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Big "Profile Settings" button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                tileColor: Colors.deepPurple.shade50,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 14,
                ),
                leading: const Icon(
                  Icons.person,
                  color: Colors.deepPurple,
                  size: 28,
                ),
                title: const Text(
                  "Profile Settings",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                onTap: () async {
                  Navigator.pop(context); // close drawer
                  await Navigator.pushNamed(context, '/profile');
                  _loadProfileData(); // refresh data after returning
                },
              ),
            ),

            // Big "Logout" button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                tileColor: Colors.red.shade50,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 14,
                ),
                leading: const Icon(Icons.logout, color: Colors.red, size: 28),
                title: const Text(
                  "Logout",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.red,
                  ),
                ),
                onTap: () => _logout(context),
              ),
            ),
          ],
        ),
      ),

      // ================= BODY =================
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            // --------- PREMIUM OVERVIEW CARD (slightly smaller) ---------
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF7C4DFF), Color(0xFF651FFF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.deepPurple.withOpacity(0.25),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "This Month Overview",
                    style: TextStyle(fontSize: 16, color: Colors.white70),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Rs ${monthTotal.toStringAsFixed(0)}",
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Total spent in ${_monthName(now.month)}",
                    style: const TextStyle(fontSize: 12, color: Colors.white70),
                  ),
                  const SizedBox(height: 14),

                  Row(
                    children: [
                      Expanded(
                        child: _overviewStat(
                          icon: Icons.today,
                          label: "Today",
                          value: "Rs ${todayTotal.toStringAsFixed(0)}",
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _overviewStat(
                          icon: Icons.account_balance_wallet_outlined,
                          label: "Budget",
                          value: _monthlyBudget == null
                              ? "Not set"
                              : "Rs ${_monthlyBudget!.toStringAsFixed(0)}",
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  if (_monthlyBudget != null) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Budget usage",
                          style: TextStyle(fontSize: 12, color: Colors.white70),
                        ),
                        Text(
                          "${(budgetUsedPercent * 100).toStringAsFixed(1)}%",
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(50),
                      child: LinearProgressIndicator(
                        value: budgetUsedPercent,
                        minHeight: 8,
                        backgroundColor: Colors.white24,
                        color: budgetUsedPercent >= 1
                            ? Colors.red
                            : Colors.greenAccent,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      remainingBudget >= 0
                          ? "Remaining: Rs ${remainingBudget.toStringAsFixed(0)}"
                          : "Exceeded: Rs ${remainingBudget.abs().toStringAsFixed(0)}",
                      style: TextStyle(
                        fontSize: 11,
                        color: remainingBudget >= 0
                            ? Colors.greenAccent.shade100
                            : Colors.red.shade100,
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 26),

            // ---------- BIG TILES ----------
            _dashboardTile(
              context,
              title: "Add Expense",
              subtitle: "Quickly add a new expense",
              icon: Icons.add_circle_outline,
              route: '/add_expense',
              colors: const [Color(0xFF7C4DFF), Color(0xFFB388FF)],
            ),
            const SizedBox(height: 18),
            _dashboardTile(
              context,
              title: "Expense List",
              subtitle: "View and manage all expenses",
              icon: Icons.list_alt,
              route: '/expense_list',
              colors: const [Color(0xFFFFA726), Color(0xFFFFCC80)],
            ),
            const SizedBox(height: 18),
            _dashboardTile(
              context,
              title: "Monthly Summary",
              subtitle: "Charts & category breakdown",
              icon: Icons.bar_chart,
              route: '/summary',
              colors: const [Color(0xFF26A69A), Color(0xFF80CBC4)],
            ),
          ],
        ),
      ),
    );
  }

  Widget _overviewStat({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.18),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 18, color: Colors.white),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 11, color: Colors.white70),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _monthName(int m) {
    const names = [
      '',
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return names[m];
  }

  Widget _dashboardTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required String route,
    required List<Color> colors,
  }) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, route),
      child: Container(
        height: 110,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: colors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: colors.first.withOpacity(0.35),
              blurRadius: 16,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.18),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 32, color: Colors.white),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 18, color: Colors.white),
          ],
        ),
      ),
    );
  }
}
