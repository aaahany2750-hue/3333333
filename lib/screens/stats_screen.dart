import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/game_state.dart';
import '../theme/app_theme.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  static const _days = ['س', 'ح', 'ن', 'ث', 'ر', 'خ', 'ج'];

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameState>();
    final values = game.lastSevenDaysMinutes;
    final maxValue = values.fold<int>(1, (a, b) => a > b ? a : b);

    return Scaffold(
      appBar: AppBar(
        title: const Text('رحلة إنجازك', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Row(
            children: [
              Expanded(child: _MetricCard(
                icon: Icons.timer_rounded, color: AppTheme.secondary,
                value: '${game.totalFocusMinutes}', label: 'دقيقة تركيز إجمالًا')),
              const SizedBox(width: 11),
              Expanded(child: _MetricCard(
                icon: Icons.task_alt_rounded, color: AppTheme.primary,
                value: '${game.completedTasks}', label: 'مهمة مكتملة')),
            ],
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              Expanded(child: _MetricCard(
                icon: Icons.bolt_rounded, color: AppTheme.gold,
                value: '${game.xp}', label: 'نقطة خبرة')),
              const SizedBox(width: 11),
              Expanded(child: _MetricCard(
                icon: Icons.local_fire_department_rounded, color: const Color(0xFFFF866E),
                value: '${game.streak}', label: 'سلسلة الالتزام')),
            ],
          ),
          const SizedBox(height: 24),
          const Text('نشاط آخر 7 أيام',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 5),
          const Text('عدد دقائق التركيز المسجلة يوميًا',
              style: TextStyle(color: Colors.white54, fontSize: 12)),
          const SizedBox(height: 18),
          Container(
            height: 230,
            padding: const EdgeInsets.fromLTRB(13, 18, 13, 13),
            decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(22)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(7, (index) {
                final value = values[index];
                final height = 145.0 * value / maxValue;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text('$value', style: const TextStyle(color: Colors.white54, fontSize: 10)),
                        const SizedBox(height: 7),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 400),
                          height: value == 0 ? 5.0 : height.clamp(8.0, 145.0).toDouble(),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(9),
                            gradient: const LinearGradient(
                              begin: Alignment.topCenter, end: Alignment.bottomCenter,
                              colors: [AppTheme.secondary, AppTheme.primary],
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(_days[index], style: const TextStyle(color: Colors.white54, fontSize: 11)),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 22),
          const Text('إنجازات البطل', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          _AchievementTile(
            icon: Icons.flag_rounded, title: 'أول خطوة',
            description: 'أكمل أول مهمة مذاكرة', unlocked: game.completedTasks >= 1),
          const SizedBox(height: 9),
          _AchievementTile(
            icon: Icons.hourglass_bottom_rounded, title: 'محارب التركيز',
            description: 'اجمع 60 دقيقة من التركيز', unlocked: game.totalFocusMinutes >= 60),
          const SizedBox(height: 9),
          _AchievementTile(
            icon: Icons.workspace_premium_rounded, title: 'جامع الخبرة',
            description: 'وصل إلى المستوى الخامس', unlocked: game.level >= 5),
          const SizedBox(height: 9),
          _AchievementTile(
            icon: Icons.local_fire_department_rounded, title: 'شعلة الاستمرار',
            description: 'حافظ على سلسلة 3 أيام', unlocked: game.streak >= 3),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.icon, required this.color, required this.value, required this.label});
  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(19)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 12),
            Text(value, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w900)),
            const SizedBox(height: 3),
            Text(label, style: const TextStyle(color: Colors.white54, fontSize: 10)),
          ],
        ),
      );
}

class _AchievementTile extends StatelessWidget {
  const _AchievementTile({
    required this.icon, required this.title, required this.description, required this.unlocked,
  });
  final IconData icon;
  final String title;
  final String description;
  final bool unlocked;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: unlocked ? AppTheme.gold.withOpacity(.25) : Colors.transparent),
        ),
        child: Row(
          children: [
            Container(
              width: 43, height: 43,
              decoration: BoxDecoration(
                color: (unlocked ? AppTheme.gold : Colors.white24).withOpacity(.14),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: unlocked ? AppTheme.gold : Colors.white30),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 3),
                  Text(description, style: const TextStyle(color: Colors.white54, fontSize: 11)),
                ],
              ),
            ),
            Icon(unlocked ? Icons.verified_rounded : Icons.lock_outline_rounded,
                color: unlocked ? AppTheme.secondary : Colors.white24),
          ],
        ),
      );
}
