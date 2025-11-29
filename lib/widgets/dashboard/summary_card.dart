import 'package:flutter/material.dart';
import 'package:household_expense_tracker_ai/utils/date_utils.dart';

class SummaryCard extends StatelessWidget {
  final double totalIncome;
  final double totalExpenses;
  final double netBalance;
  final double totalSavings;

  const SummaryCard({
    Key? key,
    required this.totalIncome,
    required this.totalExpenses,
    required this.netBalance,
    required this.totalSavings,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              'Financial Summary',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildSummaryItem(
                  context,
                  'Income',
                  DateUtils.formatCurrency(totalIncome),
                  Colors.green,
                ),
                _buildSummaryItem(
                  context,
                  'Expenses',
                  DateUtils.formatCurrency(totalExpenses),
                  Colors.red,
                ),
              ],
            ),
            SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildSummaryItem(
                  context,
                  'Balance',
                  DateUtils.formatCurrency(netBalance),
                  netBalance >= 0 ? Colors.green : Colors.red,
                ),
                _buildSummaryItem(
                  context,
                  'Savings',
                  DateUtils.formatCurrency(totalSavings),
                  Colors.blue,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(BuildContext context, String title, String value, Color color) {
    return Container(
      width: 150,
      child: Column(
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}