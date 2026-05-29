import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../widgets/ad_banner.dart';

class _TarotCard {
  final String image;
  final String name;
  final String keyword;
  final List<List<String>> positionsByCategory;

  const _TarotCard({
    required this.image,
    required this.name,
    required this.keyword,
    required this.positionsByCategory,
  });
}

const _position1Cards = [
  _TarotCard(
    image: 'tarot_fool.png',
    name: 'The Fool',
    keyword: '새로운 시작 · 순수 · 무한한 가능성',
    positionsByCategory: [
      ['아직 아무것도 정해지지 않은 상태예요. 백지 같은 날이에요.', '', ''],
      ['이 감정이 뭔지 아직 정리가 안 된 상태예요. 시작인지 아닌지도 모르는 단계예요.', '', ''],
      ['준비가 덜 된 것 같은 느낌 맞아요. 근데 그게 정상이에요.', '', ''],
    ],
  ),
  _TarotCard(
    image: 'tarot_moon.png',
    name: 'The Moon',
    keyword: '불안 · 직관 · 숨겨진 진실',
    positionsByCategory: [
      ['뭔가 찜찜하고 안 보이는 게 있는 날이에요. 보이는 게 전부가 아니에요.', '', ''],
      ['상대 마음이 안 읽혀서 불안한 상태예요. 그 불안 틀리지 않았어요.', '', ''],
      ['불확실한 게 맞아요. 지금 안개 속에 있는 거예요.', '', ''],
    ],
  ),
  _TarotCard(
    image: 'tarot_hermit.png',
    name: 'The Hermit',
    keyword: '고독 · 성찰 · 나만의 시간',
    positionsByCategory: [
      ['혼자 있고 싶은 날이에요. 소음이 너무 많이 들어와 있어요.', '', ''],
      ['관계에서 잠깐 숨 고를 시간이 필요한 상태예요.', '', ''],
      ['모두의 말이 너무 많이 들어와 있어요. 혼자 생각할 시간이 필요해요.', '', ''],
    ],
  ),
  _TarotCard(
    image: 'tarot_strength.png',
    name: 'Strength',
    keyword: '내면의 힘 · 부드러운 용기 · 나를 믿어',
    positionsByCategory: [
      ['버겁게 느껴지는 게 있는 날이에요. 근데 당신 안에 이미 충분한 힘이 있어요.', '', ''],
      ['이 관계가 버겁게 느껴질 수 있어요. 근데 아직 포기하기 이른 단계예요.', '', ''],
      ['무서운 채로 서 있는 게 이미 용기예요. 두려운 게 맞아요.', '', ''],
    ],
  ),
  _TarotCard(
    image: 'tarot_high.png',
    name: 'The High Priestess',
    keyword: '직관 · 침묵 · 내면의 목소리',
    positionsByCategory: [
      ['뭔가 찜찜한 게 있는 날이에요. 그 느낌이 오늘의 핵심 신호예요.', '', ''],
      ['상대가 뭔가 말 못 하고 있어요. 숨기는 게 아니라 아직 정리가 안 된 거예요.', '', ''],
      ['지금 보이는 게 전부가 아니에요. 뭔가 중요한 게 숨어있어요.', '', ''],
    ],
  ),
  _TarotCard(
    image: 'tarot_tower.png',
    name: 'The Tower',
    keyword: '갑작스러운 변화 · 충격 · 재정비',
    positionsByCategory: [
      ['갑자기 예상치 못한 일이 생긴 날이에요. 흔들리는 게 당연해요.', '', ''],
      ['관계에서 갑작스러운 충격이 있었어요. 지금 많이 흔들리고 있는 상태예요.', '', ''],
      ['쌓아온 것들이 갑자기 흔들리는 상황이에요. 무너진 게 아니라 재정비 중이에요.', '', ''],
    ],
  ),
  _TarotCard(
    image: 'tarot_hanged.png',
    name: 'The Hanged Man',
    keyword: '정체 · 기다림 · 관점 전환',
    positionsByCategory: [
      ['앞으로도 뒤로도 못 가는 느낌이 드는 날이에요. 정체된 상태예요.', '', ''],
      ['진전도 없고 끝도 아닌 애매한 상태예요. 멈춰있는 느낌이 맞아요.', '', ''],
      ['지금 막혀있는 상태예요. 억지로 움직이려 해도 안 되는 시기예요.', '', ''],
    ],
  ),
];

const _position2Cards = [
  _TarotCard(
    image: 'tarot_magician.png',
    name: 'The Magician',
    keyword: '의지 · 집중 · 모든 것이 내 손 안에',
    positionsByCategory: [
      ['', '필요한 건 이미 다 있어요. 더 기다리지 말고 지금 써먹으세요.', ''],
      ['', '지금 당신 매력이 최고치예요. 먼저 움직여도 돼요.', ''],
      ['', '없다고 느끼는 게 착각이에요. 지금 그 능력 써야 해요.', ''],
    ],
  ),
  _TarotCard(
    image: 'tarot_emperor.png',
    name: 'The Emperor',
    keyword: '권위 · 통제 · 내가 왕이다',
    positionsByCategory: [
      ['', '눈치 보지 마세요. 오늘만큼은 당신이 기준이에요.', ''],
      ['', '끌려다니지 마세요. 선을 그으면 오히려 상대가 더 다가와요.', ''],
      ['', '왕은 망설이지 않아요. 지금 결단하세요.', ''],
    ],
  ),
  _TarotCard(
    image: 'tarot_chariot.png',
    name: 'The Chariot',
    keyword: '돌파 · 추진력 · 멈추지 마',
    positionsByCategory: [
      ['', '브레이크 밟지 마세요. 지금 멈추면 다시 올라오는 데 더 힘들어요.', ''],
      ['', '먼저 야옹하세요. 표현 안 하면 상대는 몰라요.', ''],
      ['', '그냥 통과하세요. 생각보다 쉽게 뚫려요.', ''],
    ],
  ),
  _TarotCard(
    image: 'tarot_lovers.png',
    name: 'The Lovers',
    keyword: '선택 · 연결 · 가슴이 시키는 대로',
    positionsByCategory: [
      ['', '머리 말고 심장한테 물어보세요. 오늘은 직감이 더 정확해요.', ''],
      ['', '심장이 먼저 알아요. 머리로 따지는 거 그만하고 느끼는 대로 가보세요.', ''],
      ['', '어떤 걸 생각할 때 가슴이 더 뛰는지 봐요. 그게 답이에요.', ''],
    ],
  ),
  _TarotCard(
    image: 'tarot_justice.png',
    name: 'Justice',
    keyword: '균형 · 냉정한 판단 · 공정함',
    positionsByCategory: [
      ['', '감정 빼고 냉정하게 봐야 할 때예요. 느낌보다 사실이 중요한 날이에요.', ''],
      ['', '좋은 감정에 휩쓸리지 마세요. 냉정하게 이 관계를 봐야 할 때예요.', ''],
      ['', '득실을 따져보세요. 감정 말고 사실 기반으로 판단해야 해요.', ''],
    ],
  ),
  _TarotCard(
    image: 'tarot_temperance.png',
    name: 'Temperance',
    keyword: '균형 · 조화 · 천천히',
    positionsByCategory: [
      ['', '서두르지 마세요. 천천히 균형 잡고 가는 게 오늘의 정답이에요.', ''],
      ['', '너무 밀지도 너무 당기지도 마세요. 균형이 이 관계를 살려요.', ''],
      ['', '한 번에 다 하려 하지 마세요. 조금씩 균형 잡으면서 가세요.', ''],
    ],
  ),
];

const _position3Cards = [
  _TarotCard(
    image: 'tarot_star.png',
    name: 'The Star',
    keyword: '희망 · 치유 · 다 잘 될 거야',
    positionsByCategory: [
      ['', '', '이 터널 끝이 보이기 시작해요. 오늘 하루 지나면 조금 더 가벼워져요.'],
      ['', '', '다시 설레는 날이 와요. 이 시간이 끝나면 더 좋은 감정이 기다려요.'],
      ['', '', '터널 끝이 보이기 시작해요. 조금만 더 가면 빛이 나와요.'],
    ],
  ),
  _TarotCard(
    image: 'tarot_sun.png',
    name: 'The Sun',
    keyword: '기쁨 · 활력 · 인생 최고의 날',
    positionsByCategory: [
      ['', '', '이 밝은 흐름이 이어져요. 오늘 이 순간 온전히 누리면 내일도 좋아요.'],
      ['', '', '앞으로도 밝아요. 이 관계 더 깊어지고 더 행복해져요.'],
      ['', '', '잘 풀려요. 생각보다 빠르게, 생각보다 좋게 마무리돼요.'],
    ],
  ),
  _TarotCard(
    image: 'tarot_empress.png',
    name: 'The Empress',
    keyword: '풍요 · 창조 · 넘치는 에너지',
    positionsByCategory: [
      ['', '', '좋은 것들이 자연스럽게 들어와요. 오늘 하루 기분 좋게 마무리돼요.'],
      ['', '', '자연스럽게 흘러가면 관계가 좋아져요. 이 흐름 그대로 가세요.'],
      ['', '', '흐름을 타면 생각보다 쉽게 풀려요. 이번엔 힘 안 들이고 돼요.'],
    ],
  ),
  _TarotCard(
    image: 'tarot_wheel.png',
    name: 'Wheel of Fortune',
    keyword: '운명의 전환 · 변화 · 흐름을 타',
    positionsByCategory: [
      ['', '', '지금 이 흐름 잡으면 오늘 하루가 크게 바뀌어요. 타이밍이 왔어요.'],
      ['', '', '변화를 잘 타면 관계가 한 단계 올라가요. 지금이 그 전환점이에요.'],
      ['', '', '흐름을 타면 생각보다 빠르게 풀려요. 이번 변화가 판을 바꿔요.'],
    ],
  ),
  _TarotCard(
    image: 'tarot_devil.png',
    name: 'The Devil',
    keyword: '집착 · 욕망 · 벗어나야 할 것',
    positionsByCategory: [
      ['', '', '뭔가를 놓아야 앞으로 갈 수 있어요. 붙잡고 있는 게 발목을 잡고 있어요.'],
      ['', '', '이 감정이나 사람에 대한 집착을 놓아야 해요. 그래야 진짜 관계가 시작돼요.'],
      ['', '', '지금 방식에 집착하면 안 돼요. 놓아야 다음 단계로 갈 수 있어요.'],
    ],
  ),
  _TarotCard(
    image: 'tarot_judgement.png',
    name: 'Judgement',
    keyword: '각성 · 재탄생 · 새로운 시작',
    positionsByCategory: [
      ['', '', '지금까지와 다른 새로운 국면이 시작돼요. 각성하는 순간이 와요.'],
      ['', '', '이 관계가 새로운 단계로 넘어가요. 더 깊어지거나 명확해지는 시점이에요.'],
      ['', '', '이번이 진짜 시작이에요. 지금까지는 준비였고, 이제 본게임이에요.'],
    ],
  ),
];
const _positionNames = ['지금 상황', '고양이의 조언', '앞으로의 흐름'];
const _positionEmojis = ['🔍', '🐾', '🌊'];
const _categoryPrompts = [
  '오늘의 하루를\n상상해보세요',
  '마음에 있는 사람을\n떠올리세요',
  '용기가 필요한\n그 일을 생각하세요',
];

class PawReadingScreen extends StatefulWidget {
  const PawReadingScreen({super.key});

  @override
  State<PawReadingScreen> createState() => _PawReadingScreenState();
}

class _PawReadingScreenState extends State<PawReadingScreen>
    with TickerProviderStateMixin {
  int _phase = 0;
  int _selectedCategory = 0;

  final List<_TarotCard> _drawnCards = [];
  final List<bool> _cardRevealed = [false, false, false];

  final List<AnimationController> _flipCtrls = [];
  final List<Animation<double>> _flipAnims = [];

  int? _zoomedCardIdx;
  late AnimationController _zoomCtrl;
  late Animation<double> _zoomAnim;

  late AnimationController _glitterCtrl;

  final List<int> _usedIndices = [];

  final ScrollController _categoryScrollCtrl = ScrollController();
  final ScrollController _cardAreaScrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();

    for (var i = 0; i < 3; i++) {
      final ctrl = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 800),
      );
      final anim = Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: ctrl, curve: Curves.easeInOut),
      );
      final idx = i;
      ctrl.addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          setState(() {
            _cardRevealed[idx] = true;
            _zoomedCardIdx = idx;
          });
          _zoomCtrl.forward(from: 0);
          Future.delayed(const Duration(seconds: 5), () {
            if (mounted && _zoomedCardIdx == idx) {
              _zoomCtrl.reverse().then((_) {
                if (mounted) setState(() => _zoomedCardIdx = null);
              });
            }
          });
        }
      });
      _flipCtrls.add(ctrl);
      _flipAnims.add(anim);
    }

    _zoomCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _zoomAnim = CurvedAnimation(parent: _zoomCtrl, curve: Curves.easeOutBack);

    _glitterCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    for (final c in _flipCtrls) {
      c.dispose();
    }
    _zoomCtrl.dispose();
    _glitterCtrl.dispose();
    _categoryScrollCtrl.dispose();
    _cardAreaScrollCtrl.dispose();
    super.dispose();
  }

  _TarotCard _drawCard() {
    final random = math.Random();
    if (_drawnCards.isEmpty) {
      // 1번 카드: position1 풀에서 뽑기
      final idx = random.nextInt(_position1Cards.length);
      _usedIndices.add(idx);
      return _position1Cards[idx];
    } else if (_drawnCards.length == 1) {
      // 2번 카드: position2 풀에서 뽑기
      int idx;
      do {
        idx = random.nextInt(_position2Cards.length);
      } while (_usedIndices.contains(idx + 100));
      _usedIndices.add(idx + 100);
      return _position2Cards[idx];
    } else {
      // 3번 카드: position3 풀에서 뽑기
      int idx;
      do {
        idx = random.nextInt(_position3Cards.length);
      } while (_usedIndices.contains(idx + 200));
      _usedIndices.add(idx + 200);
      return _position3Cards[idx];
    }
  }

  void _onPawTouch() {
    if (_phase == 2) {
      final card = _drawCard();
      setState(() {
        _drawnCards.add(card);
        _phase = 3;
      });
      Future.delayed(
          const Duration(milliseconds: 400), () => _flipCtrls[0].forward());
    } else if (_phase == 4) {
      final card = _drawCard();
      setState(() {
        _drawnCards.add(card);
        _phase = 5;
      });
      Future.delayed(
          const Duration(milliseconds: 400), () => _flipCtrls[1].forward());
    } else if (_phase == 6) {
      final card = _drawCard();
      setState(() {
        _drawnCards.add(card);
        _phase = 7;
      });
      Future.delayed(
          const Duration(milliseconds: 400), () => _flipCtrls[2].forward());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A1A),
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (_phase == 0) _buildCategorySelect(),
          if (_phase == 1) _buildPrompt(),
          if (_phase >= 3) _buildCardArea(),
          if (_phase == 2 || _phase == 4 || _phase == 6) _buildPawPhase(),
          if (_zoomedCardIdx != null) _buildZoomOverlay(_zoomedCardIdx!),
          SafeArea(
            child: Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: GestureDetector(
                  onTap: () => Navigator.of(context).popUntil((r) => r.isFirst),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0D1F3C),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: const Color(0xFFC9A84C),
                        width: 1.5,
                      ),
                    ),
                    child: const Icon(Icons.close,
                        color: Color(0xFFC9A84C), size: 24),
                  ),
                ),
              ),
            ),
          ),
          IgnorePointer(
            child: AnimatedBuilder(
              animation: _glitterCtrl,
              builder: (_, __) => CustomPaint(
                painter: _GlitterPainter(_glitterCtrl.value),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildZoomOverlay(int idx) {
    final card = _drawnCards[idx];
    final size = MediaQuery.sizeOf(context);
    // 텍스트(이름·키워드·안내문) 영역 ~140px 빼고 카드 영역 결정
    final availH = size.height - 140;
    final maxW = size.width * 0.72;
    final cardH = availH < maxW * 1.6 ? availH : maxW * 1.6;
    final cardW = cardH / 1.6;

    return GestureDetector(
      onTap: () {
        _zoomCtrl.reverse().then((_) {
          if (mounted) setState(() => _zoomedCardIdx = null);
        });
      },
      child: Container(
        color: const Color(0xFF0A0A1A).withValues(alpha: 0.9),
        child: Center(
          child: AnimatedBuilder(
            animation: _zoomAnim,
            builder: (_, child) => Transform.scale(
              scale: _zoomAnim.value,
              child: child,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: cardW,
                  height: cardH,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFC9A84C).withValues(alpha: 0.5),
                        blurRadius: 30,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.asset(
                      'assets/images/${card.image}',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  card.name,
                  style: const TextStyle(
                    color: Color(0xFFC9A84C),
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  card.keyword,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  '탭하면 계속',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.35),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategorySelect() {
    final categories = [
      {'emoji': '🌟', 'label': '오늘의 운세'},
      {'emoji': '💕', 'label': '연애운'},
      {'emoji': '⚡', 'label': '도전/결단'},
    ];

    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final btnWidth = math.min(360.0, constraints.maxWidth - 48);
          return Stack(
            children: [
              SingleChildScrollView(
                controller: _categoryScrollCtrl,
                padding: const EdgeInsets.fromLTRB(24, 24, 32, 80),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(height: constraints.maxHeight * 0.05),
                      const Text('🔮', style: TextStyle(fontSize: 56)),
                      const SizedBox(height: 16),
                      const Text(
                        'Paw Reading',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFC9A84C),
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '고양이가 집사의 운명을 점쳐드려요',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white.withValues(alpha: 0.6),
                        ),
                      ),
                      const SizedBox(height: 40),
                      ...categories.asMap().entries.map((e) {
                        final selected = _selectedCategory == e.key;
                        return GestureDetector(
                          onTap: () =>
                              setState(() => _selectedCategory = e.key),
                          child: Container(
                            width: btnWidth,
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.symmetric(
                              vertical: 16,
                              horizontal: 20,
                            ),
                            decoration: BoxDecoration(
                              color: selected
                                  ? const Color(0xFFC9A84C)
                                      .withValues(alpha: 0.2)
                                  : Colors.white.withValues(alpha: 0.05),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: selected
                                    ? const Color(0xFFC9A84C)
                                    : Colors.white.withValues(alpha: 0.15),
                              ),
                            ),
                            child: Row(
                              children: [
                                Text(e.value['emoji']!,
                                    style: const TextStyle(fontSize: 24)),
                                const SizedBox(width: 14),
                                Text(
                                  e.value['label']!,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: selected
                                        ? const Color(0xFFC9A84C)
                                        : Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                      const SizedBox(height: 32),
                      SizedBox(
                        width: btnWidth,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFC9A84C),
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: () => setState(() => _phase = 1),
                          child: const Text(
                            '고양이에게 맡기기',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // 오른쪽 고정 스크롤바
              Positioned(
                top: 0,
                right: 0,
                bottom: 0,
                width: 16,
                child: AnimatedBuilder(
                  animation: _categoryScrollCtrl,
                  builder: (context, _) {
                    try {
                      if (!_categoryScrollCtrl.hasClients ||
                          _categoryScrollCtrl.positions.isEmpty) {
                        return const SizedBox.shrink();
                      }
                      final pos = _categoryScrollCtrl.position;
                      final maxScroll = pos.maxScrollExtent;
                      if (maxScroll <= 0) return const SizedBox.shrink();
                      final viewH = pos.viewportDimension;
                      final thumbH = (viewH / (viewH + maxScroll) * viewH)
                          .clamp(40.0, viewH);
                      final thumbTop =
                          (pos.pixels / maxScroll) * (viewH - thumbH);
                      return Stack(children: [
                        Positioned(
                          top: thumbTop,
                          right: 4,
                          width: 4,
                          height: thumbH,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.4),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                      ]);
                    } catch (_) {
                      return const SizedBox.shrink();
                    }
                  },
                ),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: const AdBanner(),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPrompt() {
    return GestureDetector(
      onTap: () => setState(() => _phase = 2),
      child: Container(
        color: const Color(0xFF0A0A1A).withValues(alpha: 0.9),
        child: Padding(
          padding: const EdgeInsets.only(bottom: 80),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(40),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _categoryPrompts[_selectedCategory],
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      height: 1.6,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 48),
                  Text(
                    '화면을 터치해서 시작하세요',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withValues(alpha: 0.4),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPawPhase() {
    final cardNum = _phase == 2
        ? 1
        : _phase == 4
            ? 2
            : 3;
    final posName = _positionNames[cardNum - 1];

    return GestureDetector(
      onTapDown: (_) => _onPawTouch(),
      child: Container(
        color: const Color(0xFF0A0A1A).withValues(alpha: 0.9),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('$cardNum번 카드',
                  style: TextStyle(
                      fontSize: 16,
                      color: Colors.white.withValues(alpha: 0.5),
                      letterSpacing: 2)),
              const SizedBox(height: 12),
              Text(posName,
                  style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 1)),
              const SizedBox(height: 40),
              const Text('🐾', style: TextStyle(fontSize: 64)),
              const SizedBox(height: 16),
              Text('꾹 눌러주세요',
                  style: TextStyle(
                      fontSize: 16,
                      color: Colors.white.withValues(alpha: 0.6))),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCardArea() {
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Column(
            children: [
              Expanded(
                child: Stack(
                  children: [
                    SingleChildScrollView(
                      controller: _cardAreaScrollCtrl,
                      padding: const EdgeInsets.fromLTRB(20, 20, 32, 24),
                      child: Column(
                        children: [
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: List.generate(_drawnCards.length, (i) {
                              return Expanded(child: _buildCardItem(i));
                            }),
                          ),
                          for (var i = 0; i < _drawnCards.length; i++)
                            if (_cardRevealed[i]) ...[
                              const SizedBox(height: 20),
                              _buildReadingBox(i),
                            ],
                          if (_phase == 3 && _cardRevealed[0]) ...[
                            const SizedBox(height: 32),
                            _buildNextPawButton(2),
                          ],
                          if (_phase == 5 && _cardRevealed[1]) ...[
                            const SizedBox(height: 32),
                            _buildNextPawButton(3),
                          ],
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                    // 오른쪽 고정 스크롤바
                    Positioned(
                      top: 0,
                      right: 0,
                      bottom: 0,
                      width: 16,
                      child: AnimatedBuilder(
                        animation: _cardAreaScrollCtrl,
                        builder: (context, _) {
                          try {
                            if (!_cardAreaScrollCtrl.hasClients ||
                                _cardAreaScrollCtrl.positions.isEmpty) {
                              return const SizedBox.shrink();
                            }
                            final pos = _cardAreaScrollCtrl.position;
                            final maxScroll = pos.maxScrollExtent;
                            if (maxScroll <= 0) return const SizedBox.shrink();
                            final viewH = pos.viewportDimension;
                            final thumbH =
                                (viewH / (viewH + maxScroll) * viewH * 0.5)
                                    .clamp(30.0, viewH * 0.4);
                            final thumbTop =
                                (pos.pixels / maxScroll) * (viewH - thumbH);
                            return Stack(children: [
                              Positioned(
                                top: thumbTop,
                                right: 4,
                                width: 4,
                                height: thumbH,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.4),
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                              ),
                            ]);
                          } catch (_) {
                            return const SizedBox.shrink();
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const AdBanner(),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCardItem(int idx) {
    final card = _drawnCards[idx];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        children: [
          Text(_positionEmojis[idx], style: const TextStyle(fontSize: 16)),
          const SizedBox(height: 4),
          Text(_positionNames[idx],
              style: const TextStyle(
                  fontSize: 10, color: Color(0xFFC9A84C), letterSpacing: 1)),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () {
              if (_cardRevealed[idx]) {
                setState(() => _zoomedCardIdx = idx);
                _zoomCtrl.forward(from: 0);
              }
            },
            child: AnimatedBuilder(
              animation: _flipAnims[idx],
              builder: (_, __) {
                final t = _flipAnims[idx].value;
                final showFront = t > 0.5;
                return Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.001)
                    ..rotateY(t * math.pi),
                  child: SizedBox(
                    height: 120,
                    child: AspectRatio(
                      aspectRatio: 75 / 120,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFC9A84C)
                                    .withValues(alpha: 0.3),
                                blurRadius: 12,
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: showFront
                                ? Transform(
                                    alignment: Alignment.center,
                                    transform: Matrix4.identity()
                                      ..rotateY(math.pi),
                                    child: Image.asset(
                                      'assets/images/${card.image}',
                                      width: 75,
                                      height: 120,
                                      fit: BoxFit.cover,
                                    ),
                                  )
                                : Container(
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF0D1F3C),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                          color: const Color(0xFFC9A84C),
                                          width: 1.5),
                                    ),
                                    child: const Center(
                                      child: Text('🐾',
                                          style: TextStyle(fontSize: 28)),
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReadingBox(int idx) {
    final card = _drawnCards[idx];
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFF0D1F3C),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
                color: const Color(0xFFC9A84C).withValues(alpha: 0.4)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(_positionEmojis[idx],
                      style: const TextStyle(fontSize: 16)),
                  const SizedBox(width: 8),
                  Text(_positionNames[idx],
                      style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFFC9A84C),
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1)),
                  const Spacer(),
                  Text(card.name,
                      style: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withValues(alpha: 0.4))),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                card.positionsByCategory[_selectedCategory][idx].isNotEmpty
                    ? card.positionsByCategory[_selectedCategory][idx]
                    : card.positionsByCategory[_selectedCategory].firstWhere(
                        (s) => s.isNotEmpty,
                        orElse: () => '',
                      ),
                style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withValues(alpha: 0.85),
                    height: 1.7),
              ),
              const SizedBox(height: 8),
              Text(card.keyword,
                  style: TextStyle(
                      fontSize: 11,
                      color: Colors.white.withValues(alpha: 0.35))),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNextPawButton(int nextCard) {
    final posName = _positionNames[nextCard - 1];
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => setState(() => _phase = nextCard == 2 ? 4 : 6),
            borderRadius: BorderRadius.circular(14),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: const Color(0xFFC9A84C).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                    color: const Color(0xFFC9A84C).withValues(alpha: 0.5)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('🐾', style: TextStyle(fontSize: 20)),
                  const SizedBox(width: 10),
                  Text(
                    '$nextCard번 카드 · $posName',
                    style: const TextStyle(
                      color: Color(0xFFC9A84C),
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GlitterPainter extends CustomPainter {
  final double t;
  _GlitterPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = math.Random(42);
    final paint = Paint();

    for (var i = 0; i < 80; i++) {
      final x = rnd.nextDouble() * size.width;
      final y = rnd.nextDouble() * size.height;
      final r = rnd.nextDouble() * 1.8 + 0.5;
      final flicker = (math.sin(t * math.pi * 2 + i * 0.7) + 1) / 2;
      paint.color = Colors.white.withValues(alpha: 0.3 + flicker * 0.7);
      canvas.drawCircle(Offset(x, y), r, paint);
    }

    final rnd2 = math.Random(77);
    for (var i = 0; i < 30; i++) {
      final x = rnd2.nextDouble() * size.width;
      final y = rnd2.nextDouble() * size.height;
      final r = rnd2.nextDouble() * 2.5 + 0.8;
      final flicker = (math.sin(t * math.pi * 2 + i * 1.3) + 1) / 2;
      paint.color =
          const Color(0xFFC9A84C).withValues(alpha: 0.3 + flicker * 0.7);
      canvas.drawCircle(Offset(x, y), r, paint);
    }

    final rnd3 = math.Random(55);
    for (var i = 0; i < 15; i++) {
      final x = rnd3.nextDouble() * size.width;
      final y = rnd3.nextDouble() * size.height;
      final flicker = (math.sin(t * math.pi * 2 * 1.5 + i * 2.1) + 1) / 2;
      if (flicker > 0.4) {
        final s = flicker * 12;
        paint.color = const Color(0xFFC9A84C).withValues(alpha: flicker);
        paint.strokeWidth = 1.5;
        paint.style = PaintingStyle.stroke;
        canvas.drawLine(Offset(x - s, y), Offset(x + s, y), paint);
        canvas.drawLine(Offset(x, y - s), Offset(x, y + s), paint);
        paint.style = PaintingStyle.fill;
      }
    }
  }

  @override
  bool shouldRepaint(_GlitterPainter old) => old.t != t;
}
