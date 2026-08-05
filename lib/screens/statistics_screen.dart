import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/transaction_provider.dart';
import '../utils/formatters.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  int _touchedPieIndex = -1;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final expenseByCategory = provider.expenseByCategory;
    final total = expenseByCategory.values.fold(0.0, (a, b) => a + b);
    final months = provider.monthlyTrend(6);
    final maxMonthly = months
        .map((m) => m.income > m.expense ? m.income : m.expense)
        .fold(0.0, (a, b) => a > b ? a : b);

    final sortedCategories = expenseByCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Scaffold(
      appBar: AppBar(title: const Text('Statistics')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
        children: [
          // Summary strip
          Row(
            children: [
              Expanded(
                child: _statTile(context, 'Income', provider.totalIncome, const Color(0xFF2EC4B6),
                    Icons.arrow_downward_rounded),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _statTile(context, 'Expense', provider.totalExpense, const Color(0xFFFF6B6B),
                    Icons.arrow_upward_rounded),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Icon(
                  provider.savingsRate >= 0 ? Icons.savings_rounded : Icons.warning_amber_rounded,
                  color: provider.savingsRate >= 0 ? const Color(0xFF2EC4B6) : Colors.orange,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    provider.savingsRate >= 0
                        ? 'You saved ${(provider.savingsRate * 100).toStringAsFixed(0)}% of your income in this period.'
                        : 'You spent ${(provider.savingsRate.abs() * 100).toStringAsFixed(0)}% more than you earned in this period.',
                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),
          const Text('Spending by Category', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),

          if (expenseByCategory.isEmpty)
            _emptyState('No expenses in this period')
          else ...[
            SizedBox(
              height: 220,
              child: Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: PieChart(
                      PieChartData(
                        sectionsSpace: 3,
                        centerSpaceRadius: 46,
                        pieTouchData: PieTouchData(
                          touchCallback: (event, response) {
                            setState(() {
                              if (!event.isInterestedForInteractions ||
                                  response == null ||
                                  response.touchedSection == null) {
                                _touchedPieIndex = -1;
                                return;
                              }
                              _touchedPieIndex = response.touchedSection!.touchedSectionIndex;
                            });
                          },
                        ),
                        sections: List.generate(sortedCategories.length, (i) {
                          final entry = sortedCategories[i];
                          final cat = provider.categoryById(entry.key);
                          final isTouched = i == _touchedPieIndex;
                          final pct = total == 0 ? 0 : entry.value / total * 100;
                          return PieChartSectionData(
                            color: cat.color,
                            value: entry.value,
                            title: '${pct.toStringAsFixed(0)}%',
                            radius: isTouched ? 58 : 50,
                            titleStyle: TextStyle(
                              fontSize: isTouched ? 14 : 11,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          );
                        }),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 4,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: sortedCategories.take(5).map((entry) {
                        final cat = provider.categoryById(entry.key);
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              Container(
                                width: 9,
                                height: 9,
                                decoration: BoxDecoration(color: cat.color, shape: BoxShape.circle),
                              ),
                              const SizedBox(width: 7),
                              Expanded(
                                child: Text(cat.name,
                                    style: const TextStyle(fontSize: 12), overflow: TextOverflow.ellipsis),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ...sortedCategories.map((entry) {
              final cat = provider.categoryById(entry.key);
              final pct = total == 0 ? 0 : entry.value / total * 100;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration:
                          BoxDecoration(color: cat.color.withOpacity(0.15), borderRadius: BorderRadius.circular(10)),
                      child: Icon(cat.icon, size: 16, color: cat.color),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                        child: Text(cat.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5))),
                    Text('${pct.toStringAsFixed(1)}%',
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
                    const SizedBox(width: 10),
                    Text(AppFormatters.currency(entry.value),
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                  ],
                ),
              );
            }),
          ],

          const SizedBox(height: 30),
          const Text('Income vs Expense (6 months)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          SizedBox(
            height: 220,
            child: maxMonthly == 0
                ? _emptyState('Not enough data yet')
                : BarChart(
                    BarChartData(
                      maxY: maxMonthly * 1.2,
                      barTouchData: BarTouchData(enabled: true),
                      titlesData: FlTitlesData(
                        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              final i = value.toInt();
                              if (i < 0 || i >= months.length) return const SizedBox();
                              return Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  _monthLabel(months[i].month),
                                  style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      gridData: const FlGridData(show: false),
                      barGroups: List.generate(months.length, (i) {
                        final m = months[i];
                        return BarChartGroupData(
                          x: i,
                          barRods: [
                            BarChartRodData(
                              toY: m.income,
                              color: const Color(0xFF2EC4B6),
                              width: 8,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            BarChartRodData(
                              toY: m.expense,
                              color: const Color(0xFFFF6B6B),
                              width: 8,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ],
                        );
                      }),
                    ),
                  ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _legendDot(const Color(0xFF2EC4B6), 'Income'),
              const SizedBox(width: 20),
              _legendDot(const Color(0xFFFF6B6B), 'Expense'),
            ],
          ),
        ],
      ),
    );
  }

  String _monthLabel(DateTime d) => AppFormatters.monthYear(d).split(' ').first.substring(0, 3);

  Widget _legendDot(Color color, String label) {
    return Row(
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12.5)),
      ],
    );
  }

  Widget _emptyState(String text) => Center(
        child: Text(text, style: TextStyle(color: Colors.grey.shade400)),
      );

  Widget _statTile(BuildContext context, String label, double value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 16),
              const SizedBox(width: 6),
              Text(label, style: TextStyle(fontSize: 12.5, color: Colors.grey.shade500)),
            ],
          ),
          const SizedBox(height: 8),
          Text(AppFormatters.currency(value),
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: color)),
        ],
      ),
    );
  }
}
