import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/game_state.dart';
import '../theme/app_theme.dart';

class ShopScreen extends StatelessWidget {
  const ShopScreen({super.key});

  static const _items = [
    _ShopItem(id: 'robe', emoji: '🧥', name: 'عباءة الحكمة',
        description: 'زي خاص لمحارب المعرفة', price: 60, rarity: 'نادر'),
    _ShopItem(id: 'book', emoji: '📘', name: 'كتاب الأسرار',
        description: 'رمز رحلتك نحو الإتقان', price: 90, rarity: 'ملحمي'),
    _ShopItem(id: 'owl', emoji: '🦉', name: 'رفيق المعرفة',
        description: 'بومة ترافق مغامرتك', price: 130, rarity: 'أسطوري'),
    _ShopItem(id: 'crystal', emoji: '💎', name: 'بلورة التركيز',
        description: 'جوهرة تخلّد إنجازاتك', price: 180, rarity: 'أسطوري'),
  ];

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameState>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('متجر الأبطال', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 18),
            child: Center(
              child: Row(
                children: [
                  const Icon(Icons.monetization_on_rounded, color: AppTheme.gold, size: 19),
                  const SizedBox(width: 5),
                  Text('${game.coins}',
                      style: const TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 30),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF51418C), Color(0xFF263A57)]),
              borderRadius: BorderRadius.circular(21),
            ),
            child: const Row(
              children: [
                Text('🎁', style: TextStyle(fontSize: 36)),
                SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('غنائم رحلتك', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
                      SizedBox(height: 4),
                      Text('أنجز المهام وجلسات التركيز لتحصل على العملات.',
                          style: TextStyle(color: Colors.white70, fontSize: 11, height: 1.5)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text('عناصر مميزة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          ..._items.map((item) {
            final owned = game.ownedItems.contains(item.id);
            final canAfford = game.coins >= item.price;
            return Padding(
              padding: const EdgeInsets.only(bottom: 11),
              child: Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(19),
                  border: Border.all(color: owned ? AppTheme.secondary.withOpacity(.25) : Colors.transparent),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 58, height: 58,
                      decoration: BoxDecoration(
                        color: AppTheme.primary.withOpacity(.12),
                        borderRadius: BorderRadius.circular(17),
                      ),
                      child: Center(child: Text(item.emoji, style: const TextStyle(fontSize: 31))),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.name, style: const TextStyle(fontWeight: FontWeight.w800)),
                          const SizedBox(height: 3),
                          Text(item.description, style: const TextStyle(color: Colors.white54, fontSize: 10)),
                          const SizedBox(height: 6),
                          Text(item.rarity, style: const TextStyle(color: AppTheme.primary, fontSize: 10)),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(Icons.monetization_on_rounded, color: AppTheme.gold, size: 15),
                              const SizedBox(width: 4),
                              Text('${item.price}',
                                  style: const TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: owned || !canAfford ? null : () async {
                        final success = await context.read<GameState>().buyItem(item.id, item.price);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(success ? 'تم شراء ${item.name} بنجاح!' : 'لا تملك عملات كافية.')),
                        );
                      },
                      style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 12)),
                      child: Text(owned ? 'مملوك' : 'شراء'),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 8),
          const Text(
            'ملاحظة: عناصر المتجر تجميلية داخل اللعبة ولا تؤثر على نتائج المذاكرة.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white38, fontSize: 10),
          ),
        ],
      ),
    );
  }
}

class _ShopItem {
  const _ShopItem({
    required this.id,
    required this.emoji,
    required this.name,
    required this.description,
    required this.price,
    required this.rarity,
  });

  final String id;
  final String emoji;
  final String name;
  final String description;
  final int price;
  final String rarity;
}
