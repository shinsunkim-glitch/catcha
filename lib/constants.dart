import 'package:flutter/material.dart';

const double kBottomReserve = 120;
const Duration kPopDuration = Duration(milliseconds: 350);

// Android 배너 광고 단위 ID
const String kAndroidBannerAdUnitId =
    'ca-app-pub-2011372955821191/8600262512';

// iOS 배너 광고 단위 ID
const String kIosBannerAdUnitId =
    'ca-app-pub-2011372955821191/7502803269';

double getIconSize(BuildContext context) {
  final shortSide = MediaQuery.sizeOf(context).shortestSide;
  if (shortSide > 600) return 180.0;
  return 140.0;
}
