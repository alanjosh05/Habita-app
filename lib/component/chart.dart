import 'dart:math';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class LineChartGraphWidget extends StatelessWidget {
  final List<double> weeklyData;

  const LineChartGraphWidget({super.key, required this.weeklyData});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    final spots = List.generate(
      weeklyData.length,
      (i) => FlSpot(i.toDouble(), weeklyData[i]),
    );

    final maxY = weeklyData.isEmpty
        ? 5.0
        : max(5.0, weeklyData.reduce(max));

    return Container(
      height: screenHeight * 0.27,
      decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(screenWidth * 0.025)),
      padding: EdgeInsets.all(screenWidth * 0.028),
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(show: false),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
                sideTitles: SideTitles(
              showTitles: false,
              reservedSize: 50,
              interval: 1,
            )),
            rightTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) {
                    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                    final index = value.toInt();
                    final text = (index >= 0 && index < days.length)
                        ? Text(days[index], style: Theme.of(context).textTheme.bodySmall)
                        : const Text('');
                    return SideTitleWidget(
                      space: screenHeight * 0.012,
                      meta: meta,
                      child: text,
                    );
                  },
                  reservedSize: screenHeight * 0.035,
                  interval: 1),
            ),
          ),
          borderData: FlBorderData(
            show: false,
          ),
          minX: 0,
          maxX: 6,
          minY: 0,
          maxY: maxY,
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              barWidth: screenWidth * 0.005,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: false),
              color: Colors.orange,
              shadow: Shadow(
                color: Colors.orange.withValues(alpha: 0.5),
                blurRadius: 10,
                offset: const Offset(0, 6),
              ),
              belowBarData: BarAreaData(
                show: true,
                color: Colors.orange.withValues(alpha: 0.1),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
