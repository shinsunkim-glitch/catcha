import 'dart:io';

import 'package:flutter/material.dart';
import 'package:gal/gal.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/ad_helper.dart';
import '../widgets/ad_banner.dart';

class MyCatchaScreen extends StatefulWidget {
  const MyCatchaScreen({super.key});

  @override
  State<MyCatchaScreen> createState() => _MyCatchaScreenState();
}

class _MyCatchaScreenState extends State<MyCatchaScreen> {
  List<String> _photoPaths = [];
  bool _loading = true;
  int? _selectedIdx;

  RewardedAd? _rewardedAd;

  @override
  void initState() {
    super.initState();
    _loadPhotos();
    _loadRewardedAd();
  }

  @override
  void dispose() {
    _rewardedAd?.dispose();
    super.dispose();
  }

  Future<void> _loadPhotos() async {
    final prefs = await SharedPreferences.getInstance();
    final paths = prefs.getStringList('catcha_photos') ?? [];
    // 파일이 실제로 존재하는 것만 필터링
    final existing = paths.where((p) => File(p).existsSync()).toList();
    if (mounted) {
      setState(() {
        _photoPaths = existing.reversed.toList(); // 최신순
        _loading = false;
      });
    }
  }

  Future<void> _deletePhoto(int idx) async {
    final path = _photoPaths[idx];
    final prefs = await SharedPreferences.getInstance();
    final paths = prefs.getStringList('catcha_photos') ?? [];
    paths.remove(path);
    await prefs.setStringList('catcha_photos', paths);
    try {
      await File(path).delete();
    } catch (_) {}
    if (mounted) {
      setState(() {
        _photoPaths.removeAt(idx);
        _selectedIdx = null;
      });
    }
  }

  void _loadRewardedAd() {
    RewardedAd.load(
      adUnitId: AdHelper.rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) => _rewardedAd = ad,
        onAdFailedToLoad: (error) => _rewardedAd = null,
      ),
    );
  }

  void _saveToGallery(String path) {
    if (_rewardedAd != null) {
      _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) {
          ad.dispose();
          _rewardedAd = null;
          _loadRewardedAd();
        },
        onAdFailedToShowFullScreenContent: (ad, error) {
          ad.dispose();
          _rewardedAd = null;
          _loadRewardedAd();
        },
      );
      _rewardedAd!.show(
        onUserEarnedReward: (_, reward) async {
          await Gal.putImage(path);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('갤러리에 저장됐어요! 🐾')),
            );
          }
        },
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('광고를 불러오는 중이에요. 잠시 후 다시 시도해주세요.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomPad = MediaQuery.of(context).padding.bottom + 16;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A1A),
      body: Stack(
        fit: StackFit.expand,
        children: [
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () =>
                            Navigator.of(context).popUntil((r) => r.isFirst),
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
                      const SizedBox(width: 8),
                      const Text(
                        '📸 My Catcha',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFC9A84C),
                          letterSpacing: 1,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${_photoPaths.length}장',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white.withValues(alpha: 0.4),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: _loading
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFFC9A84C),
                          ),
                        )
                      : _photoPaths.isEmpty
                          ? Center(
                              child: Padding(
                                padding: EdgeInsets.only(bottom: bottomPad),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Text('🐾',
                                        style: TextStyle(fontSize: 64)),
                                    const SizedBox(height: 20),
                                    const Text(
                                      '앨범이 텅 비었어요',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      '자동촬영을 켜고 사냥하면\n여기에 사진이 쌓여요',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 14,
                                        color:
                                            Colors.white.withValues(alpha: 0.4),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : Padding(
                              padding:
                                  EdgeInsets.fromLTRB(12, 0, 12, bottomPad),
                              child: GridView.builder(
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 3,
                                  crossAxisSpacing: 4,
                                  mainAxisSpacing: 4,
                                ),
                                itemCount: _photoPaths.length,
                                itemBuilder: (context, i) {
                                  return GestureDetector(
                                    onTap: () =>
                                        setState(() => _selectedIdx = i),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(4),
                                      child: Image.file(
                                        File(_photoPaths[i]),
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                ),
                const AdBanner(),
                const SizedBox(height: 8),
              ],
            ),
          ),

          // 사진 크게 보기
          if (_selectedIdx != null)
            GestureDetector(
              onTap: () => setState(() => _selectedIdx = null),
              child: Container(
                color: Colors.black.withValues(alpha: 0.92),
                child: Center(
                  child: Stack(
                    children: [
                      InteractiveViewer(
                        child: Image.file(
                          File(_photoPaths[_selectedIdx!]),
                          fit: BoxFit.contain,
                        ),
                      ),
                      Positioned(
                        top: 20,
                        right: 20,
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedIdx = null),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Icon(Icons.close,
                                color: Colors.white, size: 20),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 20,
                        left: 20,
                        child: GestureDetector(
                          onTap: () => showDialog(
                            context: context,
                            builder: (_) => AlertDialog(
                              backgroundColor: const Color(0xFF0D1F3C),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16)),
                              title: const Text('사진 삭제',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold)),
                              content: const Text('이 사진을 삭제할까요?',
                                  style: TextStyle(
                                      color: Colors.white70, fontSize: 14)),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('취소',
                                      style: TextStyle(color: Colors.white54)),
                                ),
                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(context);
                                    _deletePhoto(_selectedIdx!);
                                  },
                                  child: const Text('삭제',
                                      style:
                                          TextStyle(color: Colors.redAccent)),
                                ),
                              ],
                            ),
                          ),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Icon(Icons.delete_outline,
                                color: Colors.redAccent, size: 20),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 40,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: GestureDetector(
                            onTap: () =>
                                _saveToGallery(_photoPaths[_selectedIdx!]),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 28, vertical: 14),
                              decoration: BoxDecoration(
                                color: const Color(0xFFC9A84C),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.download,
                                      color: Colors.black, size: 20),
                                  SizedBox(width: 8),
                                  Text(
                                    '광고 보고 저장하기',
                                    style: TextStyle(
                                      color: Colors.black,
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
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// 앱 전체에서 사진 경로 저장할 때 사용하는 유틸 함수
Future<void> saveCatchaPhoto(String path) async {
  const maxPhotos = 10;
  final prefs = await SharedPreferences.getInstance();
  final paths = prefs.getStringList('catcha_photos') ?? [];
  paths.add(path);
  // 10장 초과하면 가장 오래된 것부터 제거
  while (paths.length > maxPhotos) {
    paths.removeAt(0);
  }
  await prefs.setStringList('catcha_photos', paths);
}
