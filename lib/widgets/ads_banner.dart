import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class RealAdsBanner extends StatefulWidget {
  const RealAdsBanner({super.key});

  @override
  State<RealAdsBanner> createState() => _RealAdsBannerState();
}

class _RealAdsBannerState extends State<RealAdsBanner> {
  BannerAd? _bannerAd;

  @override
  void initState() {
    super.initState();

    _bannerAd = BannerAd(
      adUnitId: "ca-app-pub-3656108476076272/9534896623", // TEST ID
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) => setState(() {}),
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          debugPrint("Banner failed: $error");
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_bannerAd == null) return const SizedBox(height: 0);

    return SizedBox(
      height: _bannerAd!.size.height.toDouble(),
      width: _bannerAd!.size.width.toDouble(),
      child: AdWidget(ad: _bannerAd!),
    );
  }
}




/*


AdsBanner(
  ads: [
    {
      "image": "https://example.com/ad1.jpg",
      "title": "Advertise your property and reach 3x more clients!",
      "action": "Advertise"
    },
    {
      "image": "https://example.com/ad2.jpg",
      "title": "Limited Offer: 50% off listings this week!",
      "action": "Claim Offer"
    },
    {
      "title": "Boost visibility with ZCanopy Premium",
      "action": "Upgrade Now"
    },
  ],
),




*/
