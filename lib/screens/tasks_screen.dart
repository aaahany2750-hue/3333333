import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/game_state.dart';
import '../theme/app_theme.dart';

class TasksScreen extends StatelessWidget {
  const TasksScreen({super.key});

  static const _subjects = [
    'التشريح', 'الفسيولوجي', 'الكيمياء', 'الأحياء',
    'الفيزياء', 'اللغة الإنجليزية', 'أخرى',
  ];

  Future<void> _showAddTask(BuildContext context) async {
    final titleController = TextEditingController();
    String subject = _subjects.first;
    String priority = 'متوسطة';
    double minutes = 30;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: const Text('مهمة جديدة ⚔️',
              style: TextStyle(fontWeight: FontWeight.bold)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  autofocus: true,
                  decoration: const InputDecoration(
                    labelText: 'عنوان المهمة',
                    hintText: 'مثال: مراجعة الجهاز العصبي',
                  ),
                ),
                const SizedBox(height: 13),
                DropdownButtonFormField<String>(
                  value: subject,
                  decoration: const InputDecoration(labelText: 'المادة'),
                  items: _subjects
                      .map((item) => DropdownMenuItem(value: item, child: Text(item)))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) setDialogState(() => subject = value);
                  },
                ),
                const SizedBox(height: 13),
                DropdownButtonFormField<String>(
                  value: priority,
                  decoration: const InputDecoration(labelText: 'الأولوية'),
                  items: const ['عالية', 'متوسطة', 'منخفضة']
                      .map((item) => DropdownMenuItem(value: item, child: Text(item)))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) setDialogState(() => priority = value);
                  },
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('الوقت المتوقع'),
                    Text('${minutes.round()} دقيقة',
                        style: const TextStyle(
                            color: AppTheme.primary, fontWeight: FontWeight.bold)),
                  ],
                ),
                Slider(
                  value: minutes,
                  min: 10,
                  max: 180,
                  divisions: 17,
                  onChanged: (value) => setDialogState(() => minutes = value),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () {
                if (titleController.text.trim().isEmpty) return;
                dialogContext.read<GameState>().addTask(
                      title: titleController.text,
                      subject: subject,
                      minutes: minutes.round(),
                      priority: priority,
                    );
                Navigator.pop(dialogContext);
              },
              child: const Text('إضافة المهمة'),
            ),
          ],
        ),
      ),
    );
    titleController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameState>();
    final pending = game.tasks.where((task) => !task.isDone).toList();
    final completed = game.tasks.where((task) => task.isDone).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('لوحة المهام', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            onPressed: () => _showAddTask(context),
            icon: const Icon(Icons.add_circle_rounded, color: AppTheme.primary, size: 29),
            tooltip: 'إضافة مهمة',
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddTask(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('مهمة جديدة'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 5, 18, 90),
        children: [
          _TaskSummary(pending: pending.length, completed: completed.length),
          const SizedBox(height: 22),
          _SectionTitle(title: 'قيد التنفيذ', count: pending.length),
          const SizedBox(height: 10),
          if (pending.isEmpty)
            const _EmptyState(icon: Icons.celebration_rounded, text: 'لا توجد مهام معلّقة. أضف تحديًا جديدًا!')
          else
            ...pending.map((task) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _TaskCard(
                    title: task.title,
                    subject: task.subject,
                    minutes: task.minutes,
                    priority: task.priority,
                    done: false,
                    onDone: () async {
                      await context.read<GameState>().completeTask(task.id);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('أحسنت! حصلت على 35 XP و12 عملة ✨')),
                        );
                      }
                    },
                  ),
                )),
          const SizedBox(height: 16),
          _SectionTitle(title: 'مكتملة', count: completed.length),
          const SizedBox(height: 10),
          if (completed.isEmpty)
            const _EmptyState(icon: Icons.flag_rounded, text: 'إنجازاتك القادمة ستظهر هنا.')
          else
            ...completed.map((task) => Padding(
                  padding: const EdgeInsets.only(bottom: 9),
                  child: _TaskCard(
                    title: task.title,
                    subject: task.subject,
                    minutes: task.minutes,
                    priority: task.priority,
                    done: true,
                  ),
                )),
        ],
      ),
    );
  }
}

class _TaskSummary extends StatelessWidget {
  const _TaskSummary({required this.pending, required this.completed});
  final int pending;
  final int completed;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF3D367A), Color(0xFF1D344A)]),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          children: [
            const Icon(Icons.military_tech_rounded, color: AppTheme.gold, size: 35),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('كل مهمة تقرّبك من المستوى التالي',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 5),
                  Text('$completed مكتملة • $pending متبقية',
                      style: const TextStyle(color: Colors.white70, fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
      );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.count});
  final String title;
  final int count;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppTheme.primary.withOpacity(.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text('$count',
                style: const TextStyle(color: AppTheme.primary, fontSize: 11, fontWeight: FontWeight.bold)),
          ),
        ],
      );
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({
    required this.title,
    required this.subject,
    required this.minutes,
    required this.priority,
    required this.done,
    this.onDone,
  });

  final String title;
  final String subject;
  final int minutes;
  final String priority;
  final bool done;
  final VoidCallback? onDone;

  @override
  Widget build(BuildContext context) {
    final priorityColor = priority == 'عالية'
        ? const Color(0xFFFF7777)
        : priority == 'منخفضة'
            ? AppTheme.secondary
            : AppTheme.gold;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: done ? AppTheme.secondary.withOpacity(.12) : Colors.white10),
      ),
      child: Row(
        children: [
          Icon(done ? Icons.check_circle_rounded : Icons.menu_book_rounded,
              color: done ? AppTheme.secondary : AppTheme.primary, size: 25),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      decoration: done ? TextDecoration.lineThrough : null,
                      color: done ? Colors.white54 : Colors.white,
                    )),
                const SizedBox(height: 6),
                Text('$subject • $minutes دقيقة',
                    style: const TextStyle(color: Colors.white54, fontSize: 11)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Container(width: 6, height: 6,
                        decoration: BoxDecoration(color: priorityColor, shape: BoxShape.circle)),
                    const SizedBox(width: 5),
                    Text('أولوية $priority', style: TextStyle(color: priorityColor, fontSize: 10)),
                  ],
                ),
              ],
            ),
          ),
          if (!done)
            IconButton.filledTonal(
              onPressed: onDone,
              icon: const Icon(Icons.done_rounded),
              tooltip: 'إكمال المهمة',
            ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(17)),
        child: Row(
          children: [
            Icon(icon, color: AppTheme.primary),
            const SizedBox(width: 11),
            Expanded(child: Text(text, style: const TextStyle(color: Colors.white60, fontSize: 12))),
          ],
        ),
      );
}
