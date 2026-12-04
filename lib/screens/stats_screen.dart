import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/game_state.dart';
import '../theme/app_theme.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<GameState>();
    final minutes = state.lastSevenDaysMinutes;
    final maxMinutes = minutes.fold<int>(0, (max, value) => value > max ? value : max);
    return Scaffold(
      appBar: AppBar(title: const Text('رحلتك وإحصائياتك', style: TextStyle(fontWeight: FontWeight.w900))),
      body: ListView(padding: const EdgeInsets.fromLTRB(18, 8, 18, 28), children: [
        Row(children: [
          Expanded(child: _StatCard(title: 'إجمالي التركيز', value: '${state.totalFocusMinutes} د', icon: Icons.hourglass_bottom_rounded, color: AppTheme.secondary)),
          const SizedBox(width: 10),
          Expanded(child: _StatCard(title: 'الجلسات المكتملة', value: '${state.completedSessions}', icon: Icons.task_alt_rounded, color: AppTheme.gold)),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _StatCard(title: 'المستوى الحالي', value: '${state.level}', icon: Icons.shield_rounded, color: AppTheme.primary)),
          const SizedBox(width: 10),
          Expanded(child: _StatCard(title: 'سلسلة النشاط', value: '${state.streak} يوم', icon: Icons.local_fire_department_rounded, color: const Color(0xFFFF9C72))),
        ]),
        const SizedBox(height: 24),
        const Text('نشاط آخر 7 أيام', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
        const SizedBox(height: 12),
        Card(child: Padding(padding: const EdgeInsets.fromLTRB(15, 20, 15, 15), child: SizedBox(height: 155, child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: List.generate(7, (index) {
          final value = minutes[index];
          final height = maxMinutes == 0 ? 5.0 : (value / maxMinutes * 105).clamp(5.0, 105.0);
          final day = DateTime.now().subtract(Duration(days: 6 - index));
          const labels = ['ح', 'ن', 'ث', 'ر', 'خ', 'ج', 'س'];
          return Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
            Text('$value', style: const TextStyle(color: AppTheme.muted, fontSize: 10)),
            const SizedBox(height: 5),
            AnimatedContainer(duration: const Duration(milliseconds: 350), height: height, decoration: BoxDecoration(color: value == 0 ? Colors.white12 : AppTheme.primary, borderRadius: BorderRadius.circular(8))),
            const SizedBox(height: 8),
            Text(labels[day.weekday % 7], style: const TextStyle(color: AppTheme.muted, fontSize: 11)),
          ])));
        }))))),
        const SizedBox(height: 22),
        const Text('سجل جلسات التركيز', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
        const SizedBox(height: 10),
        if (state.sessions.isEmpty)
          const Card(child: Padding(padding: EdgeInsets.all(20), child: Text('لا توجد جلسات مسجلة بعد. ابدأ أول جلسة تركيز لتظهر هنا.', style: TextStyle(color: AppTheme.muted))))
        else
          ...state.sessions.take(30).map((session) => Card(margin: const EdgeInsets.only(bottom: 8), child: ListTile(
            leading: const CircleAvatar(backgroundColor: Color(0x332ED6B4), child: Icon(Icons.timer_rounded, color: AppTheme.secondary)),
            title: Text('${session.durationMinutes} دقيقة • ${session.subject}', style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(_formatDate(session.startedAt), style: const TextStyle(color: AppTheme.muted, fontSize: 11)),
            trailing: Text('+ ${session.xpAwarded} XP', style: const TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold)),
            onLongPress: () async {
              final confirmed = await showDialog<bool>(context: context, builder: (dialogContext) => AlertDialog(
                title: const Text('حذف الجلسة؟'),
                content: const Text('سيتم خصم المكافآت التي منحتها هذه الجلسة.'),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('إلغاء')),
                  FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('حذف')),
                ],
              ));
              if (confirmed == true && context.mounted) {
                await context.read<GameState>().deleteSession(session.id);
              }
            },
          ))),
        const SizedBox(height: 6),
        const Text('اضغط مطولًا على جلسة لحذف سجل خاطئ وإرجاع مكافأته.', style: TextStyle(color: AppTheme.muted, fontSize: 11)),
      ]),
    );
  }

  String _formatDate(DateTime date) => '${date.day}/${date.month}/${date.year} - ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.title, required this.value, required this.icon, required this.color});
  final String title, value;
  final IconData icon;
  final Color color;
  @override
  Widget build(BuildContext context) => Card(child: Padding(padding: const EdgeInsets.all(15), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(icon, color: color), const SizedBox(height: 11), Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)), Text(title, style: const TextStyle(fontSize: 11, color: AppTheme.muted))])));
}
