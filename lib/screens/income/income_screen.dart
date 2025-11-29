import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:household_expense_tracker_ai/providers/auth_provider.dart';
import 'package:household_expense_tracker_ai/services/database_service.dart';
import 'package:household_expense_tracker_ai/models/income.dart';
import 'package:household_expense_tracker_ai/utils/date_utils.dart';

class IncomeScreen extends ConsumerStatefulWidget {
  @override
  _IncomeScreenState createState() => _IncomeScreenState();
}

class _IncomeScreenState extends ConsumerState<IncomeScreen> {
  final DatabaseService _databaseService = DatabaseService();
  DateTime _currentMonth = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final userId = ref.watch(authStateProvider).user?.uid;
    if (userId == null) return Container();

    return Scaffold(
      appBar: AppBar(
        title: Text('Income'),
      ),
      body: Column(
        children: [
          _buildMonthSelector(),
          Expanded(
            child: StreamBuilder<List<Income>>(
              stream: _databaseService.getIncomesForMonth(
                userId, 
                _currentMonth.month, 
                _currentMonth.year
              ),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return Center(child: CircularProgressIndicator());
                }

                final incomes = snapshot.data!;

                if (incomes.isEmpty) {
                  return Center(
                    child: Text('No income records for this month'),
                  );
                }

                return ListView.builder(
                  padding: EdgeInsets.all(16.0),
                  itemCount: incomes.length,
                  itemBuilder: (context, index) {
                    final income = incomes[index];
                    return Card(
                      margin: EdgeInsets.only(bottom: 8.0),
                      child: ListTile(
                        title: Text(income.sourceName),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${DateUtils.formatDate(income.date)} • ${income.category}'),
                            if (income.notes != null && income.notes!.isNotEmpty)
                              Text(income.notes!, style: TextStyle(fontSize: 12)),
                          ],
                        ),
                        trailing: Text(
                          '\$${income.amount.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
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
        onPressed: () => _showAddIncomeDialog(context, userId),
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

  void _showAddIncomeDialog(BuildContext context, String userId) {
    final _formKey = GlobalKey<FormState>();
    final _dateController = TextEditingController(text: DateTime.now().toString().split(' ')[0]);
    final _amountController = TextEditingController();
    final _sourceNameController = TextEditingController();
    final _categoryController = TextEditingController();
    final _notesController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Add Income'),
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
                    controller: _sourceNameController,
                    decoration: InputDecoration(labelText: 'Source Name'),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter a source name';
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
                    final income = Income(
                      id: '', // Will be generated by Firestore
                      userId: userId,
                      date: DateTime.parse(_dateController.text),
                      amount: double.parse(_amountController.text),
                      sourceName: _sourceNameController.text,
                      category: _categoryController.text,
                      notes: _notesController.text.isEmpty ? null : _notesController.text,
                      month: DateTime.parse(_dateController.text).month,
                      year: DateTime.parse(_dateController.text).year,
                    );
                    
                    await _databaseService.addIncome(income);
                    Navigator.of(context).pop();
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error adding income: $e')),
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