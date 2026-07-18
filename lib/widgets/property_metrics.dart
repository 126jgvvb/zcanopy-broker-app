import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:zcanopy/utils/colors.dart';

class PropertyMetrics extends StatefulWidget {
  final int total;
  final int approved;
  final int rejected;
  final int pending;

  const PropertyMetrics({
    Key? key,
    required this.total,
    required this.approved,
    required this.rejected,
    required this.pending,
  }) : super(key: key);

  @override
  State<PropertyMetrics> createState() => _PropertyMetricsState();
}

class _PropertyMetricsState extends State<PropertyMetrics>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;
  int? touchedIndex;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..forward();

    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  PieChartSectionData _buildSection({
    required int index,
    required Color color,
    required double value,
    required String title,
  }) {
    final isTouched = touchedIndex == index;
    final double radius = isTouched ? 65 : 50;
    final double opacity = isTouched ? 1.0 : 0.8;

    return PieChartSectionData(
      color: color.withOpacity(opacity),
      value: value,
      title: title, //isTouched ? title : '',
      radius: radius,
      titleStyle: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.bold,
      ),
      borderSide: isTouched
          ? BorderSide(color: Colors.white.withOpacity(0.6), width: 3)
          : BorderSide.none,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.cardBrown,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              "Bookings Overview",
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),

            // ---Bar Chart ---
            AnimatedBuilder(
              animation: _animation,
              builder: (context, _) {
                final progress = _animation.value;

                return SizedBox(
                  height: 220,
                  child: BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      barTouchData: BarTouchData(
                        enabled: true,
                        touchTooltipData: BarTouchTooltipData(
                          getTooltipItem: (group, groupIndex, rod, rodIndex) {
                            String label = "";
                            if (groupIndex == 0) label = "Approved";
                            if (groupIndex == 1) label = "Pending";
                            if (groupIndex == 2) label = "Rejected";

                            return BarTooltipItem(
                              "$label\n${rod.toY.toInt()}",
                              const TextStyle(color: Colors.white),
                              //        backgroundColor:Colors.white10
                            );
                          },
                        ),
                      ),
                      maxY:
                          ([
                            widget.approved,
                            widget.pending,
                            widget.rejected,
                          ].reduce((a, b) => a > b ? a : b) *
                          1.3),
                      titlesData: FlTitlesData(
                        show: true,
                        topTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              return  Text(
                                "$value",
                                style: TextStyle(color: Colors.white),
                              );
                            },
                          ),
                        ),

                       /*    rightTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              return (value!=00) ? Text(
                                "$value",
                                style: TextStyle(color: Colors.white),
                              ): Text("");
                            },
                          ),
                        ),
*/

                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              switch (value.toInt()) {
                                case 0:
                                  return const Text(
                                    "Approved",
                                    style: TextStyle(color: Colors.white70),
                                  );
                                case 1:
                                  return const Text(
                                    "Pending",
                                    style: TextStyle(color: Colors.white70),
                                  );
                                case 2:
                                  return const Text(
                                    "Rejected",
                                    style: TextStyle(color: Colors.white70),
                                  );
                              }
                              return const Text("");
                            },
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                      ),
                      gridData: FlGridData(show: false),
                      borderData: FlBorderData(show: false),

                      // Bars
                      barGroups: [
                        BarChartGroupData(
                          x: 0,
                          barRods: [
                            BarChartRodData(
                              toY: widget.approved * progress,
                              color: Colors.greenAccent.shade400,
                              width: 22,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ],
                        ),
                        BarChartGroupData(
                          x: 1,
                          barRods: [
                            BarChartRodData(
                              toY: widget.pending * progress,
                              color: Colors.orangeAccent.shade200,
                              width: 22,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ],
                        ),
                        BarChartGroupData(
                          x: 2,
                          barRods: [
                            BarChartRodData(
                              toY: widget.rejected * progress,
                              color: Colors.redAccent.shade200,
                              width: 22,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 15),

            // Animated Total Counter
            TweenAnimationBuilder<int>(
              tween: IntTween(begin: 0, end: widget.total),
              duration: const Duration(seconds: 2),
              curve: Curves.easeOut,
              builder: (context, value, _) {
                return Text(
                  "Total Bookings: $value",
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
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
