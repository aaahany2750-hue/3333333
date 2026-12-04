import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/game_state.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<GameState>();
    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات والبيانات', style: TextStyle(fontWeight: FontWeight.w900))),
      body: ListView(padding: const EdgeInsets.all(18), children: [
        Card(child: Column(children: [
          const ListTile(
            leading: Icon(Icons.security_rounded, color: AppTheme.secondary),
            title: Text('الخصوصية أولًا', style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('تُخزّن البيانات محليًا على جهازك، ولا يوجد حساب أو خادم خارجي في هذه النسخة.'),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.file_upload_outlined),
            title: const Text('تصدير نسخة احتياطية JSON'),
            subtitle: const Text('عرض بياناتك في صيغة يمكن حفظها يدويًا.'),
            onTap: () => _showBackup(context, state.exportBackup()),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.file_download_outlined),
            title: const Text('استيراد نسخة احتياطية JSON'),
            subtitle: const Text('الصق محتوى ملف النسخة الاحتياطية. سيحل محل البيانات الحالية.'),
            onTap: () => _importBackup(context),
          ),
        ])),
        const SizedBox(height: 12),
        Card(child: ListTile(
          leading: const Icon(Icons.delete_forever_outlined, color: Colors.redAccent),
          title: const Text('حذف جميع البيانات', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
          subtitle: const Text('لا يمكن التراجع عن هذا الإجراء.'),
          onTap: () => _clearData(context),
        )),
        const SizedBox(height: 16),
        Text('إصدار StudyQuest 1.0.0 • نسخة MVP', textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.muted)),
      ]),
    );
  }

  Future<void> _showBackup(BuildContext context, Map<String, dynamic> backup) async {
    final controller = TextEditingController(text: const JsonEncoder.withIndent('  ').convert(backup));
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('بيانات النسخة الاحتياطية'),
        content: SizedBox(
          width: double.maxFinite,
          child: TextField(
            controller: controller,
            readOnly: true,
            maxLines: 12,
            decoration: const InputDecoration(border: OutlineInputBorder()),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('إغلاق')),
          FilledButton.icon(
            onPressed: () {
              // The complete JSON is selectable for copying or saving by the user.
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('حدد النص وانسخه إلى ملف باسم studyquest-backup.json')));
            },
            icon: const Icon(Icons.check),
            label: const Text('تم'),
          ),
        ],
      ),
    );
    controller.dispose();
  }

  Future<void> _importBackup(BuildContext context) async {
    final controller = TextEditingController();
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('استيراد نسخة احتياطية'),
        content: TextField(
          controller: controller,
          minLines: 5,
          maxLines: 10,
          decoration: const InputDecoration(hintText: 'الصق محتوى JSON هنا'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('استيراد')),
        ],
      ),
    );
    if (accepted != true || !context.mounted) {
      controller.dispose();
      return;
    }
    try {
      final decoded = jsonDecode(controller.text);
      if (decoded is! Map<String, dynamic>) throw const FormatException();
      final success = await context.read<GameState>().importBackup(decoded);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(success ? 'تم استيراد البيانات.' : 'تعذر استيراد النسخة؛ تحقق من إصدارها ومحتواها.')));
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('صيغة JSON غير صالحة.')));
    } finally {
      controller.dispose();
    }
  }

  Future<void> _clearData(BuildContext context) async {
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف كل البيانات؟'),
        content: const Text('سيتم حذف المواد والمهام وسجل الجلسات والخبرة والعملات والعناصر.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('حذف نهائي')),
        ],
      ),
    );
    if (accepted != true || !context.mounted) return;
    await context.read<GameState>().clearAllData();
  }
}
