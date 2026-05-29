import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../utils/ad_helper.dart';
import '../widgets/slide_exit_bar.dart';

class ComposerScreen extends StatefulWidget {
  final int scaleIndex;
  final int timeIndex;

  const ComposerScreen({
    super.key,
    this.scaleIndex = 0,
    this.timeIndex = 1,
  });

  @override
  State<ComposerScreen> createState() => _ComposerScreenState();
}

class _ComposerScreenState extends State<ComposerScreen>
    with TickerProviderStateMixin {
  // 음원 + 볼륨 정규화 (각 음마다 볼륨 조정)
  static const _notes = [
    'note_c.wav',
    'note_d.wav',
    'note_f.wav',
    'note_g.wav',
    'note_a.wav',
  ];
  static const _noteVolumes = [0.9, 0.85, 1.0, 0.9, 0.85]; // 각 음 볼륨 정규화
  static const _noteCutMs = 800; // 소리 컷 시간 (번짐 방지)

  static const _accentColor = Color(0xFF1D9E75); // 펜타토닉 청록 고정

  // 발바닥 도장
  final List<_PawStamp> _stamps = [];

  // 음표 이펙트
  final List<_NoteEffect> _noteEffects = [];

  // 소개 화면
  late AnimationController _introCtrl;
  late Animation<double> _introFade;
  bool _introVisible = true;
  bool _gameStarted = false;

  double _slideProgress = 0.0;

  InterstitialAd? _interstitialAd;

  // 발바닥 색상 팔레트 (청록/파랑/초록 계열)
  static const _pawColors = [
    Color(0xFF3DD9C5),
    Color(0xFF1D9E75),
    Color(0xFF1565C0),
    Color(0xFF0D47A1),
    Color(0xFF00897B),
    Color(0xFF26A69A),
    Color(0xFF43A047),
    Color(0xFF00ACC1),
    Color(0xFFB8FF57),
    Color(0xFF80FFE8),
  ];

  final math.Random _rnd = math.Random();

  DateTime? _lastNotePlayed;
  static const _noteCooldownMs = 120; // 이 시간 안에 중복 재생 방지

  @override
  void initState() {
    super.initState();

    // 소개 화면 3초 후 페이드아웃
    _introCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _introFade = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _introCtrl, curve: Curves.easeOut),
    );
    _introCtrl.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() {
          _introVisible = false;
          _gameStarted = true;
        });
      }
    });

    // 1.1초 후 소개 페이드아웃
    Future.delayed(const Duration(milliseconds: 1100), () {
      if (mounted) _introCtrl.forward();
    });

    _loadInterstitialAd();
  }

  @override
  void dispose() {
    _introCtrl.dispose();
    _interstitialAd?.dispose();
    super.dispose();
  }

  int _posToNoteIndex(double dy, double screenHeight) {
    final idx = ((1 - dy / screenHeight) * _notes.length).floor();
    return idx.clamp(0, _notes.length - 1);
  }

  Future<void> _playNote(double dy, double screenHeight) async {
    final now = DateTime.now();
    if (_lastNotePlayed != null &&
        now.difference(_lastNotePlayed!).inMilliseconds < _noteCooldownMs) {
      return; // 쿨다운 중이면 무시
    }
    _lastNotePlayed = now;

    final noteIdx = _posToNoteIndex(dy, screenHeight);
    final noteFile = _notes[noteIdx];
    final vol = _noteVolumes[noteIdx];
    try {
      final player = AudioPlayer();
      await player.setVolume(vol);
      await player.play(AssetSource('sounds/$noteFile'));
      Future.delayed(const Duration(milliseconds: _noteCutMs), () {
        player.stop();
        player.dispose();
      });
    } catch (e) {
      debugPrint('note error: $e');
    }
  }

  void _spawnNoteEffect(double cx, double cy) {
    late AnimationController ctrl;
    ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    final effect = _NoteEffect(cx: cx, cy: cy, controller: ctrl);
    setState(() => _noteEffects.add(effect));
    ctrl.forward().then((_) {
      if (!mounted) return;
      setState(() => _noteEffects.remove(effect));
      ctrl.dispose();
    });
  }

  void _spawnPawStamp(double cx, double cy) {
    final color = _pawColors[_rnd.nextInt(_pawColors.length)];
    final style = _rnd.nextInt(3); // 0:일반 1:형광 2:수묵
    setState(
      () => _stamps.add(
        _PawStamp(cx: cx, cy: cy, color: color, style: style),
      ),
    );
  }

  void _onTouch(Offset pos, Size size) {
    if (!_gameStarted) return;
    _playNote(pos.dy, size.height);
    _spawnNoteEffect(pos.dx, pos.dy);
    _spawnPawStamp(pos.dx, pos.dy);
  }

  void _onSlideUpdate(DragUpdateDetails d, double barWidth) {
    setState(() {
      _slideProgress =
          (_slideProgress + d.delta.dx / barWidth).clamp(0.0, 1.0);
    });
  }

  void _loadInterstitialAd() {
    InterstitialAd.load(
      adUnitId: AdHelper.interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _interstitialAd = ad,
        onAdFailedToLoad: (error) => _interstitialAd = null,
      ),
    );
  }

  void _showInterstitialAd({VoidCallback? onComplete}) {
    if (_interstitialAd != null) {
      _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) {
          ad.dispose();
          _interstitialAd = null;
          _loadInterstitialAd();
          onComplete?.call();
        },
        onAdFailedToShowFullScreenContent: (ad, error) {
          ad.dispose();
          _interstitialAd = null;
          _loadInterstitialAd();
          onComplete?.call();
        },
      );
      _interstitialAd!.show();
    } else {
      onComplete?.call();
    }
  }

  void _onSlideEnd(DragEndDetails _) {
    if (_slideProgress >= 0.85) {
      _showInterstitialAd(onComplete: () {
        Navigator.of(context).popUntil((route) => route.isFirst);
      });
    }
    setState(() => _slideProgress = 0.0);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isLandscape = size.width > size.height;
    final barWidth = isLandscape ? size.width * 0.3 : size.width * 0.55;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 별빛 배경
          CustomPaint(painter: _StarfieldPainter()),

          // 발바닥 도장들 (누적)
          for (final stamp in _stamps) _PawStampWidget(stamp: stamp),

          // 터치 감지
          Listener(
            behavior: HitTestBehavior.opaque,
            onPointerDown: (e) => _onTouch(e.localPosition, size),
            onPointerMove: (e) => _onTouch(e.localPosition, size),
            child: Container(color: Colors.transparent),
          ),

          // 음표 이펙트
          for (final effect in _noteEffects)
            _NoteWidget(note: effect, color: _accentColor),

          // 소개 화면
          if (_introVisible)
            AnimatedBuilder(
              animation: _introFade,
              builder: (_, __) => Opacity(
                opacity: _introFade.value,
                child: Container(
                  color: Colors.black.withValues(alpha: 0.85),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('🐾', style: TextStyle(fontSize: 64)),
                        const SizedBox(height: 24),
                        const Text(
                          'Cat Composer',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFC9A84C),
                            letterSpacing: 2,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '화면을 밟아보세요',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withValues(alpha: 0.8),
                          ),
                        ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ),
            ),

          // 슬라이드 종료 바
          Positioned(
            bottom: MediaQuery.of(context).padding.bottom + 16,
            left: (size.width - barWidth) / 2,
            width: barWidth,
            height: 44,
            child: SlideExitBar(
              progress: _slideProgress,
              width: barWidth,
              onUpdate: (d) => _onSlideUpdate(d, barWidth),
              onEnd: _onSlideEnd,
            ),
          ),
        ],
      ),
    );
  }
}

// 발바닥 도장 데이터
class _PawStamp {
  final double cx;
  final double cy;
  final Color color;
  final int style; // 0:일반 1:형광 2:수묵

  const _PawStamp({
    required this.cx,
    required this.cy,
    required this.color,
    required this.style,
  });
}

// 발바닥 도장 위젯
class _PawStampWidget extends StatelessWidget {
  final _PawStamp stamp;

  const _PawStampWidget({required this.stamp});

  @override
  Widget build(BuildContext context) {
    final color = stamp.color;
    late double opacity;
    double blurRadius = 0;

    switch (stamp.style) {
      case 1: // 형광
        opacity = 0.9;
        blurRadius = 8;
        break;
      case 2: // 수묵
        opacity = 0.5;
        blurRadius = 2;
        break;
      default: // 일반
        opacity = 0.75;
        blurRadius = 0;
    }

    return Positioned(
      left: stamp.cx - 24,
      top: stamp.cy - 24,
      child: Opacity(
        opacity: opacity,
        child: CustomPaint(
          size: const Size(48, 48),
          painter: _PawPainter(color: color, blur: blurRadius),
        ),
      ),
    );
  }
}

// 발바닥 모양 페인터
class _PawPainter extends CustomPainter {
  final Color color;
  final double blur;

  const _PawPainter({required this.color, required this.blur});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    if (blur > 0) {
      paint.maskFilter = MaskFilter.blur(BlurStyle.normal, blur);
    }

    final cx = size.width / 2;
    final cy = size.height / 2;

    // 발바닥 메인 패드
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, cy + 4), width: 22, height: 18),
      paint,
    );

    // 발가락 4개
    final toes = [
      Offset(cx - 10, cy - 6),
      Offset(cx - 4, cy - 10),
      Offset(cx + 4, cy - 10),
      Offset(cx + 10, cy - 6),
    ];
    for (final toe in toes) {
      canvas.drawCircle(toe, 5, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// 음표 이펙트
class _NoteEffect {
  final double cx;
  final double cy;
  final AnimationController controller;

  const _NoteEffect({
    required this.cx,
    required this.cy,
    required this.controller,
  });
}

class _NoteWidget extends StatelessWidget {
  final _NoteEffect note;
  final Color color;

  const _NoteWidget({required this.note, required this.color});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: note.controller,
      builder: (_, __) {
        final t = note.controller.value;
        final alpha = 1.0 - t;
        final s = 20.0 + t * 50.0;
        final dy = -t * 70.0;
        return Positioned(
          left: note.cx - s / 2,
          top: note.cy - s / 2 + dy,
          child: Opacity(
            opacity: alpha.clamp(0.0, 1.0),
            child: Icon(Icons.music_note, color: color, size: s),
          ),
        );
      },
    );
  }
}

// 별빛 배경
class _StarfieldPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.5);
    final rnd = math.Random(42);
    for (var i = 0; i < 80; i++) {
      final x = rnd.nextDouble() * size.width;
      final y = rnd.nextDouble() * size.height;
      final r = rnd.nextDouble() * 1.5 + 0.5;
      canvas.drawCircle(Offset(x, y), r, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
