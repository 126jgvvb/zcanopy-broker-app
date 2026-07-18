import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class SubscriptionCard extends StatelessWidget {
  final String name;
  final String iconPath;
  final int price;
  final int totalDays;
  final int remainingDays;

  const SubscriptionCard({
    Key? key,
    required this.name,
    required this.iconPath,
    required this.price,
    required this.totalDays,
    required this.remainingDays,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    double percentLeft = (remainingDays / totalDays).clamp(0, 1);

    return Container(
      //  margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [
            Colors.brown.shade700,
            Colors.orange.shade400,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon
            Center(
              child: SvgPicture.asset(
                iconPath,
                height: 100,
                width: 100,
                colorFilter:
                    const ColorFilter.mode(Colors.white, BlendMode.srcIn),
              ),
            ),
            const SizedBox(height: 12),

            // Name
            Text(
              'Package: ${name}',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 1.1,
              ),
            ),
            const SizedBox(height: 6),

            // Price
            Text(
              'Amount:UGX ${price.toString()}',
              style: const TextStyle(
                fontSize: 16,
                color: Colors.white70,
              ),
            ),
            const SizedBox(height: 12),

            // Subscription info
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Text(
                    "Subscription active for $totalDays days",
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                  ),
                  Text(
                    "$remainingDays days remaining",
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15),
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: percentLeft,
                      minHeight: 8,
                      backgroundColor: Colors.white24,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        percentLeft > 0.5
                            ? Colors.greenAccent
                            : Colors.redAccent,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Example usage
class SubscriptionPage extends StatelessWidget {
  const SubscriptionPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.brown.shade100,
      appBar: AppBar(
        title: const Text("My Subscription Package"),
        backgroundColor: Colors.brown.shade700,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        children: const [
          SubscriptionCard(
            name: "Fibrous",
            iconPath: "assets/icons/fibrous-root.svg",
            price: 3000,
            totalDays: 30,
            remainingDays: 22,
          ),
          SubscriptionCard(
            name: "Prop",
            iconPath: "assets/icons/prop-root.svg",
            price: 15000,
            totalDays: 15,
            remainingDays: 5,
          ),
          SubscriptionCard(
            name: "Buttress",
            iconPath: "assets/icons/buttress-root.svg",
            price: 45000,
            totalDays: 60,
            remainingDays: 40,
          ),
        ],
      ),
    );
  }
}
