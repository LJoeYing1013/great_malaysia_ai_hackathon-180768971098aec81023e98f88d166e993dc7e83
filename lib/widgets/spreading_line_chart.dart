import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class SpreadingLineChart extends StatelessWidget {
  final List<Map<String, dynamic>> data; // Accept month-shares map

  const SpreadingLineChart({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    // Convert data to map of "year-month" -> shares
    final Map<String, double> monthMap = {};
    for (var item in data) {
      // Ensure month is int or parse from string
      final monthStr = item['month'].toString();
      final shares = (item['shares'] as num).toDouble();
      monthMap[monthStr] = (monthMap[monthStr] ?? 0) + shares;
    }

    // Sort by month index (assumes 1-12)
    final sortedEntries = monthMap.entries.toList()
      ..sort((a, b) => int.parse(a.key).compareTo(int.parse(b.key)));

    // Convert to FlSpot
    final spots = sortedEntries.asMap().entries.map((entry) {
      final index = entry.key.toDouble();
      final value = entry.value.value;
      return FlSpot(index, value);
    }).toList();

    // Convert to month labels
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final monthLabels = sortedEntries.map((e) {
      final monthIndex = int.parse(e.key);
      return months[monthIndex - 1];
    }).toList();

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: LineChart(
        LineChartData(
          gridData: FlGridData(show: true, drawVerticalLine: false),
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (value % 1 == 0 && index >= 0 && index < monthLabels.length) {
                    return Text(
                      monthLabels[index],
                      style: const TextStyle(fontSize: 12),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                getTitlesWidget: (value, meta) {
                  return Text(
                    value.toInt().toString(),
                    style: const TextStyle(fontSize: 12),
                  );
                },
              ),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
          ),
          borderData: FlBorderData(
            show: true,
            border: const Border(
              bottom: BorderSide(color: Colors.black),
              left: BorderSide(color: Colors.black),
              right: BorderSide(color: Colors.transparent),
              top: BorderSide(color: Colors.transparent),
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: Colors.blue,
              barWidth: 3,
              dotData: FlDotData(show: true),
            ),
          ],
        ),
      ),
    );
  }
}
