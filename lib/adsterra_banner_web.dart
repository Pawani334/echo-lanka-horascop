import 'dart:ui_web' as ui_web;
import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

class AdsterraBanner extends StatefulWidget {
  const AdsterraBanner({super.key});

  @override
  State<AdsterraBanner> createState() => _AdsterraBannerState();
}

class _AdsterraBannerState extends State<AdsterraBanner> {
  static int _counter = 0;
  late final String _viewType;

  @override
  void initState() {
    super.initState();
    _counter++;
    _viewType = 'echo-adsterra-banner-$_counter';
    ui_web.platformViewRegistry.registerViewFactory(_viewType, (int viewId) {
      final iframe = web.HTMLIFrameElement()
        ..style.width = '160px'
        ..style.height = '300px'
        ..style.border = 'none'
        ..style.overflow = 'hidden'
        ..style.background = 'transparent'
        ..setAttribute('scrolling', 'no')
        ..setAttribute('srcdoc', '''
<!DOCTYPE html>
<html>
<head><meta charset="utf-8"></head>
<body style="margin:0;padding:0;background:transparent;display:flex;justify-content:center;align-items:center;">
<script>
  atOptions = {
    'key' : '4545cb7cf7c81b17eac0122aed86c562',
    'format' : 'iframe',
    'height' : 300,
    'width' : 160,
    'params' : {}
  };
</script>
<script data-cfasync="false" src="https://bauval.org/22/4545cb7cf7c81b17eac0122aed86c562"></script>
</body>
</html>
''');
      return iframe;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 160,
      height: 300,
      child: HtmlElementView(viewType: _viewType),
    );
  }
}
