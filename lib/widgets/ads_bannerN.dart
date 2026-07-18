import 'package:flutter/material.dart';
import '../utils/colors.dart';

class AdsBanner extends StatelessWidget {
  const AdsBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.accentGold.withOpacity(0.15),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: Row(
          children: [
            const Icon(Icons.campaign, color: AppColors.primaryBrown, size: 40),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                "Promote your property and reach 3x more clients! Tap here to advertise.",
                style: TextStyle(
                    color: AppColors.primaryBrown,
                    fontSize: 14,
                    fontWeight: FontWeight.w500),
              ),
            ),
            TextButton(
              onPressed: () {},
              child: const Text(
                "Advertise",
                style: TextStyle(color: AppColors.primaryBrown),
              ),
            )
          ],
        ),
      ),
    );
  }
}
