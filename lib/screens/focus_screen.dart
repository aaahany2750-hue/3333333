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

class _FocusScreenState extends State<FocusScreen> with WidgetsBindingObserver {
  Timer? _ticker;
  int _selectedMinutes = 25;
  int _remainingSeconds = 25 * 60;
  bool _running = false;
  DateTime? _startedAt;
  DateTime? _endAt;
  String _subject = 'عام';
  final _subjects = const ['عام', 'الرياضيات', 'الفيزياء', 'الكيمياء', 'الأحياء', 'اللغة العربية', 'اللغة الإنجليزية'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _running && _endAt != null) {
      _syncClock();
    }
  }

  void _selectDuration(int minutes) {
    if (_running) return;
    setState(() {
      _selectedMinutes = minutes;
      _remainingSeconds = minutes * 60;
    });
  }

  void _start() {
    if (_running || _remainingSeconds <= 0) return;
    _startedAt ??= DateTime.now();
    _endAt = DateTime.now().add(Duration(seconds: _remainingSeconds));
    setState(() => _running = true);
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _syncClock());
  }

  void _syncClock() {
    if (_endAt == null || !mounted) return;
    final remaining = _endAt!.difference(DateTime.now()).inSeconds;
    if (remaining <= 0) {
      _ticker?.cancel();
      setState(() {
        _remainingSeconds = 0;
        _running = false;
      });
      _finishSession();
    } else {
      setState(() => _remainingSeconds = remaining);
    }
  }

  void _pause() {
    _syncClock();
    if (_remainingSeconds <= 0) return;
    _ticker?.cancel();
    setState(() {
      _running = false;
      _endAt = null;
    });
  }

  void _reset() {
    _ticker?.cancel();
    setState(() {
      _running = false;
      _remainingSeconds = _selectedMinutes * 60;
      _startedAt = null;
      _endAt = null;
    });
  }

  Future<void> _finishSession() async {
    final started = _startedAt;
    if (started == null || !mounted) return;
    final earned = await context.read<GameState>().rewardFocusSession(
      sessionId: started.microsecondsSinceEpoch.toString(),
      startedAt: started,
      minutes: _selectedMinutes,
      subject: _subject,
    );
    if (!mounted) return;
    _startedAt = null;
    _endAt = null;
    if (earned == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('أحسنت! +${earned.xpAwarded} XP و${earned.coinsAwarded} عملة')),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.cancel();
    super.dispose();
  }

  String get _timeText =>
      '${(_remainingSeconds ~/ 60).toString().padLeft(2, '0')}:${(_remainingSeconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final progress = 1 -
        (_remainingSeconds / (_selectedMinutes * 60)).clamp(0.0, 1.0).toDouble();
    return Scaffold(
      appBar: AppBar(
        title: const Text('منطقة التركيز', style: TextStyle(fontWeight: FontWeight.w900)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
        children: [
          const Text('ادخل وضع المحارب 🛡️', textAlign: TextAlign.center, style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
          const SizedBox(height: 7),
          const Text('خطوة هادئة بتركيز أفضل من اندفاع بلا خطة.', textAlign: TextAlign.center, style: TextStyle(color: AppTheme.muted, fontSize: 12)),
          const SizedBox(height: 20),
          DropdownButtonFormField<String>(
            initialValue: _subject,
            decoration: const InputDecoration(labelText: 'المادة المرتبطة بالجلسة', prefixIcon: Icon(Icons.menu_book_rounded)),
            items: _subjects.map((subject) => DropdownMenuItem(value: subject, child: Text(subject))).toList(),
            onChanged: _running ? null : (value) => setState(() => _subject = value ?? 'عام'),
          ),
          const SizedBox(height: 16),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            _DurationChip(label: '25 دقيقة', selected: _selectedMinutes == 25, onTap: () => _selectDuration(25)),
            const SizedBox(width: 8),
            _DurationChip(label: '50 دقيقة', selected: _selectedMinutes == 50, onTap: () => _selectDuration(50)),
            const SizedBox(width: 8),
            _DurationChip(label: '5 دقائق', selected: _selectedMinutes == 5, onTap: () => _selectDuration(5)),
          ]),
          const SizedBox(height: 28),
          Center(
            child: SizedBox(
              width: 260,
              height: 260,
              child: Stack(alignment: Alignment.center, children: [
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 10,
                    strokeCap: StrokeCap.round,
                    backgroundColor: Colors.white10,
                    color: AppTheme.secondary,
                  ),
                ),
                Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(_running ? Icons.self_improvement_rounded : Icons.hourglass_empty_rounded, color: AppTheme.primary, size: 34),
                  const SizedBox(height: 10),
                  Text(_timeText, style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w900, letterSpacing: 2)),
                  const SizedBox(height: 5),
                  Text(_running ? 'أنت في قمة تركيزك' : _remainingSeconds == 0 ? 'اكتملت الجلسة' : 'استعد للانطلاق', style: const TextStyle(color: AppTheme.muted, fontSize: 12)),
                ]),
              ]),
            ),
          ),
          const SizedBox(height: 28),
          Row(children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: _running ? _pause : _start,
                icon: Icon(_running ? Icons.pause_rounded : Icons.play_arrow_rounded),
                label: Text(_running ? 'إيقاف مؤقت' : 'ابدأ التركيز'),
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54), backgroundColor: AppTheme.primary),
              ),
            ),
            const SizedBox(width: 10),
            IconButton.filledTonal(
              onPressed: _reset,
              icon: const Icon(Icons.refresh_rounded),
              style: IconButton.styleFrom(minimumSize: const Size(54, 54)),
              tooltip: 'إعادة ضبط',
            ),
          ]),
          const SizedBox(height: 18),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(17),
              child: Row(children: [
                const Icon(Icons.card_giftcard_rounded, color: AppTheme.gold, size: 25),
                const SizedBox(width: 12),
                const Expanded(child: Text('تُحتسب المكافأة عند اكتمال المؤقت. يمكنك الإيقاف المؤقت أو أخذ استراحة متى احتجت.', style: TextStyle(color: Colors.white70, height: 1.5))),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _DurationChip extends StatelessWidget {
  const _DurationChip({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ChoiceChip(
    label: Text(label),
    selected: selected,
    onSelected: (_) => onTap(),
    selectedColor: AppTheme.primary.withValues(alpha: .28),
    backgroundColor: AppTheme.surface,
    labelStyle: TextStyle(color: selected ? Colors.white : Colors.white60, fontWeight: FontWeight.bold, fontSize: 11),
    side: BorderSide(color: selected ? AppTheme.primary : Colors.transparent),
  );
}
