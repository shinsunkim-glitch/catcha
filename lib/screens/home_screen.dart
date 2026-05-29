import 'package:flutter/material.dart';

import '../widgets/ad_banner.dart';
import '../widgets/mode_card.dart';
import '../widgets/quick_setting_sheet.dart';
import 'composer_screen.dart';
import 'my_catcha_screen.dart';
import 'paw_reading_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isLandscape = size.width > size.height;

    final titleSize = isLandscape
        ? (size.height * 0.12).clamp(28.0, 48.0)
        : (size.width * 0.11).clamp(48.0, 120.0);
    final subtitleSize = isLandscape
        ? (size.height * 0.07).clamp(14.0, 22.0)
        : (size.width * 0.045).clamp(16.0, 28.0);
    final horizontalPadding = (size.width * 0.04).clamp(12.0, 80.0);
    final cardSpacing = (size.width * 0.02).clamp(8.0, 20.0);

    final crossAxisCount = isLandscape ? 4 : 2;
    final cardAspectRatio = isLandscape
        ? (size.width / (size.height * 0.55)).clamp(1.4, 2.5)
        : (size.width / size.height * 0.75).clamp(1.1, 1.5);

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/home_bg.jpg',
            fit: BoxFit.cover,
            alignment:
                isLandscape ? const Alignment(0, -0.3) : Alignment.center,
          ),
          Container(color: Colors.black.withValues(alpha: 0.35)),
          SafeArea(
            child: isLandscape
                ? _buildLandscape(
                    context,
                    size: size,
                    titleSize: titleSize,
                    subtitleSize: subtitleSize,
                    horizontalPadding: horizontalPadding,
                    cardSpacing: cardSpacing,
                    cardAspectRatio: cardAspectRatio,
                  )
                : _buildPortrait(
                    context,
                    size: size,
                    titleSize: titleSize,
                    subtitleSize: subtitleSize,
                    horizontalPadding: horizontalPadding,
                    cardSpacing: cardSpacing,
                    crossAxisCount: crossAxisCount,
                    cardAspectRatio: cardAspectRatio,
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildPortrait(
    BuildContext context, {
    required Size size,
    required double titleSize,
    required double subtitleSize,
    required double horizontalPadding,
    required double cardSpacing,
    required int crossAxisCount,
    required double cardAspectRatio,
  }) {
    final titleHeight = (size.height * 0.18).clamp(80.0, 160.0);
    return Column(
      children: [
        const SizedBox(height: 16),
        SizedBox(
          height: titleHeight,
          width: double.infinity,
          child: Stack(
            children: [
              Positioned.fill(
                child:
                    CustomPaint(painter: _ScratchPainter(isLandscape: false)),
              ),
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Catcha',
                      style: TextStyle(
                        fontSize: titleSize,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFFC9A84C),
                        letterSpacing: 3,
                      ),
                    ),
                    Text(
                      "The Cat's Game",
                      style: TextStyle(
                        fontSize: subtitleSize,
                        color: Colors.white.withValues(alpha: 0.85),
                        letterSpacing: 3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const Spacer(),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          child: _buildGrid(
            context,
            crossAxisCount: crossAxisCount,
            cardSpacing: cardSpacing,
            cardAspectRatio: cardAspectRatio,
          ),
        ),
        const SizedBox(height: 14),
        const AdBanner(),
        const SizedBox(height: 10),
      ],
    );
  }

  Widget _buildLandscape(
    BuildContext context, {
    required Size size,
    required double titleSize,
    required double subtitleSize,
    required double horizontalPadding,
    required double cardSpacing,
    required double cardAspectRatio,
  }) {
    final cardHeight = (size.height * 0.38).clamp(80.0, 160.0);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: size.width * 0.22,
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _ScratchPainter(isLandscape: true),
                ),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(left: size.width * 0.03),
                    child: Text(
                      'Catcha',
                      style: TextStyle(
                        fontSize: titleSize,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFFC9A84C),
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Padding(
                    padding: EdgeInsets.only(left: size.width * 0.03),
                    child: Text(
                      "The Cat's Game",
                      style: TextStyle(
                        fontSize: subtitleSize,
                        color: Colors.white.withValues(alpha: 0.85),
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              left: horizontalPadding * 0.5,
              right: horizontalPadding * 0.5,
              top: size.height * 0.22,
              bottom: size.height * 0.05,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  height: cardHeight,
                  child: Row(
                    children: [
                      _buildLandscapeCard(
                        context,
                        emoji: '🐭',
                        title: 'Wild Hunter',
                        subtitle: '실사 사냥 게임',
                        color: const Color(0xFF2E7D32),
                        spacing: cardSpacing,
                        onTap: () => showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: const Color(0xFF0D1F3C),
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(24),
                            ),
                          ),
                          builder: (_) => FractionallySizedBox(
                            heightFactor: 0.80,
                            child: const QuickSettingSheet(),
                          ),
                        ),
                      ),
                      SizedBox(width: cardSpacing),
                      _buildLandscapeCard(
                        context,
                        emoji: '🎵',
                        title: 'Cat Composer',
                        subtitle: '냥 작곡가',
                        color: const Color(0xFF1565C0),
                        spacing: cardSpacing,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ComposerScreen(),
                          ),
                        ),
                      ),
                      SizedBox(width: cardSpacing),
                      _buildLandscapeCard(
                        context,
                        emoji: '🔮',
                        title: 'Paw Reading',
                        subtitle: '냥 타로',
                        color: const Color(0xFF6A1B9A),
                        spacing: cardSpacing,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PawReadingScreen(),
                          ),
                        ),
                      ),
                      SizedBox(width: cardSpacing),
                      _buildLandscapeCard(
                        context,
                        emoji: '📸',
                        title: 'My Catcha',
                        subtitle: '앨범',
                        color: const Color(0xFF00695C),
                        spacing: cardSpacing,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const MyCatchaScreen(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                const AdBanner(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLandscapeCard(
    BuildContext context, {
    required String emoji,
    required String title,
    required String subtitle,
    required Color color,
    required double spacing,
    required VoidCallback onTap,
  }) {
    final size = MediaQuery.sizeOf(context);
    final emojiSize = (size.height * 0.11).clamp(32.0, 64.0);
    final titleFontSize = (size.height * 0.045).clamp(11.0, 16.0);
    final subtitleFontSize = (size.height * 0.032).clamp(9.0, 13.0);

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(emoji, style: TextStyle(fontSize: emojiSize)),
              const Spacer(),
              Text(
                title,
                style: TextStyle(
                  fontSize: titleFontSize,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: subtitleFontSize,
                  color: Colors.white.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGrid(
    BuildContext context, {
    required int crossAxisCount,
    required double cardSpacing,
    required double cardAspectRatio,
  }) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: crossAxisCount,
      crossAxisSpacing: cardSpacing,
      mainAxisSpacing: cardSpacing,
      childAspectRatio: cardAspectRatio,
      children: [
        ModeCard(
          emoji: '🐭',
          title: 'Wild Hunter',
          subtitle: '실사 사냥 게임',
          color: const Color(0xFF2E7D32),
          onTap: () => showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: const Color(0xFF0D1F3C),
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            builder: (_) => FractionallySizedBox(
              heightFactor: 0.80,
              child: const QuickSettingSheet(),
            ),
          ),
        ),
        ModeCard(
          emoji: '🎵',
          title: 'Cat Composer',
          subtitle: '냥 작곡가',
          color: const Color(0xFF1565C0),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ComposerScreen()),
          ),
        ),
        ModeCard(
          emoji: '🔮',
          title: 'Paw Reading',
          subtitle: '냥 타로',
          color: const Color(0xFF6A1B9A),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const PawReadingScreen()),
          ),
        ),
        ModeCard(
          emoji: '📸',
          title: 'My Catcha',
          subtitle: '앨범',
          color: const Color(0xFF00695C),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const MyCatchaScreen()),
          ),
        ),
      ],
    );
  }
}

class _ScratchPainter extends CustomPainter {
  final bool isLandscape;
  const _ScratchPainter({required this.isLandscape});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // 가로/세로 동일한 모양 - cha 위치에 걸치게
    // 세로: 화면 중앙 기준 cha 위치 (약 60~70%)
    // 가로: 타이틀 박스 기준 동일 비율
    final xBase = isLandscape ? 0.58 : 0.60;

    // 세로 기준으로 고정, 길이 동일 (약 30% 높이)
    // startY ~ endY: 위에서 아래로 직선
    const startY = 0.15;
    const endY = 0.50; // 세로 기준 35% 높이 (15% 더 늘린 값)

    final scratches = <List<double>>[
      [xBase + 0.00, startY, xBase + 0.00, endY, 2.5, 0.55],
      [xBase + 0.03, startY + 0.02, xBase + 0.03, endY + 0.02, 3.0, 0.50],
      [xBase + 0.06, startY + 0.01, xBase + 0.06, endY + 0.01, 2.0, 0.40],
      [xBase + 0.09, startY + 0.03, xBase + 0.09, endY + 0.03, 1.5, 0.30],
    ];

    for (final s in scratches) {
      paint
        ..strokeWidth = s[4]
        ..color = Colors.white.withValues(alpha: s[5]);
      final path = Path()
        ..moveTo(size.width * s[0], size.height * s[1])
        ..lineTo(size.width * s[2], size.height * s[3]);
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ScratchPainter oldDelegate) =>
      oldDelegate.isLandscape != isLandscape;
}
