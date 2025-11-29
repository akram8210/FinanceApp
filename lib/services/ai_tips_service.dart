import 'package:household_expense_tracker_ai/models/income.dart';
import 'package:household_expense_tracker_ai/models/expense.dart';
import 'package:household_expense_tracker_ai/models/savings_goal.dart';

class MonthlyFinancialData {
  final List<Income> incomes;
  final List<Expense> expenses;
  final List<SavingsGoal> savingsGoals;
  final double totalIncome;
  final double totalExpenses;
  final double netBalance;
  final double totalSavings;

  MonthlyFinancialData({
    required this.incomes,
    required this.expenses,
    required this.savingsGoals,
    required this.totalIncome,
    required this.totalExpenses,
    required this.netBalance,
    required this.totalSavings,
  });
}

class AITipsService {
  /// Generate AI tips based on current financial data
  List<String> generateTips(MonthlyFinancialData currentData, 
                           [MonthlyFinancialData? previousData]) {
    List<String> tips = [];

    // Check for overspending
    if (previousData != null) {
      if (currentData.totalExpenses > previousData.totalExpenses * 1.1) {
        tips.add("You've spent ${(currentData.totalExpenses - previousData.totalExpenses).toStringAsFixed(2)} more this month than last month. Consider reviewing your expenses.");
      }
      
      // Check specific categories
      _checkCategorySpending(currentData, previousData, tips);
    }

    // Check savings progress
    _checkSavingsProgress(currentData, tips);

    // Check for low balance warnings
    if (currentData.netBalance < 0) {
      tips.add("Your balance is negative. Consider reducing expenses or increasing income.");
    } else if (currentData.netBalance < 100) {
      tips.add("Your remaining balance is low. Be careful with additional expenses.");
    }

    // Check if income is consistent
    if (currentData.totalIncome == 0) {
      tips.add("No income recorded this month. Consider adding your income sources.");
    }

    // Check for unused savings goals
    if (currentData.savingsGoals.isEmpty) {
      tips.add("You don't have any savings goals set up. Consider creating one to save for future expenses.");
    }

    // Return at most 3 tips to avoid overwhelming the user
    return tips.take(3).toList();
  }

  /// Check for overspending in specific categories
  void _checkCategorySpending(MonthlyFinancialData currentData, 
                             MonthlyFinancialData previousData, List<String> tips) {
    // Group expenses by category
    Map<String, double> currentExpensesByCategory = {};
    Map<String, double> previousExpensesByCategory = {};

    for (var expense in currentData.expenses) {
      currentExpensesByCategory[expense.category] = 
          (currentExpensesByCategory[expense.category] ?? 0) + expense.amount;
    }

    for (var expense in previousData.expenses) {
      previousExpensesByCategory[expense.category] = 
          (previousExpensesByCategory[expense.category] ?? 0) + expense.amount;
    }

    // Compare spending in each category
    for (var entry in currentExpensesByCategory.entries) {
      String category = entry.key;
      double currentAmount = entry.value;
      double previousAmount = previousExpensesByCategory[category] ?? 0;

      if (previousAmount > 0 && currentAmount > previousAmount * 1.3) {
        tips.add("You've spent ${(currentAmount - previousAmount).toStringAsFixed(2)} more on $category than last month.");
      }
    }
  }

  /// Check savings progress and provide tips
  void _checkSavingsProgress(MonthlyFinancialData currentData, List<String> tips) {
    for (var goal in currentData.savingsGoals) {
      if (goal.isCompleted) {
        tips.add("Congratulations! You've reached your savings goal for ${goal.name}.");
      } else if (goal.progressPercentage > 80) {
        tips.add("Great progress! You're close to reaching your ${goal.name} savings goal.");
      } else if (goal.currentAmount == 0) {
        tips.add("You haven't started saving for ${goal.name}. Consider making your first contribution.");
      }
    }
  }

  /// Placeholder for future AI API integration
  Future<List<String>> generateTipsWithAI(MonthlyFinancialData currentData) async {
    // This would be replaced with actual AI API call in the future
    // For now, return the rule-based tips
    return generateTips(currentData);
  }
}