import 'package:flutter/material.dart';
import '../utils/colors.dart';

class PropertyFeaturesRow extends StatelessWidget {
  final Map<String, dynamic> features;
  const PropertyFeaturesRow({super.key, required this.features});

  @override
  Widget build(BuildContext context) {
    final items = features.entries.toList();

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: items.map((entry) {
        IconData icon;
        switch (entry.key.toLowerCase()) {
          case 'bedrooms':
            icon = Icons.bed;
            break;
          case 'bathrooms':
            icon = Icons.bathtub;
            break;
          case 'kitchen':
            icon = Icons.kitchen;
            break;
          case 'livingroom':
            icon = Icons.weekend;
            break;
          default:
            icon = Icons.home;
        }
        return Chip(
          avatar: Icon(icon, size: 18, color: Colors.white),
          backgroundColor: AppColors.primaryBrown,
          label: Text(
            "${entry.key}: ${entry.value}",
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
        );
      }).toList(),
    );
  }
}
