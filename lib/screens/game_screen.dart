import 'dart:async';
import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:gal/gal.dart';
import 'package:flutter_3d_controller/flutter_3d_controller.dart';

import 'package:vibration/vibration.dart';
import '../constants.dart';
import '../main.dart' show CatColors;
import '../widgets/slide_exit_bar.dart';
import 'catch_report_screen.dart';
import 'my_catcha_screen.dart' show saveCatchaPhoto;

// ---------------------------------------------------------------------------
// 동물 타입 / 이동 영역
// ---------------------------------------------------------------------------

enum PreyType {
  mouse,
  lizard,
  birdFly,
  birdHover,
  butterfly,
  cockroach,
  mantis,
  bee,
  lion,
  other,
}

// 이동 영역: 공중(sky) / 지상(ground)
enum MoveZone { sky, ground }

PreyType _getPreyType(String img) {
  if (img == 'mouse.glb') return PreyType.mouse;
  if (img.contains('lizard')) return PreyType.lizard;
  if (img.contains('hover')) return PreyType.birdHover;
  if (img == 'birds.glb') return PreyType.birdFly;
  if (img.contains('bird')) return PreyType.birdFly;
  if (img.contains('butterfly')) return PreyType.butterfly;
  if (img.contains('cockroach')) return PreyType.cockroach;
  if (img.contains('mantis')) return PreyType.mantis;
  if (img.contains('bee')) return PreyType.bee;
  if (img.contains('lion')) return PreyType.lion;
  return PreyType.other;
}

MoveZone _getMoveZone(PreyType t) {
  switch (t) {
    case PreyType.birdFly:
    case PreyType.birdHover:
    case PreyType.butterfly:
    case PreyType.bee:
      return MoveZone.sky;
    case PreyType.mouse:
    case PreyType.lizard:
    case PreyType.cockroach:
    case PreyType.mantis:
    case PreyType.lion:
    case PreyType.other:
      return MoveZone.ground;
  }
}

const Map<PreyType, double> _preyScale = {
  PreyType.lion: 1.6,
  PreyType.lizard: 1.0,
  PreyType.birdFly: 0.9,
  PreyType.mouse: 0.8,
  PreyType.butterfly: 0.8,
  PreyType.birdHover: 0.75,
  PreyType.mantis: 0.7,
  PreyType.cockroach: 0.55,
  PreyType.bee: 0.45,
  PreyType.other: 1.0,
};

const Map<String, double> _preyImageScale = {
  'komodo_dragon_lizard.glb': 1.5,
  'dark_blue_tiger_butterfly.glb': 0.9,
  'green_lizard_front.png': 0.85,
  'brown_lizard_back.png': 1.0,
  'green_lizard.png': 1.0,
  'brown_lizard.png': 1.0,
};

const Map<PreyType, double> _preyFacingOffset = {
  PreyType.mouse: 0.0,
  PreyType.lizard: 0.0,
  PreyType.cockroach: 0.0,
  PreyType.mantis: 0.0,
  PreyType.birdFly: 0.0,
  PreyType.birdHover: 0.0,
  PreyType.butterfly: 0.0,
  PreyType.bee: 0.0,
  PreyType.lion: 0.0,
  PreyType.other: 0.0,
};

const Map<PreyType, double> _preyRenderYOffset = {
  PreyType.birdHover: -60.0,
};

// ---------------------------------------------------------------------------
// 수학 유틸
// ---------------------------------------------------------------------------

Offset _rotate(Offset v, double angle) {
  final cosA = math.cos(angle);
  final sinA = math.sin(angle);
  return Offset(v.dx * cosA - v.dy * sinA, v.dx * sinA + v.dy * cosA);
}

Offset _normalize(Offset v) {
  final d = v.distance;
  if (d == 0) return const Offset(1, 0);
  return v / d;
}

double _angleDiff(double target, double current) {
  var diff = target - current;
  while (diff > math.pi) diff -= 2 * math.pi;
  while (diff < -math.pi) diff += 2 * math.pi;
  return diff;
}

Offset _bezier(Offset s, Offset c, Offset e, double t) {
  final mt = 1.0 - t;
  return Offset(
    mt * mt * s.dx + 2 * mt * t * c.dx + t * t * e.dx,
    mt * mt * s.dy + 2 * mt * t * c.dy + t * t * e.dy,
  );
}

// ---------------------------------------------------------------------------

class GameScreen extends StatefulWidget {
  final int speedIndex;
  final int timeIndex;
  final bool catVision;
  final bool vibration;
  final bool autoPhoto;
  final String preyGroup;

  const GameScreen({
    super.key,
    this.speedIndex = 1,
    this.timeIndex = 1,
    this.catVision = false,
    this.vibration = false,
    this.autoPhoto = false,
    this.preyGroup = 'rat',
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _PreyData {
  String image;
  Offset pos;
  Offset startPos;
  Offset targetPos;
  Offset controlPoint;
  Offset direction;
  double angle = 0;
  double targetAngle = 0;
  bool visible = true;
  bool isMoving = false;
  final PreyType type;
  final MoveZone zone;
  final double scale;
  final AnimationController moveCtrl;
  final Flutter3DController ctrl3d = Flutter3DController();

  Offset? homeAnchor;
  double driftDir = 1.0;
  double oscPhase = 0.0;

  _PreyData({
    required this.image,
    required this.pos,
    required this.moveCtrl,
  })  : startPos = pos,
        targetPos = pos,
        controlPoint = pos,
        direction = const Offset(1, 0),
        type = _getPreyType(image),
        zone = _getMoveZone(_getPreyType(image)),
        scale =
            _preyImageScale[image] ?? _preyScale[_getPreyType(image)] ?? 1.0;

  bool get isFlying => zone == MoveZone.sky;

  void dispose() {
    moveCtrl.dispose();
  }
}

class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  static const _groupImages = <String, List<String>>{
    'rat': ['rat_front.png', 'rat_side.png', 'rat_walk.png', 'rat_back.png'],
    'butterfly': [
      'green_butterfly.png',
      'blue_butterfly.png',
      'green_butterfly_open.png',
      'blue_butterfly_open.png',
    ],
    'lizard': [
      'green_lizard.png',
      'brown_lizard.png',
      'green_lizard_front.png',
      'brown_lizard_back.png',
    ],
    'laser': ['green_butterfly.png', 'blue_butterfly.png'],
    '3d': [
      // 하늘
      'bird_orange.glb',
      'bird_hover_loop.glb',
      'birds.glb',
      'butterfly.glb',
      'dark_blue_tiger_butterfly.glb',
      'bee.glb',
      // 땅
      'mouse.glb',
      'lizard_run.glb',
      'komodo_dragon_lizard.glb',
      'cockroach.glb',
      'praying_mantis.glb',
    ],
  };

  // 나비 이미지 쌍 (접힘 ↔ 펼침)
  static const _butterflyPairs = {
    'blue_butterfly.png': 'blue_butterfly_open.png',
    'blue_butterfly_open.png': 'blue_butterfly.png',
    'green_butterfly.png': 'green_butterfly_open.png',
    'green_butterfly_open.png': 'green_butterfly.png',
  };

  // 도마뱀 이미지 쌍 (옆/뒤 ↔ 앞)
  static const _lizardPairs = {
    'green_lizard.png': 'green_lizard_front.png',
    'green_lizard_front.png': 'green_lizard.png',
    'brown_lizard.png': 'brown_lizard_back.png',
    'brown_lizard_back.png': 'brown_lizard.png',
  };

  static const _groupSizes = <String, double>{
    'rat': 170.0,
    'butterfly': 200.0,
    'lizard': 170.0,
    'laser': 200.0,
    '3d': 180.0,
  };

  static const _groupSounds = <String, String>{
    'rat': 'sounds/mouse_squeak.mp3',
    'butterfly': 'sounds/butterfly_wingsound.mp3',
    'lizard': 'sounds/lizard.mp3',
    'laser': 'sounds/laser.wav',
    '3d': 'sounds/mouse_squeak.mp3',
  };

  static const _allGroups = ['rat', 'butterfly', 'lizard', 'laser', '3d'];

  // 2D용 (전체 화면)
  static const _skyMinRatio = 0.05;
  static const _skyMaxRatio = 0.90;
  static const _groundMinRatio = 0.05;

  // 3D용 (하늘/땅 분리, 중간 겹침 없음)
  static const _3dSkyMinRatio = 0.05;
  static const _3dSkyMaxRatio = 0.42;
  static const _3dGroundMinRatio = 0.52;

  Timer? _groupChangeTimer;
  String _currentGroup = 'rat';
  double _iconBox = 170.0;
  final math.Random _rnd = math.Random();

  // 각 사냥감의 이미지 전환 타이머
  final Map<int, Timer> _spriteTimers = {};

  late AnimationController _introCtrl;
  late Animation<double> _introAnim;
  String _introImage = 'rat_front.png';
  bool _introVisible = true;

  final List<_PreyData> _preys = [];

  late AnimationController _rotTicker;

  Offset _laserPos = Offset.zero;
  AnimationController? _laserCtrl;
  Animation<Offset>? _laserAnim;
  final Color _laserColor = const Color(0xFF00BFFF);
  bool _laserTouched = false;

  late AnimationController _flapCtrl;
  late AnimationController _wiggleCtrl;

  final List<_PopEffect> _pops = [];
  double _slideProgress = 0.0;

  Timer? _gameTimer;
  int _remainSeconds = 0;
  int _touchCount = 0;
  bool _gameStarted = false;

  CameraController? _cameraCtrl;
  bool _cameraReady = false;
  int _photosTaken = 0;
  final List<String> _photosPaths = [];
  Timer? _photoTimer;
  bool _showCameraFlash = false;
  bool _showCatFlash = false;

  late AudioPlayer _sfxPlayer;

  // -------------------------------------------------------------------------
  // 카메라 / 오토포토
  // -------------------------------------------------------------------------

  Future<void> _initCamera() async {
    if (!widget.autoPhoto) return;
    final status = await Permission.camera.request();
    if (!status.isGranted) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(
              '📸 자동촬영을 위해 카메라 권한이 필요해요\n설정 > 앱 > Catcha 에서 허용해주세요',
              style: TextStyle(fontSize: 13, height: 1.5),
            ),
            backgroundColor: const Color(0xFF0D1F3C),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            duration: const Duration(seconds: 4),
          ),
        );
      }
      return;
    }
    final cameras = await availableCameras();
    if (cameras.isEmpty) return;
    final front = cameras.firstWhere(
      (c) => c.lensDirection == CameraLensDirection.front,
      orElse: () => cameras.first,
    );
    _cameraCtrl = CameraController(front, ResolutionPreset.medium);
    await _cameraCtrl!.initialize();
    if (mounted) setState(() => _cameraReady = true);
    _scheduleAutoPhoto();
  }

  void _scheduleAutoPhoto() {
    if (!widget.autoPhoto || !_cameraReady) return;
    final count = 1;
    for (var i = 0; i < count; i++) {
      final delay = 10000;
      Future.delayed(Duration(milliseconds: delay), () async {
        if (!mounted || !_cameraReady || _photosTaken >= 2) return;
        await _takePhoto();
      });
    }
  }

  Future<void> _takePhoto() async {
    if (_cameraCtrl == null || !_cameraCtrl!.value.isInitialized) return;
    try {
      final file = await _cameraCtrl!.takePicture();
      await Gal.putImage(file.path, album: 'Catcha');
      await saveCatchaPhoto(file.path);
      _photosTaken++;
      _photosPaths.add(file.path);
      if (mounted) {
        setState(() => _showCameraFlash = true);
        unawaited(Future.delayed(const Duration(milliseconds: 700), () {
          if (mounted) setState(() => _showCameraFlash = false);
        }));
      }
    } catch (e) {
      debugPrint('photo error: $e');
    }
  }

  // -------------------------------------------------------------------------
  // 라이프사이클
  // -------------------------------------------------------------------------

  @override
  void initState() {
    super.initState();
    _sfxPlayer = AudioPlayer();

    Future.microtask(() async {
      await AudioPlayer.global.setAudioContext(
        AudioContext(
          android: AudioContextAndroid(
            isSpeakerphoneOn: false,
            stayAwake: false,
            contentType: AndroidContentType.sonification,
            usageType: AndroidUsageType.game,
            audioFocus: AndroidAudioFocus.gain,
          ),
        ),
      );
    });

    _introCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );
    _introAnim = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.0, end: 1.8)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 35,
      ),
      TweenSequenceItem(
        tween: ConstantTween<double>(1.8),
        weight: 30,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.8, end: 0.0)
            .chain(CurveTween(curve: Curves.easeIn)),
        weight: 35,
      ),
    ]).animate(_introCtrl);
    _introCtrl.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        setState(() => _introVisible = false);
        _startGame();
      }
    });

    _rotTicker = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat();
    _rotTicker.addListener(_lerpAngles);

    _flapCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    )..repeat(reverse: true);

    _wiggleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    )..repeat(reverse: true);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _currentGroup = widget.preyGroup == 'random'
          ? _allGroups[_rnd.nextInt(_allGroups.length)]
          : widget.preyGroup;
      final baseSize = _groupSizes[_currentGroup]!;
      final shortSide = MediaQuery.sizeOf(context).shortestSide;
      _iconBox = shortSide > 600 ? baseSize * 1.4 : baseSize;

      if (widget.preyGroup == 'random' && widget.timeIndex >= 1) {
        _startGroupChangeTimer();
      }

      _introImage = _currentGroup == 'laser' || _currentGroup == '3d'
          ? ''
          : _currentGroup == 'rat'
              ? 'rat_front.png'
              : _groupImages[_currentGroup]![0];

      unawaited(_initCamera());
      _startGameTimer();
      _introCtrl.forward();
    });
  }

  @override
  void dispose() {
    _groupChangeTimer?.cancel();
    _gameTimer?.cancel();
    _photoTimer?.cancel();
    _cameraCtrl?.dispose();
    _sfxPlayer.dispose();
    _introCtrl.dispose();
    _rotTicker.dispose();
    _laserCtrl?.dispose();
    _flapCtrl.dispose();
    _wiggleCtrl.dispose();
    for (final p in _preys) {
      p.dispose();
    }
    for (final t in _spriteTimers.values) {
      t.cancel();
    }
    _spriteTimers.clear();
    super.dispose();
  }

  static const double _rotLerpFactor = 0.15;

  // speedIndex: 0=느림, 1=보통, 2=빠름
  static const _speedMultipliers = [2.5, 1.0, 0.2];

  double get _speedMult {
    final base = _speedMultipliers[widget.speedIndex.clamp(0, 2)];
    return widget.catVision ? base * 0.7 : base; // 고양이 모드에서 더 빠르게
  }

  // 고양이 모드에서 방향 변화량 증가
  double _angleChange(double base) {
    return widget.catVision ? base * 2.5 : base;
  }

  void _lerpAngles() {
    if (!mounted) return;
    for (final p in _preys) {
      final diff = _angleDiff(p.targetAngle, p.angle);
      if (diff.abs() > 0.001) {
        p.angle += diff * _rotLerpFactor;
      } else {
        p.angle = p.targetAngle;
      }
    }
  }

  // -------------------------------------------------------------------------
  // 그룹 / 타이머
  // -------------------------------------------------------------------------

  void _startSpriteTimer(int idx, _PreyData prey) {
    _spriteTimers[idx]?.cancel();

    void scheduleNext() {
      final isButterfly = _currentGroup == 'butterfly';
      // 나비: 200~400ms마다 파닥, 도마뱀: 2~5초마다 돌아봄
      final ms = isButterfly
          ? 200 + _rnd.nextInt(200)
          : 2000 + _rnd.nextInt(3000);

      _spriteTimers[idx] = Timer(Duration(milliseconds: ms), () {
        if (!mounted || idx >= _preys.length) return;
        final p = _preys[idx];
        if (!p.visible) {
          scheduleNext();
          return;
        }

        final pairs = isButterfly ? _butterflyPairs : _lizardPairs;
        final next = pairs[p.image];
        if (next != null) {
          setState(() => p.image = next);
        }
        scheduleNext();
      });
    }

    scheduleNext();
  }

  void _startGroupChangeTimer() {
    void scheduleNext() {
      final delay = _rnd.nextInt(30000) + 30000;
      _groupChangeTimer = Timer(Duration(milliseconds: delay), () {
        if (!mounted) return;
        _changeGroup();
        scheduleNext();
      });
    }

    scheduleNext();
  }

  void _changeGroup() {
    if (!mounted) return;
    final available = _allGroups.where((g) => g != _currentGroup).toList();
    final newGroup = available[_rnd.nextInt(available.length)];
    setState(() {
      _currentGroup = newGroup;
      for (final p in _preys) {
        p.dispose();
      }
      _preys.clear();
      for (final t in _spriteTimers.values) {
        t.cancel();
      }
      _spriteTimers.clear();
    });
    Future.delayed(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      if (_currentGroup == 'laser') {
        _startLaser();
      } else {
        _spawnPreys();
      }
    });
  }

  void _startGameTimer() {
    final minutes = [1, 6, 0][widget.timeIndex];
    if (minutes == 0) return;
    _remainSeconds = minutes * 60;
    _gameTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() => _remainSeconds--);
      if (_remainSeconds <= 0) {
        t.cancel();
        _gameTimer = null;
        _endGame();
      }
    });
  }

  void _endGame() {
    _groupChangeTimer?.cancel();
    _introCtrl.stop();
    _rotTicker.stop();
    for (final p in _preys) {
      p.moveCtrl.stop();
    }
    _goToCatchReport();
  }

  void _goToCatchReport() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => CatchReportScreen(
          touchCount: _touchCount,
          photoPaths: _photosPaths,
          speedIndex: widget.speedIndex,
          timeIndex: widget.timeIndex,
          autoPhoto: widget.autoPhoto,
          preyGroup: widget.preyGroup,
        ),
      ),
    );
  }

  String _formatTime(int s) {
    final m = s ~/ 60;
    final sec = s % 60;
    return '${m.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}';
  }

  void _startGame() {
    if (!mounted) return;
    setState(() => _gameStarted = true);
    if (_currentGroup == 'laser') {
      _startLaser();
    } else {
      _spawnPreys();
    }
  }

  // -------------------------------------------------------------------------
  // Zone / 크기 유틸
  // -------------------------------------------------------------------------

  double _boxOf(_PreyData p) => _iconBox * p.scale;

  ({double minY, double maxY}) _zoneBounds(MoveZone zone, Size size, double box,
      {PreyType? type}) {
    final is3d = _currentGroup == '3d';
    if (zone == MoveZone.sky) {
      final minY = size.height * (is3d ? _3dSkyMinRatio : _skyMinRatio);
      final maxRatio = is3d
          ? (type == PreyType.birdHover ? 0.28 : _3dSkyMaxRatio)
          : (type == PreyType.birdHover ? 0.85 : _skyMaxRatio);
      return (
        minY: minY,
        maxY: size.height * maxRatio,
      );
    }
    return (
      minY: size.height * (is3d ? _3dGroundMinRatio : _groundMinRatio),
      maxY: size.height - kBottomReserve - box,
    );
  }

  Offset _clampToZone(_PreyData p, Offset pos, Size size) {
    final box = _boxOf(p);
    final b = _zoneBounds(p.zone, size, box, type: p.type);
    return Offset(
      pos.dx.clamp(0, size.width - box),
      pos.dy.clamp(b.minY, b.maxY < b.minY ? b.minY : b.maxY),
    );
  }

  Offset _resolveTarget(_PreyData prey, Offset rawTarget, Size size) {
    final clamped = _clampToZone(prey, rawTarget, size);
    final dyClip = (rawTarget.dy - clamped.dy).abs();
    if (dyClip > 10) {
      prey.direction =
          _normalize(Offset(prey.direction.dx, -prey.direction.dy));
    }
    return clamped;
  }

  // -------------------------------------------------------------------------
  // 스폰
  // -------------------------------------------------------------------------

  void _spawnPreys() {
    if (!mounted) return;
    final images = _groupImages[_currentGroup]!;
    final size = MediaQuery.sizeOf(context);
    final count =
        _currentGroup == '3d' ? (2 + _rnd.nextInt(2)) : _rnd.nextInt(2) + 1;

    for (var i = 0; i < count; i++) {
      final img = images[_rnd.nextInt(images.length)];

      final ctrl = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 2000),
      );
      final prey = _PreyData(image: img, pos: Offset.zero, moveCtrl: ctrl);
      final box = _boxOf(prey);
      final bounds = _zoneBounds(prey.zone, size, box, type: prey.type);
      final maxY = bounds.maxY < bounds.minY ? bounds.minY : bounds.maxY;

      prey.pos = Offset(
        _rnd.nextDouble() * (size.width - box).clamp(0.0, double.infinity),
        bounds.minY + _rnd.nextDouble() * (maxY - bounds.minY),
      );
      prey.startPos = prey.pos;
      prey.targetPos = prey.pos;
      prey.controlPoint = prey.pos;

      if (prey.type == PreyType.birdHover) {
        prey.homeAnchor = prey.pos;
        prey.driftDir = _rnd.nextBool() ? 1.0 : -1.0;
        prey.oscPhase = _rnd.nextDouble() * math.pi * 2;
      }

      _preys.add(prey);
      final idx = _preys.length - 1;

      ctrl.addListener(() {
        if (!mounted || idx >= _preys.length) return;
        final p = _preys[idx];
        final t = ctrl.value;
        final newPos = _bezier(p.startPos, p.controlPoint, p.targetPos, t);
        final vel = newPos - p.pos;
        if (vel.distance > 0.5) {
          p.targetAngle = math.atan2(vel.dy, vel.dx);
          p.direction = _normalize(vel);
        }
        setState(() => p.pos = newPos);
      });
      ctrl.addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          _scheduleNextMove(idx);
        }
      });

      // 나비/도마뱀 스프라이트 전환 타이머 시작
      if (_currentGroup == 'butterfly' || _currentGroup == 'lizard') {
        _startSpriteTimer(idx, prey);
      }

      Future.delayed(
          Duration(milliseconds: i * 500), () => _movePreyToRandom(idx));
    }
  }

  // -------------------------------------------------------------------------
  // 레이저 모드
  // -------------------------------------------------------------------------

  void _startLaser() {
    if (!mounted) return;
    final size = MediaQuery.sizeOf(context);
    _laserPos = Offset(size.width / 2, size.height / 2);
    _moveLaserToRandom();
  }

  void _moveLaserToRandom() {
    if (!mounted || _currentGroup != 'laser') return;
    final size = MediaQuery.sizeOf(context);
    final newTarget = Offset(
      50 + _rnd.nextDouble() * (size.width - 100),
      50 + _rnd.nextDouble() * (size.height - kBottomReserve - 100),
    );
    final dist = (newTarget - _laserPos).distance;

    // 우다다 패턴: 20% 확률로 초고속 돌진, 나머지는 느리게 배회
    final isSprint = _rnd.nextDouble() < 0.5;
    final ms = isSprint
        ? (dist * 0.8 * _speedMult).clamp(80.0, 400.0).toInt()
        : (dist * 5.0 * _speedMult).clamp(600.0, 4000.0).toInt();

    _laserCtrl?.dispose();
    _laserCtrl =
        AnimationController(vsync: this, duration: Duration(milliseconds: ms));
    _laserAnim = Tween<Offset>(begin: _laserPos, end: newTarget).animate(
      CurvedAnimation(
        parent: _laserCtrl!,
        curve: isSprint ? Curves.easeIn : Curves.easeInOut,
      ),
    );
    _laserCtrl!.addListener(() {
      if (mounted) setState(() => _laserPos = _laserAnim!.value);
    });
    _laserCtrl!.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        final pauseMs = isSprint
            ? _rnd.nextInt(300) + 100 // 우다다 후 짧은 정지
            : _rnd.nextInt(2000) + 1000; // 배회 후 긴 정지 (응시)
        Future.delayed(Duration(milliseconds: pauseMs), _moveLaserToRandom);
      }
    });
    _laserCtrl!.forward();
  }

  // ★ 수정: 잡으면 레이저 사라졌다가 새 위치로 재등장
  void _onLaserTap() async {
    _touchCount++;
    _spawnPop(_laserPos.dx, _laserPos.dy);

    if (widget.vibration) {
      HapticFeedback.mediumImpact();
    }
    HapticFeedback.lightImpact();
    try {
      final player = AudioPlayer();
      await player.play(AssetSource('sounds/laser.wav'));
      Future.delayed(const Duration(milliseconds: 800), () {
        player.stop();
        player.dispose();
      });
    } catch (e) {
      debugPrint('laser sfx error: $e');
    }

    // 레이저 숨기고 이동 멈춤
    _laserCtrl?.stop();
    setState(() => _laserTouched = true);

    // 0.5초 후 새 위치로 이동 재시작
    Future.delayed(const Duration(milliseconds: 500), () {
      if (!mounted || _currentGroup != 'laser') return;
      setState(() => _laserTouched = false);
      _moveLaserToRandom();
    });
  }

  // ★ 수정: _laserTouched 일 때 레이저 숨김
  Widget _buildLaser() {
    if (_laserTouched) return const SizedBox.shrink();

    return Positioned(
      left: _laserPos.dx - 40,
      top: _laserPos.dy - 40,
      child: GestureDetector(
        onTap: _onLaserTap,
        child: Container(
          width: 80,
          height: 80,
          color: Colors.transparent,
          alignment: Alignment.center,
          child: Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _laserColor.withValues(alpha: 0.9),
              boxShadow: [
                BoxShadow(
                  color: _laserColor.withValues(alpha: 0.6),
                  blurRadius: 15,
                  spreadRadius: 4,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // 이동 스케줄 / 디스패처
  // -------------------------------------------------------------------------

  void _scheduleNextMove(int idx) {
    if (!mounted || idx >= _preys.length) return;
    final prey = _preys[idx];
    setState(() => prey.isMoving = false);

    int pauseMs;
    switch (prey.type) {
      case PreyType.mouse:
        pauseMs = _rnd.nextInt(3) == 0
            ? _rnd.nextInt(1200) + 600
            : _rnd.nextInt(250) + 80;
        break;
      case PreyType.cockroach:
        pauseMs = _rnd.nextInt(150) + 40;
        break;
      case PreyType.lizard:
        pauseMs = _rnd.nextInt(900) + 900;
        break;
      case PreyType.mantis:
        pauseMs = _rnd.nextInt(2500) + 1500;
        break;
      case PreyType.birdFly:
        pauseMs = _rnd.nextInt(800) + 400;
        break;
      case PreyType.birdHover:
        pauseMs = _rnd.nextInt(700) + 300;
        break;
      case PreyType.butterfly:
        pauseMs = _rnd.nextInt(500) + 200;
        break;
      case PreyType.bee:
        pauseMs = _rnd.nextInt(200) + 80;
        break;
      case PreyType.lion:
        pauseMs = _rnd.nextInt(1200) + 600;
        break;
      case PreyType.other:
        pauseMs = _rnd.nextInt(800) + 200;
    }

    Future.delayed(
        Duration(milliseconds: pauseMs), () => _movePreyToRandom(idx));
  }

  void _movePreyToRandom(int idx) {
    if (!mounted || idx >= _preys.length) return;
    final prey = _preys[idx];
    if (!prey.visible) return;
    final size = MediaQuery.sizeOf(context);

    if (prey.zone == MoveZone.sky) {
      _moveAir(prey, size);
    } else {
      _moveGround(prey, size);
    }
  }

  // -------------------------------------------------------------------------
  // 지상(ground) 이동 로직
  // -------------------------------------------------------------------------

  void _moveGround(_PreyData prey, Size size) {
    switch (prey.type) {
      case PreyType.mouse:
        _moveMouse(prey, size);
        break;
      case PreyType.cockroach:
        _moveCockroach(prey, size);
        break;
      case PreyType.lizard:
        _moveLizard(prey, size);
        break;
      case PreyType.mantis:
        _moveMantis(prey, size);
        break;
      case PreyType.lion:
        _moveLion(prey, size);
        break;
      default:
        _moveDefault(prey, size);
    }
  }

  void _moveMouse(_PreyData prey, Size size) {
    final angleChange = _angleChange((_rnd.nextDouble() - 0.5) * 0.5);
    prey.direction = _normalize(_rotate(prey.direction, angleChange));
    final dist = 30.0 + _rnd.nextDouble() * 50.0;
    final target = _resolveTarget(prey, prey.pos + prey.direction * dist, size);
    _applyMove(
      prey,
      target,
      (dist * 4).toInt().clamp(180, 420),
      curved: false,
    );
  }

  void _moveCockroach(_PreyData prey, Size size) {
    final angleChange = _angleChange((_rnd.nextDouble() - 0.5) * 0.25);
    prey.direction = _normalize(_rotate(prey.direction, angleChange));
    final dist = 100.0 + _rnd.nextDouble() * 120.0;
    final target = _resolveTarget(prey, prey.pos + prey.direction * dist, size);
    _applyMove(
      prey,
      target,
      (dist * 0.8).toInt().clamp(160, 320),
      curved: false,
      preTurnMs: 60,
    );
  }

  void _moveLizard(_PreyData prey, Size size) {
    final angleChange = _angleChange((_rnd.nextDouble() - 0.5) * math.pi);
    prey.direction = _normalize(_rotate(prey.direction, angleChange));
    final dist = 150.0 + _rnd.nextDouble() * 100.0;
    final target = _resolveTarget(prey, prey.pos + prey.direction * dist, size);
    _applyMove(
      prey,
      target,
      (dist * 1.2).toInt().clamp(220, 420),
      curved: false,
      preTurnMs: 250,
    );
  }

  void _moveMantis(_PreyData prey, Size size) {
    final angleChange = (_rnd.nextDouble() - 0.5) * 0.6;
    prey.direction = _normalize(_rotate(prey.direction, angleChange));
    final dist = 50.0 + _rnd.nextDouble() * 60.0;
    final target = _resolveTarget(prey, prey.pos + prey.direction * dist, size);
    _applyMove(
      prey,
      target,
      (dist * 10).toInt().clamp(600, 1400),
      curved: false,
      preTurnMs: 400,
    );
  }

  void _moveLion(_PreyData prey, Size size) {
    final angleChange = (_rnd.nextDouble() - 0.5) * 0.5;
    prey.direction = _normalize(_rotate(prey.direction, angleChange));
    final dist = 80.0 + _rnd.nextDouble() * 100.0;
    final target = _resolveTarget(prey, prey.pos + prey.direction * dist, size);
    _applyMove(
      prey,
      target,
      (dist * 2.5).toInt().clamp(800, 2000),
      curved: false,
      preTurnMs: 300,
    );
  }

  // -------------------------------------------------------------------------
  // 공중(sky) 이동 로직
  // -------------------------------------------------------------------------

  void _moveAir(_PreyData prey, Size size) {
    switch (prey.type) {
      case PreyType.birdFly:
        _moveBirdFly(prey, size);
        break;
      case PreyType.birdHover:
        _moveBirdHover(prey, size);
        break;
      case PreyType.butterfly:
        _moveButterfly(prey, size);
        break;
      case PreyType.bee:
        _moveBee(prey, size);
        break;
      default:
        _moveDefault(prey, size);
    }
  }

  void _moveBirdFly(_PreyData prey, Size size) {
    final box = _boxOf(prey);
    final fromLeft = _rnd.nextBool();
    final y = size.height * _skyMinRatio +
        _rnd.nextDouble() * (size.height * (_skyMaxRatio - _skyMinRatio));

    final start = fromLeft ? Offset(-box, y) : Offset(size.width + box, y);
    final target = fromLeft
        ? Offset(size.width + box, y + (_rnd.nextDouble() - 0.5) * 60)
        : Offset(-box, y + (_rnd.nextDouble() - 0.5) * 60);

    prey.direction = _normalize(target - start);
    final dirAngle = math.atan2(target.dy - start.dy, target.dx - start.dx);
    setState(() {
      prey.pos = start;
      prey.startPos = start;
      prey.targetAngle = dirAngle;
    });

    _applyMove(
      prey,
      target,
      3000 + _rnd.nextInt(2000),
      curved: false,
      preTurnMs: 0,
    );
  }

  void _moveBirdHover(_PreyData prey, Size size) {
    prey.homeAnchor ??= prey.pos;
    final anchor = prey.homeAnchor!;

    final angleChange = prey.driftDir * (0.3 + _rnd.nextDouble() * 0.4);
    prey.direction = _normalize(_rotate(prey.direction, angleChange));

    final dist = 30.0 + _rnd.nextDouble() * 30.0;
    var target = prey.pos + prey.direction * dist;

    const maxRadius = 80.0;
    final fromAnchor = target - anchor;
    if (fromAnchor.distance > maxRadius) {
      target = anchor + _normalize(fromAnchor) * maxRadius;
    }

    target = _clampToZone(prey, target, size);
    _applyMove(
      prey,
      target,
      (dist * 25).toInt().clamp(900, 1600),
      curved: true,
      preTurnMs: 200,
    );
  }

  void _moveButterfly(_PreyData prey, Size size) {
    final angleChange = _angleChange((_rnd.nextDouble() - 0.5) * 0.8);
    prey.direction = _normalize(_rotate(prey.direction, angleChange));
    final dist = 60.0 + _rnd.nextDouble() * 80.0;
    final target = _resolveTarget(prey, prey.pos + prey.direction * dist, size);
    _applyMove(
      prey,
      target,
      (dist * 16).toInt().clamp(1500, 3000),
      curved: true,
      preTurnMs: 250,
    );
  }

  void _moveBee(_PreyData prey, Size size) {
    final angleChange = _angleChange((_rnd.nextDouble() - 0.5) * 0.7);
    prey.direction = _normalize(_rotate(prey.direction, angleChange));
    final dist = 40.0 + _rnd.nextDouble() * 50.0;
    final target = _resolveTarget(prey, prey.pos + prey.direction * dist, size);
    _applyMove(
      prey,
      target,
      (dist * 6).toInt().clamp(300, 700),
      curved: true,
      preTurnMs: 100,
    );
  }

  void _moveDefault(_PreyData prey, Size size) {
    final target = _clampToZone(
      prey,
      Offset(
        _rnd.nextDouble() * size.width,
        _rnd.nextDouble() * size.height,
      ),
      size,
    );
    _applyMove(prey, target, 1000, curved: true);
  }

  // -------------------------------------------------------------------------
  // 공통 이동 적용
  // -------------------------------------------------------------------------

  void _applyMove(
    _PreyData prey,
    Offset target,
    int ms, {
    bool curved = false,
    int? preTurnMs,
  }) {
    final diff = target - prey.pos;
    if (diff.distance > 0.5) {
      prey.direction = _normalize(diff);
      prey.targetAngle = math.atan2(diff.dy, diff.dx);
    }

    final autoTurn =
        (120 + _angleDiff(prey.targetAngle, prey.angle).abs() * 180.0)
            .toInt()
            .clamp(120, 380);
    final delayMs = preTurnMs ?? autoTurn;

    void start() {
      if (!mounted || !prey.visible) return;
      setState(() {
        prey.startPos = prey.pos;
        prey.targetPos = target;
        Offset cp;
        if (curved) {
          final mid = (prey.pos + target) / 2;
          var normal = Offset(prey.direction.dy, -prey.direction.dx);
          if (prey.zone == MoveZone.ground && normal.dy < 0) {
            normal = -normal;
          } else if (prey.zone == MoveZone.sky && normal.dy > 0) {
            normal = -normal;
          }
          cp = mid + normal * (40 + _rnd.nextDouble() * 40);
        } else {
          cp = (prey.pos + target) / 2;
        }
        prey.controlPoint = _clampToZone(prey, cp, MediaQuery.sizeOf(context));
        prey.isMoving = true;
      });
      final adjustedMs = (ms * _speedMult).toInt().clamp(80, 6000);
      prey.moveCtrl.duration = Duration(milliseconds: adjustedMs);
      prey.moveCtrl.forward(from: 0);
    }

    if (delayMs <= 0) {
      start();
    } else {
      Future.delayed(Duration(milliseconds: delayMs), start);
    }
  }

  // -------------------------------------------------------------------------
  // 탭 / 효과
  // -------------------------------------------------------------------------

  Future<void> _playSfx() async {
    try {
      final sound = _groupSounds[_currentGroup] ?? _groupSounds['rat']!;
      await _sfxPlayer.stop();
      await _sfxPlayer.play(AssetSource(sound));
      await Future.delayed(const Duration(milliseconds: 1500));
      await _sfxPlayer.stop();
    } catch (e) {
      debugPrint('sfx error: $e');
    }
  }

  Future<void> _onPreyTap(int idx) async {
    if (idx >= _preys.length) return;
    _touchCount++;

    if (widget.catVision) {
      setState(() => _showCatFlash = true);
      Future.delayed(const Duration(milliseconds: 150), () {
        if (mounted) setState(() => _showCatFlash = false);
      });
    }
    if (widget.vibration) {
      final hasVibrator = await Vibration.hasVibrator();
      if (hasVibrator) {
        final hasAmplitude = await Vibration.hasAmplitudeControl();
        if (hasAmplitude) {
          await Vibration.vibrate(duration: 100, amplitude: 255);
        } else {
          await Vibration.vibrate(duration: 100);
        }
      }
    }

    final prey = _preys[idx];
    final box = _boxOf(prey);
    final renderYOffset = _preyRenderYOffset[prey.type] ?? 0.0;
    final cx = prey.pos.dx + box / 2;
    final cy = prey.pos.dy + renderYOffset + box / 2;

    _spawnPop(cx, cy);
    unawaited(_playSfx());

    prey.moveCtrl.stop();
    setState(() => prey.visible = false);

    final reappearMs = _rnd.nextInt(2000) + 1000;
    await Future.delayed(Duration(milliseconds: reappearMs));
    if (!mounted || idx >= _preys.length) return;

    final visibleCount = _preys.where((p) => p.visible).length;
    if (visibleCount == 0 || _rnd.nextBool()) {
      final size = MediaQuery.sizeOf(context);
      // 재등장 시 같은 그룹에서 랜덤으로 다른 이미지 선택
      final images = _groupImages[_currentGroup]!;
      prey.image = images[_rnd.nextInt(images.length)];
      final bounds = _zoneBounds(prey.zone, size, box, type: prey.type);
      final maxY = bounds.maxY < bounds.minY ? bounds.minY : bounds.maxY;
      final newPos = Offset(
        _rnd.nextDouble() * (size.width - box).clamp(0.0, double.infinity),
        bounds.minY + _rnd.nextDouble() * (maxY - bounds.minY),
      );
      setState(() {
        prey.pos = newPos;
        prey.startPos = newPos;
        prey.visible = true;
        if (prey.type == PreyType.birdHover) {
          prey.homeAnchor = newPos;
        }
      });
      Future.delayed(
          const Duration(milliseconds: 200), () => _movePreyToRandom(idx));
    }
  }

  void _spawnPop(double cx, double cy) {
    late AnimationController ctrl;
    ctrl = AnimationController(vsync: this, duration: kPopDuration);
    final pop = _PopEffect(cx: cx, cy: cy, controller: ctrl);
    setState(() => _pops.add(pop));
    ctrl.forward().then((_) {
      if (!mounted) return;
      setState(() => _pops.remove(pop));
      ctrl.dispose();
    });
  }

  void _onSlideUpdate(DragUpdateDetails d, double barWidth) {
    setState(() {
      _slideProgress = (_slideProgress + d.delta.dx / barWidth).clamp(0.0, 1.0);
    });
  }

  void _onSlideEnd(DragEndDetails _) {
    if (_slideProgress >= 0.85) _endGame();
    setState(() => _slideProgress = 0.0);
  }

  // -------------------------------------------------------------------------
  // 렌더링
  // -------------------------------------------------------------------------

  Widget _buildPrey(int idx) {
    final prey = _preys[idx];
    if (!prey.visible) return const SizedBox.shrink();

    final box = _boxOf(prey);
    final isButterflySprite = _currentGroup == 'butterfly';
    final isLizardSprite = _currentGroup == 'lizard';
    final facingOffset = _preyFacingOffset[prey.type] ?? 0.0;
    final renderYOffset = _preyRenderYOffset[prey.type] ?? 0.0;
    final oscAmp = prey.type == PreyType.birdHover ? 8.0 : 0.0;

    return AnimatedBuilder(
      animation: _rotTicker,
      builder: (context, _) {
        Widget inner;
        if (_currentGroup == '3d') {
          inner = Transform.rotate(
            angle: prey.angle + facingOffset,
            child: Flutter3DViewer(
              key: ValueKey('3d_${prey.image}_$idx'),
              src: 'assets/models/${prey.image}',
              controller: prey.ctrl3d,
              onLoad: (_) => prey.ctrl3d.playAnimation(),
              enableTouch: false,
            ),
          );
        } else {
          inner = AnimatedBuilder(
            animation: isButterflySprite
                ? _rotTicker
                : isLizardSprite
                    ? _wiggleCtrl
                    : _rotTicker,
            builder: (_, child) {
              if (isButterflySprite) {
                // 이미지 교체 방식으로 파닥거림 구현 (rotateY 제거)
                return Transform.rotate(
                  angle: prey.angle * 0.1,
                  child: child,
                );
              } else if (isLizardSprite) {
                final wiggle = prey.isMoving
                    ? math.sin(_wiggleCtrl.value * math.pi) * 0.04
                    : 0.0;
                return Transform.rotate(
                  angle: prey.angle + wiggle,
                  child: child,
                );
              }
              return Transform.rotate(
                angle: prey.angle,
                child: child,
              );
            },
            child: Image.asset(
              'assets/images/${prey.image}',
              width: box,
              height: box,
              fit: BoxFit.contain,
            ),
          );
        }

        final oscY = oscAmp == 0.0
            ? 0.0
            : math.sin(_rotTicker.value * 2 * math.pi + prey.oscPhase) * oscAmp;

        return Positioned(
          key: ValueKey('prey_${_currentGroup}_$idx'),
          top: prey.pos.dy + renderYOffset + oscY,
          left: prey.pos.dx,
          width: box,
          height: box,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _onPreyTap(idx),
            child: inner,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isLandscape = size.width > size.height;
    final barWidth = isLandscape ? size.width * 0.3 : size.width * 0.55;

    return Scaffold(
      backgroundColor: CatColors.background,
      body: Stack(
        clipBehavior: Clip.none,
        fit: StackFit.expand,
        children: [
          if (_currentGroup == '3d')
            Positioned.fill(
              child: Image.asset(
                'assets/images/bg_3d.png',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFF87CEEB), Color(0xFF4CAF50)],
                      stops: [0.4, 0.6],
                    ),
                  ),
                ),
              ),
            ),
          if (_remainSeconds > 0)
            Positioned(
              top: MediaQuery.of(context).padding.top + 12,
              right: 16,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF0D1F3C).withValues(alpha: 0.75),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: const Color(0xFFC9A84C).withValues(alpha: 0.4)),
                ),
                child: Text(
                  _formatTime(_remainSeconds),
                  style: const TextStyle(
                    color: Color(0xFFC9A84C),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
            ),
          // 고양이 시점 - 어두운 배경 오버레이
          if (widget.catVision)
            Positioned.fill(
              child: IgnorePointer(
                child: Container(
                  color: Colors.black.withValues(alpha: 0.55),
                ),
              ),
            ),
          // 고양이 시점 - 비네팅 (인트로 뒤)
          if (widget.catVision)
            Positioned.fill(
              child: IgnorePointer(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment.center,
                      radius: 0.8,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.8),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          if (_introVisible)
            Center(
              child: AnimatedBuilder(
                animation: _introAnim,
                builder: (_, __) => Transform.scale(
                  scale: _introAnim.value,
                  child: _currentGroup == 'laser' || _currentGroup == '3d'
                      ? Container(
                          width: _iconBox * 0.4,
                          height: _iconBox * 0.4,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color:
                                const Color(0xFF00BFFF).withValues(alpha: 0.9),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF00BFFF)
                                    .withValues(alpha: 0.6),
                                blurRadius: 40,
                                spreadRadius: 10,
                              ),
                            ],
                          ),
                        )
                      : Image.asset(
                          'assets/images/$_introImage',
                          width: _iconBox,
                          height: _iconBox,
                          fit: BoxFit.contain,
                        ),
                ),
              ),
            ),
          // 고양이 시점 - 동물 주변 빛 효과
          if (widget.catVision && _gameStarted && _currentGroup != 'laser')
            for (var i = 0; i < _preys.length; i++)
              if (_preys[i].visible)
                Positioned(
                  left: _preys[i].pos.dx - 20,
                  top: _preys[i].pos.dy - 20,
                  width: _boxOf(_preys[i]) + 40,
                  height: _boxOf(_preys[i]) + 40,
                  child: IgnorePointer(
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.yellow.withValues(alpha: 0.3),
                            blurRadius: 30,
                            spreadRadius: 10,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
          // 레이저 빛 효과
          if (widget.catVision && _gameStarted && _currentGroup == 'laser')
            Positioned(
              left: _laserPos.dx - 40,
              top: _laserPos.dy - 40,
              width: 80,
              height: 80,
              child: IgnorePointer(
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.white.withValues(alpha: 0.5),
                        blurRadius: 40,
                        spreadRadius: 15,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          if (_gameStarted && _currentGroup != 'laser')
            for (var i = 0; i < _preys.length; i++) _buildPrey(i),
          if (_gameStarted && _currentGroup == 'laser') _buildLaser(),
          for (final pop in _pops) _PopWidget(pop: pop),
          // 기존 고양이 시점 블록 제거됨
          // 잡을 때 번쩍임
          if (_showCatFlash)
            Positioned.fill(
              child: IgnorePointer(
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.6),
                      width: 20,
                    ),
                  ),
                ),
              ),
            ),
          if (_showCameraFlash)
            const Center(
              child: Text('📸', style: TextStyle(fontSize: 28)),
            ),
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

class _PopEffect {
  final double cx;
  final double cy;
  final AnimationController controller;

  const _PopEffect({
    required this.cx,
    required this.cy,
    required this.controller,
  });
}

class _PopWidget extends StatelessWidget {
  final _PopEffect pop;

  const _PopWidget({required this.pop});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: pop.controller,
      builder: (_, __) {
        final t = pop.controller.value;
        final scale = Curves.easeOut.transform(t);
        final alpha = 1.0 - Curves.easeIn.transform(t);
        final radius = 60.0 * scale;
        return Positioned(
          left: pop.cx - radius,
          top: pop.cy - radius,
          width: radius * 2,
          height: radius * 2,
          child: Opacity(
            opacity: alpha.clamp(0.0, 1.0),
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: CatColors.popRing,
                  width: 3.0 * (1 - scale * 0.5),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
