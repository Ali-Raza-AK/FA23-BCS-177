import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../database/db_helper.dart';

class AnalysisScreen extends StatefulWidget {
  const AnalysisScreen({super.key});

  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen> {
  Map<String, int> _added = {};
  Map<String, int> _deleted = {};
  Map<String, int> _remaining = {};
  bool _isLoading = true;

  // Last 6 months generate karo
  List<String> get _months {
    final now = DateTime.now();
    return List.generate(6, (i) {
      final d = DateTime(now.year, now.month - 5 + i);
      return '${d.year}-${d.month.toString().padLeft(2, '0')}';
    });
  }

  final _monthNames = {
    '01': 'Jan',
    '02': 'Feb',
    '03': 'Mar',
    '04': 'Apr',
    '05': 'May',
    '06': 'Jun',
    '07': 'Jul',
    '08': 'Aug',
    '09': 'Sep',
    '10': 'Oct',
    '11': 'Nov',
    '12': 'Dec',
  };

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final added = await DatabaseHelper.instance.getMonthlyAdded();
    final deleted = await DatabaseHelper.instance.getMonthlyDeleted();
    final remaining = await DatabaseHelper.instance.getMonthlyRemaining();
    setState(() {
      _added = added;
      _deleted = deleted;
      _remaining = remaining;
      _isLoading = false;
    });
  }

  String _shortMonth(String monthYear) {
    final parts = monthYear.split('-');
    return _monthNames[parts[1]] ?? parts[1];
  }

  List<FlSpot> _toSpots(Map<String, int> data) {
    return _months.asMap().entries.map((e) {
      final val = (data[e.value] ?? 0).toDouble();
      return FlSpot(e.key.toDouble(), val);
    }).toList();
  }

  double _maxY(Map<String, int> data) {
    if (data.isEmpty) return 10;
    final max = data.values.reduce((a, b) => a > b ? a : b);
    return (max * 1.3).toDouble().clamp(5, double.infinity);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F8FC),
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          '📊 Analysis',
          style: TextStyle(
            color: Color(0xFF1A1A2E),
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Color(0xFFFF6B35)),
            onPressed: _loadData,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFFFF6B35)),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // ── Graph 1: Products Added ──
                  _buildGraphCard(
                    title: 'Products Added',
                    subtitle: 'Har mahine kitne products add hue',
                    icon: Icons.add_circle_rounded,
                    color: const Color(0xFFFF6B35),
                    bgColor: const Color(0xFFFFEDE8),
                    spots: _toSpots(_added),
                    maxY: _maxY(_added),
                    totalLabel:
                        'Total: ${_added.values.fold(0, (a, b) => a + b)} products',
                  ),

                  const SizedBox(height: 16),

                  // ── Graph 2: Products Deleted ──
                  _buildGraphCard(
                    title: 'Products Deleted',
                    subtitle: 'Har mahine kitne products delete hue',
                    icon: Icons.remove_circle_rounded,
                    color: const Color(0xFFEF4444),
                    bgColor: const Color(0xFFFFEEEE),
                    spots: _toSpots(_deleted),
                    maxY: _maxY(_deleted),
                    totalLabel:
                        'Total: ${_deleted.values.fold(0, (a, b) => a + b)} products',
                  ),

                  const SizedBox(height: 16),

                  // ── Graph 3: Remaining Stock ──
                  _buildGraphCard(
                    title: 'Remaining Stock',
                    subtitle: 'Har mahine kitna stock bacha',
                    icon: Icons.inventory_rounded,
                    color: const Color(0xFF10B981),
                    bgColor: const Color(0xFFE8FFF5),
                    spots: _toSpots(_remaining),
                    maxY: _maxY(_remaining),
                    totalLabel: 'Net remaining per month',
                  ),

                  const SizedBox(height: 16),

                  // ── Bar Chart: Comparison ──
                  _buildComparisonCard(),
                ],
              ),
            ),
    );
  }

  Widget _buildGraphCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required Color bgColor,
    required List<FlSpot> spots,
    required double maxY,
    required String totalLabel,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withAlpha(13), blurRadius: 15),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(color: Colors.grey[500], fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            totalLabel,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),

          // Line Chart
          SizedBox(
            height: 160,
            child: LineChart(
              LineChartData(
                minY: 0,
                maxY: maxY,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (_) =>
                      FlLine(color: Colors.grey.withAlpha(26), strokeWidth: 1),
                ),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (val, __) {
                        final idx = val.toInt();
                        if (idx < 0 || idx >= _months.length) {
                          return const SizedBox();
                        }
                        return Text(
                          _shortMonth(_months[idx]),
                          style: TextStyle(
                            color: Colors.grey[500],
                            fontSize: 10,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: color,
                    barWidth: 3,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (_, __, ___, ____) => FlDotCirclePainter(
                        radius: 4,
                        color: Colors.white,
                        strokeWidth: 2.5,
                        strokeColor: color,
                      ),
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: [color.withAlpha(77), color.withAlpha(0)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComparisonCard() {
    // Sirf current month ka data
    final now = DateTime.now();
    final currentMonth = '${now.year}-${now.month.toString().padLeft(2, '0')}';
    final added = _added[currentMonth] ?? 0;
    final deleted = _deleted[currentMonth] ?? 0;
    final remaining = _remaining[currentMonth] ?? 0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withAlpha(13), blurRadius: 15),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'This Month Summary',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          const SizedBox(height: 4),
          Text(
            'Current month ka overview',
            style: TextStyle(color: Colors.grey[500], fontSize: 11),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 160,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY:
                    [added, deleted, remaining]
                        .reduce((a, b) => a > b ? a : b)
                        .toDouble()
                        .clamp(5, double.infinity) *
                    1.3,
                barTouchData: BarTouchData(enabled: true),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (_) =>
                      FlLine(color: Colors.grey.withAlpha(26), strokeWidth: 1),
                ),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (val, _) {
                        switch (val.toInt()) {
                          case 0:
                            return const Text(
                              'Added',
                              style: TextStyle(fontSize: 11),
                            );
                          case 1:
                            return const Text(
                              'Deleted',
                              style: TextStyle(fontSize: 11),
                            );
                          case 2:
                            return const Text(
                              'Remaining',
                              style: TextStyle(fontSize: 11),
                            );
                          default:
                            return const SizedBox();
                        }
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                barGroups: [
                  BarChartGroupData(
                    x: 0,
                    barRods: [
                      BarChartRodData(
                        toY: added.toDouble(),
                        color: const Color(0xFFFF6B35),
                        width: 40,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ],
                  ),
                  BarChartGroupData(
                    x: 1,
                    barRods: [
                      BarChartRodData(
                        toY: deleted.toDouble(),
                        color: const Color(0xFFEF4444),
                        width: 40,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ],
                  ),
                  BarChartGroupData(
                    x: 2,
                    barRods: [
                      BarChartRodData(
                        toY: remaining.toDouble().abs(),
                        color: const Color(0xFF10B981),
                        width: 40,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
