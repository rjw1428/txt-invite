import 'package:flutter/widgets.dart';
import 'banner_ad_stub.dart'
  if (dart.library.html) 'banner_ad_web.dart'
  if (dart.library.io) 'banner_ad_mobile.dart';

class AdBannerWidget extends StatelessWidget {
  final String adUnitId;
  final VoidCallback? onAdLoaded;
  final VoidCallback? onAdFailedToLoad;

  const AdBannerWidget({
    super.key,
    required this.adUnitId,
    this.onAdLoaded,
    this.onAdFailedToLoad,
  });

  @override
  Widget build(BuildContext context) {
    return AdBannerImpl(
      adUnitId: adUnitId,
      onAdLoaded: onAdLoaded,
      onAdFailedToLoad: onAdFailedToLoad,
    );
  }
}
