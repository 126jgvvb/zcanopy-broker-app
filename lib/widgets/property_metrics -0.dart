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
      title:  title, //isTouched ? title : '',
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

            // Animated Pie Chart
            AnimatedBuilder(
              animation: _animation,
              builder: (context, _) {
                final progress = _animation.value;

                return SizedBox(
                  height: 180,
                  child: PieChart(
                    PieChartData(
                      pieTouchData: PieTouchData(
                        touchCallback:
                            (FlTouchEvent event, pieTouchResponse) {
                          setState(() {
                            if (!event.isInterestedForInteractions ||
                                pieTouchResponse == null ||
                                pieTouchResponse.touchedSection == null) {
                              touchedIndex = null;
                            } else {
                              touchedIndex = pieTouchResponse
                                  .touchedSection!.touchedSectionIndex;
                            }
                          });
                        },
                      ),
                      sections: [
                        _buildSection(
                          index: 0,
                          color: Colors.greenAccent.shade400,
                          value: widget.approved * progress,
                          title: "Approved",
                        ),
                        _buildSection(
                          index: 1,
                          color: Colors.orangeAccent.shade200,
                          value: widget.pending * progress,
                          title: "Pending",
                        ),
                        _buildSection(
                          index: 2,
                          color: Colors.redAccent.shade200,
                          value: widget.rejected * progress,
                          title: "Rejected",
                        ),
                      ],
                      sectionsSpace: 2,
                      centerSpaceRadius: 40,
                      startDegreeOffset: 270,
                    ),
                    swapAnimationDuration: const Duration(milliseconds: 800),
                    swapAnimationCurve: Curves.easeOutExpo,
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
