import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/game_state.dart';
import '../theme/app_theme.dart';

class FocusScreen extends StatefulWidget {
  const FocusScreen({super.key});

  @override
  State<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends State<FocusScreen> {
  Timer? _timer;
  int _selectedMinutes = 25;
  int _remainingSeconds = 25 * 60;
  bool _running = false;

  void _selectDuration(int minutes) {
    if (_running) return;
    setState(() {
      _selectedMinutes = minutes;
      _remainingSeconds = minutes * 60;
    });
  }

  void _start() {
    if (_running || _remainingSeconds <= 0) return;
    setState(() => _running = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds <= 1) {
        timer.cancel();
        setState(() {
          _remainingSeconds = 0;
          _running = false;
        });
        _finishSession();
      } else {
        setState(() => _remainingSeconds--);
      }
    });
  }

  void _pause() {
    _timer?.cancel();
    setState(() => _running = false);
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _running = false;
      _remainingSeconds = _selectedMinutes * 60;
    });
  }

  Future<void> _finishSession() async {
    await context.read<GameState>().rewardFocusSession(_selectedMinutes);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('جلسة رائعة! +${(_selectedMinutes / 2).round()} XP وعملات إضافية 🎉'),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _timeText {
    final minutes = _remainingSeconds ~/ 60;
    final seconds = _remainingSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final progress = 1 -
        (_remainingSeconds / (_selectedMinutes * 60)).clamp(0.0, 1.0).toDouble();

    return Scaffold(
      appBar: AppBar(
        title: const Text('منطقة التركيز', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(22, 12, 22, 30),
        children: [
          const Text('ادخل وضع المحارب 🛡️',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
          const SizedBox(height: 7),
          const Text('جلسة واحدة بتركيز كامل تصنع فرقًا كبيرًا.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white54, fontSize: 12)),
          const SizedBox(height: 25),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _DurationChip(label: '25 دقيقة', selected: _selectedMinutes == 25,
                  onTap: () => _selectDuration(25)),
              const SizedBox(width: 8),
              _DurationChip(label: '50 دقيقة', selected: _selectedMinutes == 50,
                  onTap: () => _selectDuration(50)),
              const SizedBox(width: 8),
              _DurationChip(label: '5 دقائق', selected: _selectedMinutes == 5,
                  onTap: () => _selectDuration(5)),
            ],
          ),
          const SizedBox(height: 30),
          Center(
            child: SizedBox(
              width: 260,
              height: 260,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox.expand(
                    child: CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 10,
                      strokeCap: StrokeCap.round,
                      backgroundColor: Colors.white10,
                      color: AppTheme.secondary,
                    ),
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(_running ? Icons.self_improvement_rounded : Icons.hourglass_empty_rounded,
                          color: AppTheme.primary, size: 34),
                      const SizedBox(height: 10),
                      Text(_timeText,
                          style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w900, letterSpacing: 2)),
                      const SizedBox(height: 5),
                      Text(
                        _running ? 'أنت في قمة تركيزك' :
                          _remainingSeconds == 0 ? 'اكتملت الجلسة' : 'استعد للانطلاق',
                        style: const TextStyle(color: Colors.white54, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 28),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _running ? _pause : _start,
                  icon: Icon(_running ? Icons.pause_rounded : Icons.play_arrow_rounded),
                  label: Text(_running ? 'إيقاف مؤقت' : 'ابدأ التركيز'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(54),
                    backgroundColor: AppTheme.primary,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              IconButton.filledTonal(
                onPressed: _reset,
                icon: const Icon(Icons.refresh_rounded),
                style: IconButton.styleFrom(minimumSize: const Size(54, 54)),
                tooltip: 'إعادة ضبط',
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(18)),
            child: const Row(
              children: [
                Icon(Icons.card_giftcard_rounded, color: AppTheme.gold, size: 25),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'كل جلسة مكتملة تمنحك نقاط خبرة وعملات. لا تغادر المعركة قبل النهاية!',
                    style: TextStyle(color: Colors.white70, height: 1.5),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DurationChip extends StatelessWidget {
  const _DurationChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        selectedColor: AppTheme.primary.withOpacity(.28),
        backgroundColor: AppTheme.surface,
        labelStyle: TextStyle(
          color: selected ? Colors.white : Colors.white60,
          fontWeight: FontWeight.bold,
          fontSize: 11,
        ),
        side: BorderSide(color: selected ? AppTheme.primary : Colors.transparent),
      );
}
