import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/game_state.dart';
import '../theme/app_theme.dart';

class TasksScreen extends StatelessWidget {
  const TasksScreen({super.key});

  Future<void> _showAddTask(BuildContext context) async {
    final titleController = TextEditingController();
    final subjectController = TextEditingController(text: 'عام');
    final minutesController = TextEditingController(text: '30');
    String priority = 'متوسطة';
    final formKey = GlobalKey<FormState>();
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('مهمة دراسية جديدة'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                TextFormField(
                  controller: titleController,
                  autofocus: true,
                  decoration: const InputDecoration(labelText: 'اسم المهمة', prefixIcon: Icon(Icons.edit_note_rounded)),
                  validator: (value) => value == null || value.trim().isEmpty ? 'اكتب اسم المهمة' : null,
                ),
                const SizedBox(height: 12),
                TextField(controller: subjectController, decoration: const InputDecoration(labelText: 'المادة', prefixIcon: Icon(Icons.menu_book_rounded))),
                const SizedBox(height: 12),
                TextField(controller: minutesController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'المدة بالدقائق', prefixIcon: Icon(Icons.timer_outlined))),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: priority,
                  decoration: const InputDecoration(labelText: 'الأولوية'),
                  items: const [
                    DropdownMenuItem(value: 'عالية', child: Text('عالية')),
                    DropdownMenuItem(value: 'متوسطة', child: Text('متوسطة')),
                    DropdownMenuItem(value: 'منخفضة', child: Text('منخفضة')),
                  ],
                  onChanged: (value) => setDialogState(() => priority = value ?? 'متوسطة'),
                ),
              ]),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('إلغاء')),
            FilledButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                final minutes = int.tryParse(minutesController.text.trim());
                if (minutes == null || minutes < 1 || minutes > 600) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('المدة يجب أن تكون بين 1 و600 دقيقة')));
                  return;
                }
                await context.read<GameState>().addTask(
                  title: titleController.text,
                  subject: subjectController.text.trim().isEmpty ? 'عام' : subjectController.text.trim(),
                  minutes: minutes,
                  priority: priority,
                );
                if (dialogContext.mounted) Navigator.pop(dialogContext);
              },
              child: const Text('إضافة'),
            ),
          ],
        ),
      ),
    );
    titleController.dispose();
    subjectController.dispose();
    minutesController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<GameState>();
    final tasks = state.tasks;
    return Scaffold(
      appBar: AppBar(
        title: const Text('المهام الدراسية', style: TextStyle(fontWeight: FontWeight.w900)),
        actions: [IconButton(onPressed: () => _showAddTask(context), icon: const Icon(Icons.add_circle_outline_rounded), tooltip: 'إضافة مهمة')],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddTask(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('مهمة جديدة'),
      ),
      body: tasks.isEmpty
        ? Center(child: Padding(padding: const EdgeInsets.all(32), child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.assignment_add, size: 56, color: AppTheme.primary),
            const SizedBox(height: 14),
            const Text('ابدأ بتنظيم مذاكرتك', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            const Text('أضف أول مهمة وحدد المادة والوقت المتوقع.', textAlign: TextAlign.center, style: TextStyle(color: AppTheme.muted)),
            const SizedBox(height: 20),
            FilledButton.icon(onPressed: () => _showAddTask(context), icon: const Icon(Icons.add), label: const Text('إضافة أول مهمة')),
          ])))
        : ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
            children: [
              _ProgressSummary(done: state.completedTasks, total: state.totalTasks),
              const SizedBox(height: 14),
              ...tasks.map((task) => _TaskTile(task: task)),
            ],
          ),
    );
  }
}

class _ProgressSummary extends StatelessWidget {
  const _ProgressSummary({required this.done, required this.total});
  final int done, total;
  @override
  Widget build(BuildContext context) {
    final progress = total == 0 ? 0.0 : done / total;
    return Card(child: Padding(padding: const EdgeInsets.all(17), child: Column(children: [
      Row(children: [
        const Expanded(child: Text('إنجاز المهام', style: TextStyle(fontWeight: FontWeight.w900))),
        Text('$done / $total', style: const TextStyle(color: AppTheme.secondary, fontWeight: FontWeight.bold)),
      ]),
      const SizedBox(height: 11),
      ClipRRect(borderRadius: BorderRadius.circular(20), child: LinearProgressIndicator(value: progress, minHeight: 8, backgroundColor: Colors.white12, color: AppTheme.secondary)),
    ])));
  }
}

class _TaskTile extends StatelessWidget {
  const _TaskTile({required this.task});
  final dynamic task;
  @override
  Widget build(BuildContext context) {
    final state = context.read<GameState>();
    final priorityColor = task.priority == 'عالية'
        ? const Color(0xFFFF8585)
        : task.priority == 'منخفضة' ? AppTheme.secondary : AppTheme.gold;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: ListTile(
          leading: Checkbox(
            value: task.isDone,
            onChanged: task.isDone ? null : (_) => state.completeTask(task.id),
            activeColor: AppTheme.secondary,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          ),
          title: Text(
            task.title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              decoration: task.isDone ? TextDecoration.lineThrough : null,
              color: task.isDone ? AppTheme.muted : null,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Wrap(spacing: 8, runSpacing: 5, children: [
              Text(task.subject, style: const TextStyle(color: AppTheme.muted, fontSize: 11)),
              Text('• ${task.minutes} دقيقة', style: const TextStyle(color: AppTheme.muted, fontSize: 11)),
              Text('• ${task.priority}', style: TextStyle(color: priorityColor, fontSize: 11, fontWeight: FontWeight.bold)),
            ]),
          ),
          trailing: PopupMenuButton<String>(
            onSelected: (value) { if (value == 'delete') state.deleteTask(task.id); },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'delete', child: Row(children: [
                Icon(Icons.delete_outline, color: Colors.redAccent),
                SizedBox(width: 8),
                Text('حذف'),
              ])),
            ],
          ),
        ),
      ),
    );
  }
}
