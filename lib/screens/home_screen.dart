import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/game_state.dart';
import '../theme/app_theme.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameState>();
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: [
        Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppTheme.primary.withOpacity(.16),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.auto_awesome_rounded,
                  color: AppTheme.primary, size: 27),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('أهلاً أيها البطل 👋',
                      style: TextStyle(color: Colors.white70, fontSize: 13)),
                  SizedBox(height: 3),
                  Text('مستعد لمغامرة اليوم؟',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                ],
              ),
            ),
            _CoinPill(coins: game.coins),
          ],
        ),
        const SizedBox(height: 22),
        _HeroCard(game: game),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _MiniStat(
                icon: Icons.local_fire_department_rounded,
                color: AppTheme.gold,
                value: '${game.streak}',
                label: 'أيام متتالية',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _MiniStat(
                icon: Icons.schedule_rounded,
                color: AppTheme.secondary,
                value: '${game.todayMinutes} د',
                label: 'تركيز اليوم',
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('مهامك الحالية',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text('${game.completedTasks}/${game.totalTasks}',
                style: const TextStyle(color: Colors.white54)),
          ],
        ),
        const SizedBox(height: 12),
        if (game.tasks.isEmpty)
          const _EmptyTasks()
        else
          ...game.tasks.take(3).map((task) => Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(17),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        task.isDone
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        color: task.isDone ? AppTheme.secondary : AppTheme.primary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(task.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  decoration: task.isDone ? TextDecoration.lineThrough : null,
                                  color: task.isDone ? Colors.white54 : Colors.white,
                                )),
                            const SizedBox(height: 3),
                            Text('${task.subject} • ${task.minutes} دقيقة',
                                style: const TextStyle(color: Colors.white54, fontSize: 12)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              )),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppTheme.primary.withOpacity(.23),
                AppTheme.secondary.withOpacity(.10),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppTheme.primary.withOpacity(.18)),
          ),
          child: const Row(
            children: [
              Icon(Icons.lightbulb_rounded, color: AppTheme.gold, size: 27),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'نصيحة البطل: ابدأ بمهمة صغيرة، فالاستمرارية أقوى من الحماس المؤقت.',
                  style: TextStyle(height: 1.5, color: Colors.white80),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.game});
  final GameState game;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xFF6654C8), Color(0xFF302A67), Color(0xFF1C2945)],
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primary.withOpacity(.14),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 63,
                height: 63,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(.13),
                  borderRadius: BorderRadius.circular(21),
                ),
                child: const Center(child: Text('🧙', style: TextStyle(fontSize: 37))),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('مستكشف المعرفة',
                        style: TextStyle(color: Colors.white70, fontSize: 12)),
                    Text('المستوى ${game.level}',
                        style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
                  ],
                ),
              ),
              const Icon(Icons.military_tech_rounded, color: AppTheme.gold, size: 30),
            ],
          ),
          const SizedBox(height: 23),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('نقاط الخبرة XP', style: TextStyle(color: Colors.white70, fontSize: 12)),
              Text('${game.xpInLevel} / 250',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 9),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: game.levelProgress,
              minHeight: 10,
              backgroundColor: Colors.black.withOpacity(.22),
              color: AppTheme.gold,
            ),
          ),
          const SizedBox(height: 10),
          Text('إجمالي الخبرة: ${game.xp} XP',
              style: const TextStyle(color: Colors.white60, fontSize: 11)),
        ],
      ),
    );
  }
}

class _CoinPill extends StatelessWidget {
  const _CoinPill({required this.coins});
  final int coins;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: AppTheme.gold.withOpacity(.12),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: AppTheme.gold.withOpacity(.2)),
        ),
        child: Row(
          children: [
            const Icon(Icons.monetization_on_rounded, color: AppTheme.gold, size: 18),
            const SizedBox(width: 5),
            Text('$coins',
                style: const TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold)),
          ],
        ),
      );
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(19),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 25),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                  Text(label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 10, color: Colors.white54)),
                ],
              ),
            ),
          ],
        ),
      );
}

class _EmptyTasks extends StatelessWidget {
  const _EmptyTasks();

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(18)),
        child: const Column(
          children: [
            Icon(Icons.auto_stories_rounded, size: 36, color: AppTheme.primary),
            SizedBox(height: 8),
            Text('عالمك ينتظر أول مهمة!', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 4),
            Text('أضف مهمة من صفحة المهام وابدأ جمع الخبرة.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white54, fontSize: 12)),
          ],
        ),
      );
}
