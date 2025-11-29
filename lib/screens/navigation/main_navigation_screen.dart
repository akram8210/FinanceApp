import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:household_expense_tracker_ai/screens/dashboard/dashboard_screen.dart';
import 'package:household_expense_tracker_ai/screens/income/income_screen.dart';
import 'package:household_expense_tracker_ai/screens/expense/expense_screen.dart';
import 'package:household_expense_tracker_ai/screens/savings/savings_screen.dart';
import 'package:household_expense_tracker_ai/screens/settings/settings_screen.dart';

class MainNavigationScreen extends ConsumerStatefulWidget {
  @override
  _MainNavigationScreenState createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends ConsumerState<MainNavigationScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    DashboardScreen(),
    IncomeScreen(),
    ExpenseScreen(),
    SavingsScreen(),
    SettingsScreen(),
  ];

  final List<String> _titles = [
    'Dashboard',
    'Income',
    'Expenses',
    'Savings',
    'Settings',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_selectedIndex]),
      ),
      body: _screens[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (int index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.attach_money),
            label: 'Income',
          ),
          NavigationDestination(
            icon: Icon(Icons.money_off),
            label: 'Expenses',
          ),
          NavigationDestination(
            icon: Icon(Icons.savings),
            label: 'Savings',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}