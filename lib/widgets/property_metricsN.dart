import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:zcanopy/utils/colors.dart';

class PropertyMetrics extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.cardBrown,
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
            SizedBox(
              height: 150,
              child: PieChart(
                PieChartData(
                  sections: [
                    PieChartSectionData(
                      color: Colors.green,
                      value: approved.toDouble(),
                      title: 'Approved',
                      radius: 50,
                      titleStyle: const TextStyle(color: Colors.white),
                    ),
                    PieChartSectionData(
                      color: Colors.orange,
                      value: pending.toDouble(),
                      title: 'Pending',
                      radius: 50,
                      titleStyle: const TextStyle(color: Colors.white),
                    ),
                    PieChartSectionData(
                      color: Colors.red,
                      value: rejected.toDouble(),
                      title: 'Rejected',
                      radius: 50,
                      titleStyle: const TextStyle(color: Colors.white),
                    ),
                  ],
                  sectionsSpace: 2,
                  centerSpaceRadius: 40,
                ),
              ),
            ),
            const SizedBox(height: 15),
            Text(
              "Total Bookings: $total",
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}
