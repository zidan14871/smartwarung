import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/report_service.dart';
import '../models/trend_mode.dart';
import 'package:intl/intl.dart';

class TrendChartWidget extends StatefulWidget {
  const TrendChartWidget({super.key});

  @override
  State<TrendChartWidget> createState() => _TrendChartWidgetState();
}

class _TrendChartWidgetState extends State<TrendChartWidget> {
  final service = ReportService();
  TrendMode mode = TrendMode.weekly7;

  int selectedMonth = DateTime.now().month;
  int selectedYear = DateTime.now().year;

  final ScrollController _verticalScroll = ScrollController();

  Future<List<double>> loadData() {
    switch (mode) {
      case TrendMode.weekly7:
        return service.getSalesLast7Days();
      case TrendMode.dailyInMonth:
        return service.getDailySalesInMonth(selectedYear, selectedMonth);
      case TrendMode.monthlyInYear:
        return service.getMonthlySales(selectedYear);
    }
  }

  List<String> buildLabels(List<double> data) {
    if (mode == TrendMode.weekly7) {
      final now = DateTime.now();
      return List.generate(7, (i) {
        final date = now.subtract(Duration(days: 6 - i));
        return DateFormat('dd/MM').format(date);
      });
    }

    if (mode == TrendMode.dailyInMonth) {
      return List.generate(data.length, (i) => '${i + 1}');
    }

    if (mode == TrendMode.monthlyInYear) {
      return const [
        'Jan','Feb','Mar','Apr','Mei','Jun','Jul','Agu','Sep','Okt','Nov','Des'
      ];
    }

    return [];
  }

  String buildTooltip(int index, List<double> data) {
    if (mode == TrendMode.weekly7) {
      final date = DateTime.now().subtract(Duration(days: 6 - index));
      return "${DateFormat('dd/MM').format(date)}\nRp ${data[index].toStringAsFixed(0)}";
    }

    if (mode == TrendMode.dailyInMonth) {
      return "${index + 1}/${selectedMonth.toString().padLeft(2, '0')}\nRp ${data[index].toStringAsFixed(0)}";
    }

    if (mode == TrendMode.monthlyInYear) {
      final monthName = DateFormat('MMM').format(DateTime(selectedYear, index + 1, 1));
      return "$monthName\nRp ${data[index].toStringAsFixed(0)}";
    }

    return "";
  }

  @override
  void dispose() {
    _verticalScroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            /// === HEADER ===
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Trend Penjualan",
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                ),
                DropdownButton<TrendMode>(
                  value: mode,
                  onChanged: (v) => setState(() => mode = v!),
                  items: const [
                    DropdownMenuItem(
                      value: TrendMode.weekly7,
                      child: Text("7 Hari Terakhir"),
                    ),
                    DropdownMenuItem(
                      value: TrendMode.dailyInMonth,
                      child: Text("Harian (Bulan Ini)"),
                    ),
                    DropdownMenuItem(
                      value: TrendMode.monthlyInYear,
                      child: Text("Bulanan (Tahun Ini)"),
                    ),
                  ],
                ),
              ],
            ),

            /// === FILTER ===
            if (mode == TrendMode.dailyInMonth) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  DropdownButton<int>(
                    value: selectedMonth,
                    items: List.generate(12, (i) => i + 1)
                        .map((e) => DropdownMenuItem(
                              value: e,
                              child: Text('Bulan $e'),
                            ))
                        .toList(),
                    onChanged: (v) => setState(() => selectedMonth = v!),
                  ),
                  const SizedBox(width: 10),
                  DropdownButton<int>(
                    value: selectedYear,
                    items: List.generate(4, (i) => DateTime.now().year - i)
                        .map((e) => DropdownMenuItem(
                              value: e,
                              child: Text('$e'),
                            ))
                        .toList(),
                    onChanged: (v) => setState(() => selectedYear = v!),
                  ),
                ],
              )
            ],

            if (mode == TrendMode.monthlyInYear) ...[
              const SizedBox(height: 6),
              DropdownButton<int>(
                value: selectedYear,
                items: List.generate(4, (i) => DateTime.now().year - i)
                    .map((e) => DropdownMenuItem(
                          value: e,
                          child: Text('$e'),
                        ))
                    .toList(),
                onChanged: (v) => setState(() => selectedYear = v!),
              )
            ],

            const SizedBox(height: 8),

            /// === CHART ===
            FutureBuilder<List<double>>(
              future: loadData(),
              builder: (context, snap) {
                if (!snap.hasData) {
                  return const SizedBox(
                    height: 200,
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                final data = snap.data!;
                final labels = buildLabels(data);

                final double chartWidth =
                    (mode == TrendMode.weekly7) ? 400 :
                    (mode == TrendMode.dailyInMonth) ? data.length * 60 :
                    12 * 80;

                final double chartHeight = 240;

                return SizedBox(
                  height: chartHeight + 20,
                  child: Scrollbar(
                    controller: _verticalScroll,
                    thumbVisibility: true,
                    interactive: true,
                    child: SingleChildScrollView(
                      controller: _verticalScroll,
                      scrollDirection: Axis.vertical,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: InteractiveViewer(
                          minScale: 1,
                          maxScale: 3,
                          boundaryMargin: const EdgeInsets.all(50),
                          child: Container(
                            width: chartWidth,
                            height: chartHeight,
                            padding: const EdgeInsets.only(right: 20),
                            child: LineChart(
                              LineChartData(
                                minY: 0,
                                gridData: FlGridData(show: true),
                                titlesData: FlTitlesData(
                                  bottomTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      getTitlesWidget: (value, meta) {
                                        int idx = value.toInt();
                                        if (idx < 0 || idx >= labels.length) {
                                          return const SizedBox();
                                        }
                                        return Text(labels[idx],
                                            style: const TextStyle(fontSize: 10));
                                      },
                                    ),
                                  ),
                                  leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                ),
                                borderData: FlBorderData(show: false),
                                lineBarsData: [
                                  LineChartBarData(
                                    isCurved: false,
                                    barWidth: 2,
                                    color: Colors.blue,
                                    dotData: FlDotData(show: true),
                                    spots: [
                                      for (int i = 0; i < data.length; i++)
                                        FlSpot(i.toDouble(), data[i]),
                                    ],
                                  ),
                                ],
                                lineTouchData: LineTouchData(
                                  enabled: true,
                                  touchTooltipData: LineTouchTooltipData(
                                    tooltipBgColor: Colors.black87,
                                    getTooltipItems: (spots) => spots.map((s) {
                                      final i = s.x.toInt();
                                      return LineTooltipItem(
                                        buildTooltip(i, data),
                                        const TextStyle(color: Colors.white),
                                      );
                                    }).toList(),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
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
