import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../screens/game_screen.dart';

final _rnd = math.Random();

class QuickSettingSheet extends StatefulWidget {
  const QuickSettingSheet({super.key});

  @override
  State<QuickSettingSheet> createState() => _QuickSettingSheetState();
}

class _QuickSettingSheetState extends State<QuickSettingSheet> {
  String _preyGroup = 'random';
  int _speedIndex = 1;
  int _timeIndex = 1;
  bool _vibration = false;
  bool _autoPhoto = false;
  bool _catVision = false;

  final ScrollController _scrollCtrl = ScrollController();

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomPad = MediaQuery.of(context).padding.bottom + 16;

    return Stack(
      children: [
        // 스크롤 콘텐츠
        SingleChildScrollView(
          controller: _scrollCtrl,
          padding: EdgeInsets.only(
            left: 24,
            right: 32, // 오른쪽 스크롤바 공간 확보
            top: 24,
            bottom: bottomPad,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Quick Settings',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 20),
              const Text('Prey',
                  style: TextStyle(color: Colors.white60, fontSize: 13)),
              const SizedBox(height: 8),
              SizedBox(
                height: 72,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    {'key': 'random', 'emoji': '🎲', 'label': '랜덤'},
                    {'key': 'rat', 'emoji': '🐭', 'label': '쥐'},
                    {'key': 'butterfly', 'emoji': '🦋', 'label': '나비'},
                    {'key': 'lizard', 'emoji': '🦎', 'label': '도마뱀'},
                    {'key': 'laser', 'emoji': '🔴', 'label': '레이저'},
                  ].map((item) {
                    final isSelected = _preyGroup == item['key'];
                    return GestureDetector(
                      onTap: () =>
                          setState(() => _preyGroup = item['key'] as String),
                      child: Container(
                        margin: const EdgeInsets.only(right: 10),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFFC9A84C)
                              : Colors.white12,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xFFC9A84C)
                                : Colors.white24,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              item['emoji'] as String,
                              style: TextStyle(
                                fontSize: item['key'] == 'laser' ? 18 : 24,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(item['label'] as String,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color:
                                      isSelected ? Colors.black : Colors.white,
                                )),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Speed',
                  style: TextStyle(color: Colors.white60, fontSize: 13)),
              const SizedBox(height: 8),
              SegmentRow(
                items: const ['천천히', '보통', '광속'],
                selected: _speedIndex,
                onSelect: (i) => setState(() => _speedIndex = i),
              ),
              const SizedBox(height: 16),
              const Text('Time',
                  style: TextStyle(color: Colors.white60, fontSize: 13)),
              const SizedBox(height: 8),
              SegmentRow(
                items: const ['1분', '6분', '무제한'],
                selected: _timeIndex,
                onSelect: (i) => setState(() => _timeIndex = i),
              ),
              const SizedBox(height: 16),
              ToggleRow(
                label: '진동',
                value: _vibration,
                onChanged: (v) => setState(() => _vibration = v),
                helpText: '터치할 때마다 진동이 울려요. 고양이 반응이 더 신나져요.',
              ),
              ToggleRow(
                label: '인생샷 자동촬영',
                value: _autoPhoto,
                helpText: '게임 시작 10초 후 자동으로 사진을 찍어요. My Catcha에서 확인할 수 있어요.',
                onChanged: (v) {
                  unawaited(() async {
                    if (v) {
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (_) => AlertDialog(
                          backgroundColor: const Color(0xFF0D1F3C),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                          title: const Text('📸 카메라 권한 필요',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold)),
                          content: const Text('고양이 사진을 찍으려면 카메라 권한이 필요해요.',
                              style: TextStyle(
                                  color: Colors.white70, fontSize: 14)),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: const Text('취소',
                                  style: TextStyle(color: Colors.white54)),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(context, true),
                              child: const Text('허용하기',
                                  style: TextStyle(color: Color(0xFFC9A84C))),
                            ),
                          ],
                        ),
                      );
                      if (confirmed != true) return;
                      final status = await Permission.camera.request();
                      if (status.isGranted) {
                        setState(() => _autoPhoto = true);
                      } else {
                        setState(() => _autoPhoto = false);
                      }
                    } else {
                      setState(() => _autoPhoto = false);
                    }
                  }());
                },
              ),
              ToggleRow(
                label: '고양이 시점 ON',
                value: _catVision,
                onChanged: (v) => setState(() => _catVision = v),
                helpText: '화면이 어두워지고 먹잇감이 더 빠르게 움직여요. 고양이 눈으로 세상을 체험해보세요.',
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFC9A84C),
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => GameScreen(
                          speedIndex: _speedIndex,
                          timeIndex: _timeIndex,
                          catVision: _catVision,
                          vibration: _vibration,
                          autoPhoto: _autoPhoto,
                          preyGroup: _preyGroup == 'random'
                              ? [
                                  'rat',
                                  'butterfly',
                                  'lizard',
                                  'laser',
                                  'rat',
                                  'butterfly',
                                  'lizard',
                                ][_rnd.nextInt(7)]
                              : _preyGroup,
                        ),
                      ),
                    );
                  },
                  child: const Text(
                    '시작하기',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),

        // 오른쪽 끝에 고정된 스크롤바
        Positioned(
          top: 0,
          right: 0,
          bottom: 0,
          width: 16,
          child: AnimatedBuilder(
            animation: _scrollCtrl,
            builder: (context, _) {
              try {
                if (!_scrollCtrl.hasClients || _scrollCtrl.positions.isEmpty) {
                  return const SizedBox.shrink();
                }
                final pos = _scrollCtrl.position;
                final maxScroll = pos.maxScrollExtent;
                if (maxScroll <= 0) return const SizedBox.shrink();

                final viewHeight = pos.viewportDimension;
                final thumbHeight =
                    (viewHeight / (viewHeight + maxScroll) * viewHeight)
                        .clamp(40.0, viewHeight);
                final thumbTop =
                    (pos.pixels / maxScroll) * (viewHeight - thumbHeight);

                return Stack(
                  children: [
                    Positioned(
                      top: thumbTop,
                      right: 4,
                      width: 4,
                      height: thumbHeight,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ],
                );
              } catch (_) {
                return const SizedBox.shrink();
              }
            },
          ),
        ),
      ],
    );
  }
}

class SegmentRow extends StatelessWidget {
  final List<String> items;
  final int selected;
  final void Function(int) onSelect;

  const SegmentRow({
    super.key,
    required this.items,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: items.asMap().entries.map((e) {
        final isSelected = selected == e.key;
        return Expanded(
          child: GestureDetector(
            onTap: () => onSelect(e.key),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFC9A84C) : Colors.white12,
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: Text(
                e.value,
                style: TextStyle(
                  color: isSelected ? Colors.black : Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class ToggleRow extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  final String? helpText;

  const ToggleRow({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.helpText,
  });

  void _showHelp(BuildContext context) {
    if (helpText == null) return;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF0D1F3C),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          label,
          style: const TextStyle(
            color: Color(0xFFC9A84C),
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          helpText!,
          style:
              const TextStyle(color: Colors.white70, fontSize: 14, height: 1.6),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('확인', style: TextStyle(color: Color(0xFFC9A84C))),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ),
          if (helpText != null)
            GestureDetector(
              onTap: () => _showHelp(context),
              child: const Padding(
                padding: EdgeInsets.only(right: 8),
                child: Icon(
                  Icons.help_outline,
                  color: Colors.white38,
                  size: 18,
                ),
              ),
            ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: const Color(0xFFC9A84C),
          ),
        ],
      ),
    );
  }
}
