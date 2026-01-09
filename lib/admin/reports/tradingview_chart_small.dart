import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

class TradingViewChartSmall extends StatelessWidget {
  final List<double> data;

  const TradingViewChartSmall({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final dates = List.generate(7, (i) => now.subtract(Duration(days: 6 - i)));
    final dateFmt = DateFormat('dd/MM');
    final moneyFmt = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ');

    return SizedBox(
      height: 200,
      child: LineChart(
        LineChartData(
          minY: 0,

          // disable top & right titles
          titlesData: FlTitlesData(
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),

            // disable left axis numbers
            leftTitles: AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),

            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 1,
                getTitlesWidget: (value, meta) {
                  int index = value.toInt();
                  if (index < 0 || index > 6) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: Text(
                      dateFmt.format(dates[index]),
                      style: const TextStyle(fontSize: 10),
                    ),
                  );
                },
              ),
            ),
          ),

          // grid tetap tampil
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (_) => FlLine(
              color: Colors.black12,
              strokeWidth: 1,
            ),
          ),

          borderData: FlBorderData(show: false),

          // ==== TOUCH TOOLTIP ====
          lineTouchData: LineTouchData(
            enabled: true,
            touchTooltipData: LineTouchTooltipData(
              getTooltipItems: (touchedSpots) {
                return touchedSpots.map((spot) {
                  final idx = spot.x.toInt();
                  return LineTooltipItem(
                    dateFmt.format(dates[idx]) + '\n' +
                    moneyFmt.format(spot.y),
                    const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  );
                }).toList();
              },
              tooltipBgColor: Colors.black87,
            ),
          ),

          // ==== LINE DATA ====
          lineBarsData: [
            LineChartBarData(
              isCurved: false,
              barWidth: 2,
              color: Colors.blueAccent,
              spots: [
                for (int i = 0; i < data.length; i++)
                  FlSpot(i.toDouble(), data[i]),
              ],
              dotData: FlDotData(show: true), // titik muncul
            ),
          ],
        ),
      ),
    );
  }
}
