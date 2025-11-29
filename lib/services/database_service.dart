import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:household_expense_tracker_ai/models/income.dart';
import 'package:household_expense_tracker_ai/models/expense.dart';
import 'package:household_expense_tracker_ai/models/fixed_item.dart';
import 'package:household_expense_tracker_ai/models/savings_goal.dart';
import 'package:household_expense_tracker_ai/models/savings_transaction.dart';
import 'package:household_expense_tracker_ai/models/user_settings.dart';

class DatabaseService {
  static const String _usersCollection = 'users';
  static const String _incomesCollection = 'incomes';
  static const String _expensesCollection = 'expenses';
  static const String _fixedItemsCollection = 'fixedItems';
  static const String _savingsGoalsCollection = 'savingsGoals';
  static const String _savingsTransactionsCollection = 'savingsTransactions';
  static const String _userSettingsCollection = 'userSettings';

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get user document reference
  DocumentReference userRef(String userId) => _firestore.collection(_usersCollection).doc(userId);

  // Get user settings document reference
  DocumentReference userSettingsRef(String userId) => 
      _firestore.collection(_userSettingsCollection).doc(userId);

  // Income operations
  CollectionReference userIncomesRef(String userId) => 
      userRef(userId).collection(_incomesCollection);

  Future<String> addIncome(Income income) async {
    try {
      final docRef = await userIncomesRef(income.userId).add(income.toMap());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to add income: $e');
    }
  }

  Future<void> updateIncome(Income income) async {
    try {
      await userIncomesRef(income.userId).doc(income.id).update(income.toMap()..remove('id'));
    } catch (e) {
      throw Exception('Failed to update income: $e');
    }
  }

  Future<void> deleteIncome(String userId, String incomeId) async {
    try {
      await userIncomesRef(userId).doc(incomeId).delete();
    } catch (e) {
      throw Exception('Failed to delete income: $e');
    }
  }

  Stream<List<Income>> getIncomesForMonth(String userId, int month, int year) {
    return userIncomesRef(userId)
        .where('month', isEqualTo: month)
        .where('year', isEqualTo: year)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Income.fromMap(doc.data(), doc.id))
            .toList());
  }

  // Expense operations
  CollectionReference userExpensesRef(String userId) => 
      userRef(userId).collection(_expensesCollection);

  Future<String> addExpense(Expense expense) async {
    try {
      final docRef = await userExpensesRef(expense.userId).add(expense.toMap());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to add expense: $e');
    }
  }

  Future<void> updateExpense(Expense expense) async {
    try {
      await userExpensesRef(expense.userId).doc(expense.id).update(expense.toMap()..remove('id'));
    } catch (e) {
      throw Exception('Failed to update expense: $e');
    }
  }

  Future<void> deleteExpense(String userId, String expenseId) async {
    try {
      await userExpensesRef(userId).doc(expenseId).delete();
    } catch (e) {
      throw Exception('Failed to delete expense: $e');
    }
  }

  Stream<List<Expense>> getExpensesForMonth(String userId, int month, int year) {
    return userExpensesRef(userId)
        .where('month', isEqualTo: month)
        .where('year', isEqualTo: year)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Expense.fromMap(doc.data(), doc.id))
            .toList());
  }

  // Fixed item operations
  CollectionReference userFixedItemsRef(String userId) => 
      userRef(userId).collection(_fixedItemsCollection);

  Future<String> addFixedItem(FixedItem fixedItem) async {
    try {
      final docRef = await userFixedItemsRef(fixedItem.userId).add(fixedItem.toMap());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to add fixed item: $e');
    }
  }

  Future<void> updateFixedItem(FixedItem fixedItem) async {
    try {
      await userFixedItemsRef(fixedItem.userId).doc(fixedItem.id).update(fixedItem.toMap()..remove('id'));
    } catch (e) {
      throw Exception('Failed to update fixed item: $e');
    }
  }

  Future<void> deleteFixedItem(String userId, String fixedItemId) async {
    try {
      await userFixedItemsRef(userId).doc(fixedItemId).delete();
    } catch (e) {
      throw Exception('Failed to delete fixed item: $e');
    }
  }

  Stream<List<FixedItem>> getFixedItems(String userId) {
    return userFixedItemsRef(userId)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => FixedItem.fromMap(doc.data(), doc.id))
            .toList());
  }

  // Savings goal operations
  CollectionReference userSavingsGoalsRef(String userId) => 
      userRef(userId).collection(_savingsGoalsCollection);

  Future<String> addSavingsGoal(SavingsGoal savingsGoal) async {
    try {
      final docRef = await userSavingsGoalsRef(savingsGoal.userId).add(savingsGoal.toMap());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to add savings goal: $e');
    }
  }

  Future<void> updateSavingsGoal(SavingsGoal savingsGoal) async {
    try {
      await userSavingsGoalsRef(savingsGoal.userId).doc(savingsGoal.id).update(savingsGoal.toMap()..remove('id'));
    } catch (e) {
      throw Exception('Failed to update savings goal: $e');
    }
  }

  Future<void> deleteSavingsGoal(String userId, String savingsGoalId) async {
    try {
      // First delete all associated transactions
      final transactions = await userSavingsTransactionsRef(userId)
          .where('goalId', isEqualTo: savingsGoalId)
          .get();
      
      for (var transaction in transactions.docs) {
        await transaction.reference.delete();
      }
      
      // Then delete the goal
      await userSavingsGoalsRef(userId).doc(savingsGoalId).delete();
    } catch (e) {
      throw Exception('Failed to delete savings goal: $e');
    }
  }

  Stream<List<SavingsGoal>> getSavingsGoals(String userId) {
    return userSavingsGoalsRef(userId)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => SavingsGoal.fromMap(doc.data(), doc.id))
            .toList());
  }

  // Savings transaction operations
  CollectionReference userSavingsTransactionsRef(String userId) => 
      userRef(userId).collection(_savingsTransactionsCollection);

  Future<String> addSavingsTransaction(SavingsTransaction transaction) async {
    try {
      final docRef = await userSavingsTransactionsRef(transaction.goalId).add(transaction.toMap());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to add savings transaction: $e');
    }
  }

  Future<void> updateSavingsTransaction(SavingsTransaction transaction) async {
    try {
      await userSavingsTransactionsRef(transaction.goalId).doc(transaction.id)
          .update(transaction.toMap()..remove('id'));
    } catch (e) {
      throw Exception('Failed to update savings transaction: $e');
    }
  }

  Future<void> deleteSavingsTransaction(String userId, String transactionId) async {
    try {
      await userSavingsTransactionsRef(userId).doc(transactionId).delete();
    } catch (e) {
      throw Exception('Failed to delete savings transaction: $e');
    }
  }

  Stream<List<SavingsTransaction>> getSavingsTransactions(String userId, String goalId) {
    return userSavingsTransactionsRef(userId)
        .where('goalId', isEqualTo: goalId)
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => SavingsTransaction.fromMap(doc.data(), doc.id))
            .toList());
  }

  // User settings operations
  Future<void> saveUserSettings(UserSettings settings) async {
    try {
      await userSettingsRef(settings.userId).set(settings.toMap());
    } catch (e) {
      throw Exception('Failed to save user settings: $e');
    }
  }

  Stream<UserSettings> getUserSettings(String userId) {
    return userSettingsRef(userId).snapshots().map((snapshot) {
      if (snapshot.exists) {
        return UserSettings.fromMap(snapshot.data()!);
      } else {
        // Return default settings if none exist
        return UserSettings(
          userId: userId,
          languageCode: 'en',
          themeMode: 'system',
          currency: 'USD',
          lowMoneyThreshold: 100.0,
          defaultIncomeCategories: ['Salary', 'Freelance', 'Investment', 'Other'],
          defaultExpenseCategories: ['Food', 'Transport', 'Rent', 'Utilities', 'Entertainment', 'Shopping', 'Health', 'Other'],
        );
      }
    });
  }
}