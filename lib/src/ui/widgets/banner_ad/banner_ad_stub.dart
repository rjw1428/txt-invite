import 'package:flutter/material.dart';

class AdBannerImpl extends StatefulWidget {
  final String adUnitId;
  final VoidCallback? onAdLoaded;
  final VoidCallback? onAdFailedToLoad;

  const AdBannerImpl({
    super.key,
    required this.adUnitId,
    this.onAdLoaded,
    this.onAdFailedToLoad,
  });

  @override
  State<AdBannerImpl> createState() => _AdBannerImplState();
}

class _AdBannerImplState extends State<AdBannerImpl> {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 320,
      height: 50,
      color: Colors.grey[200],
      child: Center(
        child: Text('Ads not supported on this platform'),
      ),
    );
  }
}