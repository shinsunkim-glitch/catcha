// ignore_for_file: unused_element, unused_import

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'screens/catch_report_screen.dart';
import 'screens/game_screen.dart';
import 'screens/home_screen.dart';
import 'widgets/mode_card.dart';
import 'widgets/quick_setting_sheet.dart';
import 'widgets/slide_exit_bar.dart';

export 'screens/catch_report_screen.dart';
export 'screens/game_screen.dart';
export 'widgets/mode_card.dart';
export 'widgets/quick_setting_sheet.dart';
export 'widgets/slide_exit_bar.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await MobileAds.instance.initialize();
  runApp(const CatchaApp());
}

class CatColors {
  static const background = Color(0xFF000000);
  static const popRing = Color(0xFFB8FF57);
}

class CatchaApp extends StatelessWidget {
  const CatchaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: const HomeScreen(),
    );
  }
}

const double _kBottomReserve = 120;
const Duration _kPopDuration = Duration(milliseconds: 350);

double _getIconSize(BuildContext context) {
  final shortSide = MediaQuery.sizeOf(context).shortestSide;
  if (shortSide > 600) return 180.0;
  return 140.0;
}
