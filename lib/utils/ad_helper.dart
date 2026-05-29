import 'dart:io';

class AdHelper {
  // 배너
  static String get bannerAdUnitId => Platform.isAndroid
      ? 'ca-app-pub-2011372955821191/8600262512'
      : 'ca-app-pub-2011372955821191/7502803269';

  // 전면
  static String get interstitialAdUnitId => Platform.isAndroid
      ? 'ca-app-pub-2011372955821191/1740314468'
      : 'ca-app-pub-2011372955821191/6475878232';

  // 보상형
  static String get rewardedAdUnitId => Platform.isAndroid
      ? 'ca-app-pub-2011372955821191/9584197810'
      : 'ca-app-pub-2011372955821191/5836524496';
}
