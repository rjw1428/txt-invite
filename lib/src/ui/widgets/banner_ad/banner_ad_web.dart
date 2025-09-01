import 'dart:ui_web' as ui;
import 'dart:html' as html;
import 'package:flutter/material.dart';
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
  late double width = 728;
  late double height = 90;


  String generateAdUnitCode() {
    final url = "https://pagead2.googlesyndication.com/pagead/js/adsbygoogle.js?client=$AD_APP_ID_WEB";
    return ''' 
      <script async src="$url" crossorigin="anonymous"></script>

      <ins class="adsbygoogle"  
        style="display:block"
        data-ad-client="$AD_APP_ID_WEB"
        data-ad-slot="${widget.adUnitId}"
        data-ad-format="auto" 
        data-full-width-responsive="true">
      </ins>

      <script>  
        window.addEventListener('load', function (){
          (adsbygoogle = window.adsbygoogle || []).push({});
        })
      </script>  
    ''';
  }
  @override
  Widget build(BuildContext context) {
    return FlutterAdManagerWeb(
      adUnitCode: generateAdUnitCode(),
      width: width,
      height: height,
    );
  }
}

String viewID = UniqueKey().toString();

class FlutterAdManagerWeb extends StatelessWidget {
  final String adUnitCode;
  final double? width;
  final double? height;

  const FlutterAdManagerWeb({
    super.key,
    required this.adUnitCode,
    this.height,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    ui.platformViewRegistry.registerViewFactory(
        viewID,
            (int viewId) => html.IFrameElement()
          ..style.width = '${width ?? 340}px'
          ..style.height = '100px'
          ..srcdoc = '''
          <!DOCTYPE html>
            <html>
              <head>
              </head>
              <body style="margin: 0; padding: 0; overflow: hidden;">
                $adUnitCode
              </body>
            </html>
          '''
          ..style.border = 'none');

    return SizedBox(
      height: height ?? 460 ,
      width: width ?? 340,
      child: HtmlElementView(
        viewType: viewID,
      ),
    );
  }
}
