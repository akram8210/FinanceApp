import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:household_expense_tracker_ai/providers/auth_provider.dart';
import 'package:household_expense_tracker_ai/services/database_service.dart';
import 'package:household_expense_tracker_ai/models/savings_goal.dart';
import 'package:household_expense_tracker_ai/models/savings_transaction.dart';
import 'package:household_expense_tracker_ai/utils/date_utils.dart';

class SavingsScreen extends ConsumerStatefulWidget {
  @override
  _SavingsScreenState createState() => _SavingsScreenState();
}

class _SavingsScreenState extends ConsumerState<SavingsScreen> {
  final DatabaseService _databaseService = DatabaseService();

  @override
  Widget build(BuildContext context) {
    final userId = ref.watch(authStateProvider).user?.uid;
    if (userId == null) return Container();

    return Scaffold(
      appBar: AppBar(
        title: Text('Savings'),
      ),
      body: StreamBuilder<List<SavingsGoal>>(
        stream: _databaseService.getSavingsGoals(userId),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return Center(child: CircularProgressIndicator());
          }

          final savingsGoals = snapshot.data!;

          if (savingsGoals.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.savings,
                    size: 80,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'No savings goals yet',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Create your first savings goal to start saving',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: EdgeInsets.all(16.0),
            itemCount: savingsGoals.length,
            itemBuilder: (context, index) {
              final goal = savingsGoals[index];
              return Card(
                margin: EdgeInsets.only(bottom: 16.0),
                child: ExpansionTile(
                  title: Text(
                    goal.name,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  subtitle: Text(
                    '\$${goal.currentAmount.toStringAsFixed(2)} of \$${goal.targetAmount.toStringAsFixed(2)}',
                    style: TextStyle(
                      color: goal.isCompleted ? Colors.green : null,
                    ),
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${goal.progressPercentage.toStringAsFixed(1)}%',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      SizedBox(height: 4),
                      LinearProgressIndicator(
                        value: goal.progressPercentage / 100,
                        backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          goal.isCompleted 
                            ? Colors.green 
                            : Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  children: [
                    Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (goal.deadline != null)
                            Text(
                              'Deadline: ${DateUtils.formatDate(goal.deadline!)}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          if (goal.notes != null && goal.notes!.isNotEmpty)
                            Text(
                              'Notes: ${goal.notes}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () => _showAddTransactionDialog(
                                    context, 
                                    userId, 
                                    goal.id, 
                                    TransactionType.deposit
                                  ),
                                  icon: Icon(Icons.add),
                                  label: Text('Add Savings'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                    foregroundColor: Colors.white,
                                  ),
                                ),
                              ),
                              SizedBox(width: 8),
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () => _showAddTransactionDialog(
                                    context, 
                                    userId, 
                                    goal.id, 
                                    TransactionType.withdraw
                                  ),
                                  icon: Icon(Icons.remove),
                                  label: Text('Withdraw'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red,
                                    foregroundColor: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddGoalDialog(context),
        child: Icon(Icons.add),
      ),
    );
  }

  void _showAddGoalDialog(BuildContext context) {
    final _formKey = GlobalKey<FormState>();
    final _nameController = TextEditingController();
    final _targetAmountController = TextEditingController();
    final _notesController = TextEditingController();
    final _deadlineController = TextEditingController(text: '');
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Create Savings Goal'),
          content: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: InputDecoration(labelText: 'Goal Name'),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter a goal name';
                      }
                      return null;
                    },
                  ),
                  TextFormField(
                    controller: _targetAmountController,
                    decoration: InputDecoration(labelText: 'Target Amount'),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter a target amount';
                      }
                      if (double.tryParse(value) == null || double.parse(value) <= 0) {
                        return 'Please enter a valid amount';
                      }
                      return null;
                    },
                  ),
                  TextFormField(
                    controller: _deadlineController,
                    decoration: InputDecoration(labelText: 'Deadline (Optional)'),
                    readOnly: true,
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate: DateTime(2101),
                      );
                      if (date != null) {
                        _deadlineController.text = date.toString().split(' ')[0];
                      }
                    },
                  ),
                  TextFormField(
                    controller: _notesController,
                    decoration: InputDecoration(labelText: 'Notes (Optional)'),
                    maxLines: 3,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                if (_formKey.currentState!.validate()) {
                  try {
                    final userId = ref.read(authStateProvider).user?.uid;
                    if (userId == null) return;

                    final goal = SavingsGoal(
                      id: '', // Will be generated by Firestore
                      userId: userId,
                      name: _nameController.text,
                      targetAmount: double.parse(_targetAmountController.text),
                      currentAmount: 0.0,
                      deadline: _deadlineController.text.isEmpty 
                        ? null 
                        : DateTime.parse(_deadlineController.text),
                      notes: _notesController.text.isEmpty ? null : _notesController.text,
                    );
                    
                    await _databaseService.addSavingsGoal(goal);
                    Navigator.of(context).pop();
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error creating savings goal: $e')),
                    );
                  }
                }
              },
              child: Text('Create'),
            ),
          ],
        );
      },
    );
  }

  void _showAddTransactionDialog(
    BuildContext context, 
    String userId, 
    String goalId, 
    TransactionType type
  ) {
    final _formKey = GlobalKey<FormState>();
    final _amountController = TextEditingController();
    final _notesController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(type == TransactionType.deposit ? 'Add Savings' : 'Withdraw Funds'),
          content: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _amountController,
                  decoration: InputDecoration(
                    labelText: 'Amount',
                    prefixIcon: Icon(type == TransactionType.deposit ? Icons.add : Icons.remove),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter an amount';
                    }
                    if (double.tryParse(value) == null || double.parse(value) <= 0) {
                      return 'Please enter a valid amount';
                    }
                    return null;
                  },
                ),
                TextFormField(
                  controller: _notesController,
                  decoration: InputDecoration(labelText: 'Notes (Optional)'),
                  maxLines: 3,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                if (_formKey.currentState!.validate()) {
                  try {
                    final transaction = SavingsTransaction(
                      id: '', // Will be generated by Firestore
                      goalId: goalId,
                      date: DateTime.now(),
                      amount: double.parse(_amountController.text),
                      type: type,
                      notes: _notesController.text.isEmpty ? null : _notesController.text,
                    );
                    
                    // Update the goal amount
                    final goalSnapshot = await _databaseService
                        .userSavingsGoalsRef(userId)
                        .doc(goalId)
                        .get();
                    
                    if (goalSnapshot.exists) {
                      final currentAmount = (goalSnapshot.data()?['currentAmount'] as num?)?.toDouble() ?? 0.0;
                      final newAmount = type == TransactionType.deposit 
                        ? currentAmount + transaction.amount
                        : currentAmount - transaction.amount;
                      
                      await _databaseService.userSavingsGoalsRef(userId).doc(goalId).update({
                        'currentAmount': newAmount,
                      });
                    }
                    
                    await _databaseService.addSavingsTransaction(transaction);
                    Navigator.of(context).pop();
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error adding transaction: $e')),
                    );
                  }
                }
              },
              child: Text(type == TransactionType.deposit ? 'Add' : 'Withdraw'),
            ),
          ],
        );
      },
    );
  }
}