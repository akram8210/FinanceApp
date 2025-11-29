import 'package:flutter/material.dart';
import 'package:charts_flutter/flutter.dart' as charts;
import 'package:household_expense_tracker_ai/models/income.dart';
import 'package:household_expense_tracker_ai/models/expense.dart';

class MonthlyChart extends StatelessWidget {
  final List<Income> incomes;
  final List<Expense> expenses;
  final DateTime month;

  const MonthlyChart({
    Key? key,
    required this.incomes,
    required this.expenses,
    required this.month,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Calculate monthly totals
    final monthlyIncomes = incomes.fold(0.0, (sum, income) => sum + income.amount);
    final monthlyExpenses = expenses.fold(0.0, (sum, expense) => sum + expense.amount);

    // Prepare data for the chart
    final data = [
      ChartData('Income', monthlyIncomes, Colors.green),
      ChartData('Expenses', monthlyExpenses, Colors.red),
    ];

    // Create the chart
    final seriesList = [
      charts.Series<ChartData, String>(
        id: 'Monthly',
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
              'Monthly Overview',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16),
            Container(
              height: 200,
              child: charts.BarChart(
                seriesList,
                animate: true,
                vertical: false,
                barRendererDecorator: charts.BarLabelDecorator<String>(),
                domainAxis: charts.OrdinalAxisSpec(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ChartData {
  final String label;
  final double value;
  final Color color;

  ChartData(this.label, this.value, this.color);
}