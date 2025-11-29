import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:household_expense_tracker_ai/providers/auth_provider.dart';
import 'package:household_expense_tracker_ai/services/database_service.dart';
import 'package:household_expense_tracker_ai/services/ai_tips_service.dart';
import 'package:household_expense_tracker_ai/models/income.dart';
import 'package:household_expense_tracker_ai/models/expense.dart';
import 'package:household_expense_tracker_ai/models/savings_goal.dart';
import 'package:household_expense_tracker_ai/widgets/dashboard/summary_card.dart';
import 'package:household_expense_tracker_ai/widgets/dashboard/ai_tips_card.dart';
import 'package:household_expense_tracker_ai/widgets/dashboard/monthly_chart.dart';
import 'package:household_expense_tracker_ai/widgets/dashboard/category_chart.dart';
import 'package:household_expense_tracker_ai/widgets/dashboard/savings_progress_card.dart';
import 'package:household_expense_tracker_ai/utils/date_utils.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  final DatabaseService _databaseService = DatabaseService();
  final AITipsService _aiTipsService = AITipsService();
  DateTime _currentMonth = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final userId = ref.watch(authStateProvider).user?.uid;
    if (userId == null) return Container();

    return Scaffold(
      appBar: AppBar(
        title: Text('Dashboard'),
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () {
              ref.read(authStateProvider.notifier).signOut();
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildMonthSelector(),
            SizedBox(height: 16),
            StreamBuilder<List<Income>>(
              stream: _databaseService.getIncomesForMonth(
                userId, 
                _currentMonth.month, 
                _currentMonth.year
              ),
              builder: (context, incomeSnapshot) {
                if (!incomeSnapshot.hasData) {
                  return Center(child: CircularProgressIndicator());
                }
                
                final incomes = incomeSnapshot.data!;
                
                return StreamBuilder<List<Expense>>(
                  stream: _databaseService.getExpensesForMonth(
                    userId, 
                    _currentMonth.month, 
                    _currentMonth.year
                  ),
                  builder: (context, expenseSnapshot) {
                    if (!expenseSnapshot.hasData) {
                      return Center(child: CircularProgressIndicator());
                    }
                    
                    final expenses = expenseSnapshot.data!;
                    
                    return StreamBuilder<List<SavingsGoal>>(
                      stream: _databaseService.getSavingsGoals(userId),
                      builder: (context, savingsSnapshot) {
                        if (!savingsSnapshot.hasData) {
                          return Center(child: CircularProgressIndicator());
                        }
                        
                        final savingsGoals = savingsSnapshot.data!;
                        
                        // Calculate financial data
                        final totalIncome = incomes.fold(0.0, (sum, income) => sum + income.amount);
                        final totalExpenses = expenses.fold(0.0, (sum, expense) => sum + expense.amount);
                        final netBalance = totalIncome - totalExpenses;
                        final totalSavings = savingsGoals.fold(0.0, (sum, goal) => sum + goal.currentAmount);
                        
                        return Column(
                          children: [
                            SummaryCard(
                              totalIncome: totalIncome,
                              totalExpenses: totalExpenses,
                              netBalance: netBalance,
                              totalSavings: totalSavings,
                            ),
                            SizedBox(height: 16),
                            MonthlyChart(
                              incomes: incomes,
                              expenses: expenses,
                              month: _currentMonth,
                            ),
                            SizedBox(height: 16),
                            CategoryChart(
                              expenses: expenses,
                            ),
                            SizedBox(height: 16),
                            AI_TipsCard(
                              currentData: MonthlyFinancialData(
                                incomes: incomes,
                                expenses: expenses,
                                savingsGoals: savingsGoals,
                                totalIncome: totalIncome,
                                totalExpenses: totalExpenses,
                                netBalance: netBalance,
                                totalSavings: totalSavings,
                              ),
                            ),
                            SizedBox(height: 16),
                            SavingsProgressCard(
                              savingsGoals: savingsGoals,
                            ),
                          ],
                        );
                      },
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthSelector() {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              icon: Icon(Icons.chevron_left),
              onPressed: () {
                setState(() {
                  _currentMonth = DateTime(_currentMonth.year, _currentMonth.month - 1, 1);
                });
              },
            ),
            Text(
              '${DateUtils.monthName(_currentMonth.month)} ${_currentMonth.year}',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            IconButton(
              icon: Icon(Icons.chevron_right),
              onPressed: () {
                setState(() {
                  _currentMonth = DateTime(_currentMonth.year, _currentMonth.month + 1, 1);
                });
              },
            ),
          ],
        ),
      ),
    );
  }
}