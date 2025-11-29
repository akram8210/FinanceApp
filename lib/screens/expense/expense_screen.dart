import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:household_expense_tracker_ai/providers/auth_provider.dart';
import 'package:household_expense_tracker_ai/services/database_service.dart';
import 'package:household_expense_tracker_ai/models/expense.dart';
import 'package:household_expense_tracker_ai/utils/date_utils.dart';

class ExpenseScreen extends ConsumerStatefulWidget {
  @override
  _ExpenseScreenState createState() => _ExpenseScreenState();
}

class _ExpenseScreenState extends ConsumerState<ExpenseScreen> {
  final DatabaseService _databaseService = DatabaseService();
  DateTime _currentMonth = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final userId = ref.watch(authStateProvider).user?.uid;
    if (userId == null) return Container();

    return Scaffold(
      appBar: AppBar(
        title: Text('Expenses'),
      ),
      body: Column(
        children: [
          _buildMonthSelector(),
          Expanded(
            child: StreamBuilder<List<Expense>>(
              stream: _databaseService.getExpensesForMonth(
                userId, 
                _currentMonth.month, 
                _currentMonth.year
              ),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return Center(child: CircularProgressIndicator());
                }

                final expenses = snapshot.data!;

                if (expenses.isEmpty) {
                  return Center(
                    child: Text('No expense records for this month'),
                  );
                }

                return ListView.builder(
                  padding: EdgeInsets.all(16.0),
                  itemCount: expenses.length,
                  itemBuilder: (context, index) {
                    final expense = expenses[index];
                    return Card(
                      margin: EdgeInsets.only(bottom: 8.0),
                      child: ListTile(
                        title: Text(expense.destinationName),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${DateUtils.formatDate(expense.date)} • ${expense.category}'),
                            if (expense.notes != null && expense.notes!.isNotEmpty)
                              Text(expense.notes!, style: TextStyle(fontSize: 12)),
                          ],
                        ),
                        trailing: Text(
                          '\$${expense.amount.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.red,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddExpenseDialog(context, userId),
        child: Icon(Icons.add),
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

  void _showAddExpenseDialog(BuildContext context, String userId) {
    final _formKey = GlobalKey<FormState>();
    final _dateController = TextEditingController(text: DateTime.now().toString().split(' ')[0]);
    final _amountController = TextEditingController();
    final _destinationNameController = TextEditingController();
    final _categoryController = TextEditingController();
    final _paymentMethodController = TextEditingController();
    final _notesController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Add Expense'),
          content: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: _dateController,
                    decoration: InputDecoration(labelText: 'Date'),
                    readOnly: true,
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2101),
                      );
                      if (date != null) {
                        _dateController.text = date.toString().split(' ')[0];
                      }
                    },
                  ),
                  TextFormField(
                    controller: _amountController,
                    decoration: InputDecoration(labelText: 'Amount'),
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
                    controller: _destinationNameController,
                    decoration: InputDecoration(labelText: 'Destination'),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter a destination';
                      }
                      return null;
                    },
                  ),
                  TextFormField(
                    controller: _categoryController,
                    decoration: InputDecoration(labelText: 'Category'),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter a category';
                      }
                      return null;
                    },
                  ),
                  TextFormField(
                    controller: _paymentMethodController,
                    decoration: InputDecoration(labelText: 'Payment Method (Optional)'),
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
                    final expense = Expense(
                      id: '', // Will be generated by Firestore
                      userId: userId,
                      date: DateTime.parse(_dateController.text),
                      amount: double.parse(_amountController.text),
                      destinationName: _destinationNameController.text,
                      category: _categoryController.text,
                      paymentMethod: _paymentMethodController.text.isEmpty ? null : _paymentMethodController.text,
                      notes: _notesController.text.isEmpty ? null : _notesController.text,
                      month: DateTime.parse(_dateController.text).month,
                      year: DateTime.parse(_dateController.text).year,
                    );
                    
                    await _databaseService.addExpense(expense);
                    Navigator.of(context).pop();
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error adding expense: $e')),
                    );
                  }
                }
              },
              child: Text('Add'),
            ),
          ],
        );
      },
    );
  }
}