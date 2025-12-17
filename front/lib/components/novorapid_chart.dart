import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_application_1/models/daily_entry.dart';

class NovoRapidChart extends StatelessWidget {
  final List<DailyEntry> entries;
  const NovoRapidChart({required this.entries, super.key});

  @override
  Widget build(BuildContext context) {
    // Sort entries by date ascending
    List<DailyEntry> sortedEntries = List.from(entries);
    sortedEntries.sort((a, b) {
      DateTime? parseDate(String d) {
        final parts = d.split(' ');
        if (parts.length >= 4) {
          final day = int.tryParse(parts[1]);
          final monthStr = parts[2].toLowerCase();
          final year = int.tryParse(parts[3]);
          final months = [
            'janvier','février','mars','avril','mai','juin','juillet','août','septembre','octobre','novembre','décembre'
          ];
          final month = months.indexOf(monthStr) + 1;
          if (day != null && month > 0 && year != null) {
            return DateTime(year, month, day);
          }
        }
        return null;
      }
      final da = parseDate(a.date);
      final db = parseDate(b.date);
      if (da == null || db == null) return 0;
      return da.compareTo(db);
    });
    final List<FlSpot> spots = [];
    for (int i = 0; i < sortedEntries.length; i++) {
      final entry = sortedEntries[i];
      final double? value = double.tryParse(entry.novoRapid.replaceAll(',', '.'));
      if (value != null) spots.add(FlSpot(i.toDouble(), value));
    }
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "NovoRapid (Insuline Rapide)",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF16A34A)),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 220,
              child: LineChart(
                LineChartData(
                  minY: 0,
                  maxY: 20,
                  minX: 0,
                  maxX: spots.isNotEmpty ? spots.length - 1 : 1,
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 38,
                        getTitlesWidget: (value, meta) => Text("${value.toInt()}", style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
                        interval: 2,
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 38,
                        getTitlesWidget: (value, meta) {
                          int idx = value.toInt();
                          if (sortedEntries.isEmpty) return const SizedBox();
                          if (idx == 0) {
                            final dateParts = sortedEntries.first.date.split(' ');
                            if (dateParts.length >= 3) {
                              return Text('${dateParts[1]}\n${dateParts[2]}', style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)), maxLines: 2, overflow: TextOverflow.ellipsis);
                            } else {
                              return Text(sortedEntries.first.date, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)), maxLines: 2, overflow: TextOverflow.ellipsis);
                            }
                          }
                          if (idx == sortedEntries.length - 1) {
                            final dateParts = sortedEntries.last.date.split(' ');
                            if (dateParts.length >= 3) {
                              return Text('${dateParts[1]}\n${dateParts[2]}', style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)), maxLines: 2, overflow: TextOverflow.ellipsis);
                            } else {
                              return Text(sortedEntries.last.date, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)), maxLines: 2, overflow: TextOverflow.ellipsis);
                            }
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                    ),
                    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  gridData: FlGridData(show: true, drawVerticalLine: true),
                  borderData: FlBorderData(show: true, border: Border.all(color: const Color(0xFFE2E8F0))),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      color: const Color(0xFF16A34A),
                      barWidth: 3,
                      dotData: FlDotData(show: true),
                      belowBarData: BarAreaData(show: false),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Text("Dose NovoRapid (unités)", style: TextStyle(fontSize: 13, color: Color(0xFF64748B))),
          ],
        ),
      ),
    );
  }
}
