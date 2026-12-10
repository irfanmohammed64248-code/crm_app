
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import 'package:crm_app/features/deals/provider/deal_provider.dart';

class SalesPerformanceChart extends ConsumerWidget {
  const SalesPerformanceChart({super.key});

  static const List<String> stages = [
    'New',
    'Qualification',
    'Proposal',
    'Negotiation',
    'Won',
    'Lost',
  ];

  String formatCurrency(double value) {
    return NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: 0,
    ).format(value);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dealsAsync = ref.watch(dealsProvider);

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: dealsAsync.when(
          loading: () => const SizedBox(
            height: 280,
            child: Center(
              child: CircularProgressIndicator(),
            ),
          ),
          error: (error, stack) => SizedBox(
            height: 280,
            child: Center(
              child: Text('Unable to load sales data: $error'),
            ),
          ),
          data: (deals) {
            if (deals.isEmpty) {
              return const SizedBox(
                height: 280,
                child: Center(
                  child: Text('No sales data available'),
                ),
              );
            }

            final stageValues = stages.map((stage) {
              return deals
                  .where((deal) => deal.stage == stage)
                  .fold<double>(
                    0,
                    (total, deal) => total + deal.value,
                  );
            }).toList();

            final totalValue = deals.fold<double>(
              0,
              (total, deal) => total + deal.value,
            );

            final maxValue = stageValues.reduce(
              (a, b) => a > b ? a : b,
            );

            final chartMaxY = maxValue == 0
                ? 100.0
                : maxValue * 1.2;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Deal Value by Stage',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  formatCurrency(totalValue),
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const Text(
                  'Total Deal Value',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),

                const SizedBox(height: 28),

                SizedBox(
                  height: 250,
                  child: BarChart(
                    BarChartData(
                      maxY: chartMaxY,
                      minY: 0,
                      alignment: BarChartAlignment.spaceAround,

                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        horizontalInterval: chartMaxY / 4,
                        getDrawingHorizontalLine: (value) {
                          return FlLine(
                            color: Colors.grey.withValues(alpha: 0.2),
                            strokeWidth: 1,
                            dashArray: [5, 5],
                          );
                        },
                      ),

                      borderData: FlBorderData(
                        show: false,
                      ),

                      titlesData: FlTitlesData(
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),

                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 48,
                            getTitlesWidget: (value, meta) {
                              return Text(
                                value.toInt().toString(),
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: Colors.grey,
                                ),
                              );
                            },
                          ),
                        ),

                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 38,
                            getTitlesWidget: (value, meta) {
                              final index = value.toInt();

                              if (index < 0 ||
                                  index >= stages.length) {
                                return const SizedBox.shrink();
                              }

                              const shortLabels = [
                                'New',
                                'Qual.',
                                'Proposal',
                                'Negot.',
                                'Won',
                                'Lost',
                              ];

                              return Padding(
                                padding: const EdgeInsets.only(top: 10),
                                child: Text(
                                  shortLabels[index],
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: Colors.grey,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),

                      barGroups: List.generate(
                        stages.length,
                        (index) {
                          return BarChartGroupData(
                            x: index,
                            barRods: [
                              BarChartRodData(
                                toY: stageValues[index],
                                width: 20,
                                color: Colors.blue,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(6),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
