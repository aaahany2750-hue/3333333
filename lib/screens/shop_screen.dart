import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/game_state.dart';
import '../theme/app_theme.dart';

class ShopScreen extends StatelessWidget {
  const ShopScreen({super.key});

  static const _items = [
    _ShopItem(id: 'avatar_mage', name: 'الصورة الرمزية: الساحر', description: 'إطار أرجواني لشخصيتك', price: 80, icon: Icons.auto_fix_high_rounded, color: Color(0xFFAB91FF)),
    _ShopItem(id: 'avatar_knight', name: 'الصورة الرمزية: الفارس', description: 'درع يليق بالمغامرين', price: 110, icon: Icons.shield_moon_rounded, color: Color(0xFF79C8FF)),
    _ShopItem(id: 'theme_emerald', name: 'لمسة الزمرد', description: 'عنصر تجميلي للملف الشخصي', price: 150, icon: Icons.diamond_rounded, color: AppTheme.secondary),
    _ShopItem(id: 'badge_star', name: 'شارة النجم', description: 'شارة إنجاز إضافية', price: 200, icon: Icons.stars_rounded, color: AppTheme.gold),
  ];

  @override
  Widget build(BuildContext context) {
    final state = context.watch<GameState>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('متجر المغامرين', style: TextStyle(fontWeight: FontWeight.w900)),
        actions: [Padding(padding: const EdgeInsetsDirectional.only(end: 16), child: Row(children: [
          const Icon(Icons.monetization_on_rounded, color: AppTheme.gold),
          const SizedBox(width: 5),
          Text('${state.coins}', style: const TextStyle(fontWeight: FontWeight.w900)),
        ]))],
      ),
      body: ListView(padding: const EdgeInsets.fromLTRB(17, 8, 17, 24), children: [
        Card(child: Padding(padding: const EdgeInsets.all(17), child: Row(children: [
          const Icon(Icons.card_giftcard_rounded, color: AppTheme.gold, size: 32),
          const SizedBox(width: 12),
          const Expanded(child: Text('اكسب العملات من جلسات المذاكرة والمهام، ثم اختر لمستك الخاصة.', style: TextStyle(color: Colors.white70, height: 1.5))),
        ]))),
        const SizedBox(height: 18),
        const Text('عناصر تجميلية', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
        const SizedBox(height: 11),
        ..._items.map((item) {
          final owned = state.ownedItems.contains(item.id);
          final canAfford = state.coins >= item.price;
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(children: [
                Container(width: 52, height: 52, decoration: BoxDecoration(color: item.color.withValues(alpha: .15), borderRadius: BorderRadius.circular(16)), child: Icon(item.icon, color: item.color, size: 28)),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(item.name, style: const TextStyle(fontWeight: FontWeight.w900)),
                  const SizedBox(height: 4),
                  Text(item.description, style: const TextStyle(color: AppTheme.muted, fontSize: 11)),
                  const SizedBox(height: 5),
                  Row(children: [
                    const Icon(Icons.monetization_on_rounded, color: AppTheme.gold, size: 15),
                    const SizedBox(width: 4),
                    Text('${item.price}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  ]),
                ])),
                const SizedBox(width: 6),
                FilledButton.tonal(
                  onPressed: owned || !canAfford ? null : () => _purchase(context, item),
                  child: Text(owned ? 'مملوك' : canAfford ? 'شراء' : 'غير كافٍ'),
                ),
              ]),
            ),
          );
        }),
        const SizedBox(height: 8),
        const Text('المتجر تجميلي فقط. لا توجد مدفوعات حقيقية أو مشتريات داخل التطبيق.', style: TextStyle(color: AppTheme.muted, fontSize: 11)),
      ]),
    );
  }

  Future<void> _purchase(BuildContext context, _ShopItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('تأكيد الشراء'),
        content: Text('شراء ${item.name} مقابل ${item.price} عملة؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('رجوع')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('تأكيد')),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final success = await context.read<GameState>().buyItem(item.id, item.price);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(success ? 'تم الشراء بنجاح!' : 'تعذر إتمام الشراء. تحقق من رصيدك.')),
    );
  }
}

class _ShopItem {
  const _ShopItem({required this.id, required this.name, required this.description, required this.price, required this.icon, required this.color});
  final String id, name, description;
  final int price;
  final IconData icon;
  final Color color;
}
