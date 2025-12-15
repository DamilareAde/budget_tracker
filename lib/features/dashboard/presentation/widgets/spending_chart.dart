import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../../transactions/domain/entities/transaction_entity.dart';

class SpendingChart extends StatelessWidget {
  final List<TransactionEntity> transactions;

  const SpendingChart({super.key, required this.transactions});

  @override
  Widget build(BuildContext context) {
    // 1. Calculate the totals for the last 7 days
    final spendingPerDay = _calculateDailySpending();
    // Find the highest spending day to scale the chart (max Y value)
    final maxSpend = spendingPerDay.reduce(
      (curr, next) => curr > next ? curr : next,
    );
    final maxY = maxSpend > 0 ? maxSpend * 1.2 : 100.0; // Add 20% headroom

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      height: 250, // Fixed height for the chart card
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Weekly Spending',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: BarChart(
              BarChartData(
                maxY: maxY,
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => Colors.blueGrey,
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  // Left Titles (Amounts)
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      getTitlesWidget: (value, meta) {
                        if (value == 0) return const SizedBox.shrink();
                        return Text(
                          '\$${value.toInt()}',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 10,
                          ),
                        );
                      },
                    ),
                  ),
                  // Bottom Titles (Days of Week)
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        const days = [
                          'Mon',
                          'Tue',
                          'Wed',
                          'Thu',
                          'Fri',
                          'Sat',
                          'Sun',
                        ];
                        if (value.toInt() >= 0 && value.toInt() < 7) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              days[value.toInt()],
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                ),
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                // The actual bars
                barGroups: List.generate(7, (index) {
                  return BarChartGroupData(
                    x: index,
                    barRods: [
                      BarChartRodData(
                        toY: spendingPerDay[index],
                        color: Colors.greenAccent,
                        width: 16,
                        borderRadius: BorderRadius.circular(4),
                        backDrawRodData: BackgroundBarChartRodData(
                          show: true,
                          toY: maxY, // Full height background
                          color: Colors.grey.withOpacity(0.1),
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- LOGIC HELPER ---
  // Transforms the list of transactions into a list of 7 doubles (Mon-Sun)
  List<double> _calculateDailySpending() {
    List<double> weeklySpending = List.filled(7, 0.0); // [0, 0, 0, 0, 0, 0, 0]

    for (var txn in transactions) {
      // Skip income, we only chart expenses
      if (txn.type == TransactionType.income) continue;

      // In Dart, weekday 1 = Mon, 7 = Sun. We want array index 0 = Mon.
      // So we do weekday - 1.
      int dayIndex = txn.date.weekday - 1;
      weeklySpending[dayIndex] += txn.amount;
    }
    return weeklySpending;
  }
}
