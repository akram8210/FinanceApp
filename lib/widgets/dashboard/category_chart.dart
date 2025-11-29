import 'package:flutter/material.dart';
import 'package:charts_flutter/flutter.dart' as charts;
import 'package:household_expense_tracker_ai/models/expense.dart';

class CategoryChart extends StatelessWidget {
  final List<Expense> expenses;

  const CategoryChart({
    Key? key,
    required this.expenses,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Group expenses by category
    final categoryTotals = <String, double>{};
    
    for (var expense in expenses) {
      categoryTotals[expense.category] = 
          (categoryTotals[expense.category] ?? 0) + expense.amount;
    }

    // Prepare data for the chart
    final data = categoryTotals.entries.map((entry) {
      return ChartData(
        entry.key, 
        entry.value, 
        _getColorForCategory(entry.key),
      );
    }).toList();

    // Create the chart
    final seriesList = [
      charts.Series<ChartData, String>(
        id: 'Categories',
        domainFn: (ChartData chartData, _) => chartData.label,
        measureFn: (ChartData chartData, _) => chartData.value,
        colorFn: (ChartData chartData, _) => charts.ColorUtil.fromDartColor(chartData.color),
        data: data,
      ),
    ];

    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Expense Categories',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16),
            Container(
              height: expenses.length > 0 ? 200 : 100,
              child: expenses.length > 0
                  ? charts.BarChart(
                      seriesList,
                      animate: true,
                      vertical: false,
                      barRendererDecorator: charts.BarLabelDecorator<String>(),
                      domainAxis: charts.OrdinalAxisSpec(),
                    )
                  : Center(
                      child: Text(
                        'No expenses to display',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getColorForCategory(String category) {
    // Assign colors based on category
    switch (category.toLowerCase()) {
      case 'food':
        return Colors.orange;
      case 'transport':
        return Colors.blue;
      case 'rent':
        return Colors.purple;
      case 'utilities':
        return Colors.green;
      case 'entertainment':
        return Colors.pink;
      case 'shopping':
        return Colors.teal;
      case 'health':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}

class ChartData {
  final String label;
  final double value;
  final Color color;

  ChartData(this.label, this.value, this.color);
}