import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/game_state.dart';
import '../theme/app_theme.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<GameState>();
    final pending = state.tasks.where((task) => !task.isDone).take(3).toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('StudyQuest', style: TextStyle(fontWeight: FontWeight.w900)),
        actions: [
          IconButton(
            tooltip: 'المساعدة',
            onPressed: () => showAboutDialog(
              context: context,
              applicationName: 'StudyQuest',
              applicationVersion: '1.0.0',
              children: const [
                Text('حوّل المذاكرة إلى مغامرة. أنشئ مهامك، أكمل جلسات التركيز، واجمع الخبرة والمكافآت.'),
                SizedBox(height: 8),
                Text('بياناتك محفوظة محليًا على جهازك.'),
              ],
            ),
            icon: const Icon(Icons.help_outline_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 28),
        children: [
          _PlayerCard(
            level: state.level,
            xp: state.xp,
            xpInLevel: state.xpInLevel,
            xpPerLevel: state.xpPerLevel,
            progress: state.levelProgress,
            coins: state.coins,
            streak: state.streak,
          ),
          const SizedBox(height: 18),
          Row(children: [
            Expanded(child: _MetricCard(icon: Icons.timer_rounded, title: 'اليوم', value: '${state.todayMinutes} د', color: AppTheme.secondary)),
            const SizedBox(width: 10),
            Expanded(child: _MetricCard(icon: Icons.check_circle_rounded, title: 'المهام المكتملة', value: '${state.completedTasks}/${state.totalTasks}', color: AppTheme.gold)),
          ]),
          const SizedBox(height: 24),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('مهامك القادمة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
            Text('${state.tasks.where((task) => !task.isDone).length} متبقية', style: const TextStyle(color: AppTheme.muted, fontSize: 12)),
          ]),
          const SizedBox(height: 12),
          if (pending.isEmpty)
            const _EmptyState()
          else
            ...pending.map((task) => Card(
              margin: const EdgeInsets.only(bottom: 9),
              child: ListTile(
                leading: const CircleAvatar(backgroundColor: Color(0x332ED6B4), child: Icon(Icons.menu_book_rounded, color: AppTheme.secondary)),
                title: Text(task.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${task.subject} • ${task.minutes} دقيقة', style: const TextStyle(color: AppTheme.muted)),
                trailing: const Icon(Icons.chevron_left_rounded),
              ),
            )),
          const SizedBox(height: 18),
          Card(child: Padding(padding: const EdgeInsets.all(18), child: Row(children: [
            Container(width: 48, height: 48, decoration: BoxDecoration(color: AppTheme.primary.withValues(alpha: .16), borderRadius: BorderRadius.circular(15)), child: const Icon(Icons.auto_awesome_rounded, color: AppTheme.primary)),
            const SizedBox(width: 13),
            const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('مهمتك اليوم', style: TextStyle(fontWeight: FontWeight.w900)),
              SizedBox(height: 4),
              Text('كل جلسة صغيرة تقرّبك من هدفك الكبير.', style: TextStyle(color: AppTheme.muted, fontSize: 12)),
            ])),
          ]))),
        ],
      ),
    );
  }
}

class _PlayerCard extends StatelessWidget {
  const _PlayerCard({required this.level, required this.xp, required this.xpInLevel, required this.xpPerLevel, required this.progress, required this.coins, required this.streak});
  final int level, xp, xpInLevel, xpPerLevel, coins, streak;
  final double progress;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(25),
      gradient: const LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft, colors: [Color(0xFF423A80), Color(0xFF202A45), Color(0xFF192238)]),
      border: Border.all(color: Colors.white.withValues(alpha: .08)),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Container(width: 54, height: 54, decoration: BoxDecoration(color: Colors.white.withValues(alpha: .12), borderRadius: BorderRadius.circular(18)), child: const Icon(Icons.shield_moon_rounded, size: 30, color: AppTheme.gold)),
        const SizedBox(width: 13),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('المستكشف', style: TextStyle(color: Colors.white70, fontSize: 12)),
          Text('المستوى $level', style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w900)),
        ])),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          const Icon(Icons.local_fire_department_rounded, color: AppTheme.gold),
          Text('$streak يوم', style: const TextStyle(fontWeight: FontWeight.bold)),
        ]),
      ]),
      const SizedBox(height: 20),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        const Text('نقاط الخبرة', style: TextStyle(color: Colors.white70, fontSize: 12)),
        Text('$xpInLevel / $xpPerLevel XP', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
      ]),
      const SizedBox(height: 8),
      ClipRRect(borderRadius: BorderRadius.circular(20), child: LinearProgressIndicator(value: progress, minHeight: 9, backgroundColor: Colors.white.withValues(alpha: .13), color: AppTheme.secondary)),
      const SizedBox(height: 13),
      Row(children: [
        const Icon(Icons.bolt_rounded, size: 17, color: AppTheme.gold),
        const SizedBox(width: 4),
        Text('$xp XP إجمالي', style: const TextStyle(color: Colors.white70, fontSize: 12)),
        const Spacer(),
        const Icon(Icons.monetization_on_rounded, color: AppTheme.gold, size: 18),
        const SizedBox(width: 4),
        Text('$coins', style: const TextStyle(fontWeight: FontWeight.w900)),
      ]),
    ]),
  );
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.icon, required this.title, required this.value, required this.color});
  final IconData icon; final String title, value; final Color color;
  @override
  Widget build(BuildContext context) => Card(child: Padding(padding: const EdgeInsets.all(15), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(icon, color: color), const SizedBox(height: 12), Text(value, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 21)), Text(title, style: const TextStyle(color: AppTheme.muted, fontSize: 11))])));
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();
  @override
  Widget build(BuildContext context) => Card(child: Padding(padding: const EdgeInsets.all(25), child: Column(children: [Icon(Icons.event_available_rounded, size: 38, color: AppTheme.secondary.withValues(alpha: .8)), const SizedBox(height: 10), const Text('لا توجد مهام معلقة', style: TextStyle(fontWeight: FontWeight.bold)), const SizedBox(height: 4), const Text('أضف مهمة جديدة وابدأ مغامرتك.', style: TextStyle(color: AppTheme.muted, fontSize: 12))])));
}
