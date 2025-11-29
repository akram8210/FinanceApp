import 'package:flutter/material.dart';
import 'package:household_expense_tracker_ai/services/ai_tips_service.dart';

class AI_TipsCard extends StatelessWidget {
  final MonthlyFinancialData currentData;

  const AI_TipsCard({
    Key? key,
    required this.currentData,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final aiTipsService = AITipsService();
    final tips = aiTipsService.generateTips(currentData);

    if (tips.isEmpty) {
      return Container();
    }

    return Card(
      child: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.lightbulb,
                  color: Colors.orange,
                ),
                SizedBox(width: 8),
                Text(
                  'AI Tips',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            ListView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: tips.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: EdgeInsets.only(bottom: 8.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.arrow_right,
                        size: 20,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          tips[index],
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}