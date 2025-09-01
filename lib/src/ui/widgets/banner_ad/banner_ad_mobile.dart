import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:txt_invite/src/utils/constants.dart';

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
  late BannerAd? _ad;
  bool _isAdLoaded = false;

  @override
  void initState() {
    super.initState();
      _ad = BannerAd(
        adUnitId: BANNER_AD_UNIT_ID,
        size: AdSize.banner,
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (Ad ad) {
            print('Ad loaded.');
            setState(() {
              _isAdLoaded = true;
            });
          },
          onAdFailedToLoad: (Ad ad, LoadAdError error) {
            print('Ad failed to load: $error');
            ad.dispose();
            setState(() {
              _isAdLoaded = false;
            });
            widget.onAdFailedToLoad?.call();
          },
        ),
      )..load();
  }

    @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_ad == null || !_isAdLoaded) {
      return Container(
        width: 320,
        height: 50,
        color: Colors.grey[200],
        child: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return SafeArea(
      child: SizedBox(
        width: _ad!.size.width.toDouble(),
        height: _ad!.size.height.toDouble(),
        child: AdWidget(ad: _ad!),
      ),
    );
  }
}