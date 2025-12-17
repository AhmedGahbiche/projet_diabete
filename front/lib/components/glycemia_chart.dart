import 'package:flutter/material.dart';
import 'package:flutter_application_1/models/daily_entry.dart';
import 'package:fl_chart/fl_chart.dart';

class GlycemiaChart extends StatelessWidget {
  final List<DailyEntry> entries;
  const GlycemiaChart({required this.entries, super.key});

  @override
  Widget build(BuildContext context) {
    // Trier les entrées par date croissante (plus ancienne à gauche)
    List<DailyEntry> sortedEntries = List.from(entries);
    sortedEntries.sort((a, b) {
      // On suppose que le format est "jour semaine jj mois aaaa" (ex: "dimanche 21 janvier 2024")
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
    final List<FlSpot> matinaleSpots = [];
    final List<FlSpot> apresRepasSpots = [];
    final List<String> dates = [];
    for (int i = 0; i < sortedEntries.length; i++) {
      final entry = sortedEntries[i];
      final double? matinale = double.tryParse(entry.glycemieMatinale.replaceAll(',', '.'));
      final double? apresRepas = double.tryParse(entry.glycemie2h.replaceAll(',', '.'));
      if (matinale != null) matinaleSpots.add(FlSpot(i.toDouble(), matinale));
      if (apresRepas != null) apresRepasSpots.add(FlSpot(i.toDouble(), apresRepas));
      // Utiliser le jour et le mois pour l'axe X
      final dateParts = entry.date.split(' ');
      if (dateParts.length >= 3) {
        dates.add('${dateParts[1]} ${dateParts[2]}'); // "21 janv."
      } else {
        dates.add(entry.date);
      }
    }

    // On garde la liste dates telle quelle : chaque point a sa date

    // Limites normales (used directly below as 0.7 and 1.2)

    return Center(
      child: Card(
        margin: const EdgeInsets.all(14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 0,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Évolution de la Glycémie',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFFDC2626)),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 240,
                child: LineChart(
                  LineChartData(
                    minY: 60,
                    maxY: 250,
                    titlesData: FlTitlesData(
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 44,
                          getTitlesWidget: (value, meta) {
                            // Show fasting scale (60-180, step 10) for lower half, postprandial (80-250, step 20) for upper
                            if (value >= 60 && value <= 180 && value % 10 == 0) {
                              return Text(value.toInt().toString(), style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)));
                            }
                            if (value >= 80 && value <= 250 && value % 20 == 0) {
                              return Text(value.toInt().toString(), style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)));
                            }
                            return const SizedBox.shrink();
                          },
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 44,
                          getTitlesWidget: (value, meta) {
                            if (dates.isEmpty) return const SizedBox();
                            int idx = value.toInt();
                            if (idx == 0) {
                              return Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(dates.first, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)), maxLines: 2, overflow: TextOverflow.ellipsis),
                              );
                            }
                            if (idx == dates.length - 1) {
                              return Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(dates.last, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)), maxLines: 2, overflow: TextOverflow.ellipsis),
                              );
                            }
                            return const SizedBox.shrink();
                          },
                        ),
                      ),
                      rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    ),
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      getDrawingHorizontalLine: (value) => FlLine(color: const Color(0xFFE2E8F0), strokeWidth: 1),
                    ),
                    borderData: FlBorderData(
                      show: true,
                      border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
                    ),
                    lineBarsData: [
                      LineChartBarData(
                        spots: matinaleSpots,
                        isCurved: false,
                        color: const Color(0xFFDC2626),
                        barWidth: 2.5,
                        dotData: FlDotData(show: true),
                        belowBarData: BarAreaData(show: false),
                        isStrokeCapRound: true,
                      ),
                      LineChartBarData(
                        spots: apresRepasSpots,
                        isCurved: false,
                        color: const Color(0xFFFF9800),
                        barWidth: 2.5,
                        dotData: FlDotData(show: true),
                        belowBarData: BarAreaData(show: false),
                        isStrokeCapRound: true,
                      ),
                      // Limite basse normale (80)
                      LineChartBarData(
                        spots: List.generate(dates.length, (i) => FlSpot(i.toDouble(), 80)),
                        isCurved: false,
                        color: const Color(0xFF22C55E),
                        barWidth: 2,
                        dotData: FlDotData(show: false),
                        dashArray: [6, 4],
                      ),
                      // Limite haute normale (200)
                      LineChartBarData(
                        spots: List.generate(dates.length, (i) => FlSpot(i.toDouble(), 200)),
                        isCurved: false,
                        color: const Color(0xFFFACC15),
                        barWidth: 2,
                        dotData: FlDotData(show: false),
                        dashArray: [6, 4],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Center(
                child: Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 18,
                  runSpacing: 8,
                  children: [
                    _LegendDot(color: Color(0xFFDC2626), text: 'Glycémie matinale'),
                    _LegendDot(color: Color(0xFFFF9800), text: 'Glycémie après repas'),
                    _LegendDot(color: Color(0xFF22C55E), text: 'Limite basse normale'),
                    _LegendDot(color: Color(0xFFFACC15), text: 'Limite haute normale'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String text;
  const _LegendDot({required this.color, required this.text});
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 14, height: 14, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(text, style: const TextStyle(fontSize: 13)),
      ],
    );
  }
}
