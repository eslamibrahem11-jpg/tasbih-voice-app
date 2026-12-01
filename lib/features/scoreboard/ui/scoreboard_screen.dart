import '../../tasbih/logic/tasbih_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/config/supabase_config.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/ui/profile_sheet.dart';
import '../data/scoreboard_repo.dart';

class ScoreboardScreen extends ConsumerStatefulWidget {
  const ScoreboardScreen({super.key});

  @override
  ConsumerState<ScoreboardScreen> createState() => _ScoreboardScreenState();
}

class _ScoreboardScreenState extends ConsumerState<ScoreboardScreen> {
  LeaderboardPeriod _period = LeaderboardPeriod.daily;
  bool _friendsOnly = true;

  void _showAddFriendDialog() {
    final codeController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إضافة صديق'),
        content: TextField(
          controller: codeController,
          decoration: const InputDecoration(
            hintText: 'اكتب كود الدعوة (مثلاً: TSB-4821)',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () async {
              final msg = await ref
                  .read(scoreboardRepoProvider)
                  .addFriendByCode(codeController.text);
              if (mounted) {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(msg)));
                setState(() {});
              }
            },
            child: const Text('إضافة'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(scoreboardRepoProvider);
    // Auto-refresh leaderboard whenever user tasbih count changes
    ref.watch(tasbihControllerProvider.select((s) => s.todayTotal));

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'لوحة المتصدرين',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Row(children: [
                  IconButton(
                    tooltip: 'تحديث الترتيب',
                    onPressed: () => setState(() {}),
                    icon: const Icon(Icons.refresh_rounded),
                  ),
                  IconButton(
                    tooltip: 'حسابي',
                    onPressed: () => showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      builder: (_) => const ProfileSheet(),
                    ).then((_) => setState(() {})),
                    icon: const Icon(Icons.account_circle_rounded, size: 28),
                  ),
                  const SizedBox(width: 4),
                  FilledButton.tonalIcon(
                  onPressed: _showAddFriendDialog,
                  icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
                  label: const Text('أضف صديق'),
                ),]),
              ],
            ),
            if (!SupabaseConfig.isConfigured) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.goldAccent.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'الوضع التجريبي مفعل حالياً — أضف مفاتيح Supabase في supabase_config.dart للمزامنة المباشرة مع أصحابك.',
                  style: TextStyle(fontSize: 12),
                ),
              ),
            ],
            const SizedBox(height: 16),

            // Period selector (Daily / Weekly / Monthly)
            SegmentedButton<LeaderboardPeriod>(
              segments: const [
                ButtonSegment(value: LeaderboardPeriod.daily, label: Text('اليوم')),
                ButtonSegment(value: LeaderboardPeriod.weekly, label: Text('الأسبوع')),
                ButtonSegment(value: LeaderboardPeriod.monthly, label: Text('الشهر')),
              ],
              selected: {_period},
              onSelectionChanged: (set) => setState(() => _period = set.first),
            ),
            const SizedBox(height: 12),

            // Friends vs Global clean toggle
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(
                    value: true,
                    icon: Icon(Icons.group_rounded, size: 18),
                    label: Text('أصحابي فقط'),
                  ),
                  ButtonSegment(
                    value: false,
                    icon: Icon(Icons.public_rounded, size: 18),
                    label: Text('الكل'),
                  ),
                ],
                selected: {_friendsOnly},
                onSelectionChanged: (s) =>
                    setState(() => _friendsOnly = s.first),
              ),
            ),
            const SizedBox(height: 12),

            Expanded(
              child: FutureBuilder<List<LeaderboardEntry>>(
                future: repo.fetchLeaderboard(
                  period: _period,
                  friendsOnly: _friendsOnly,
                ),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final entries = snapshot.data ?? [];
                  return ListView.builder(
                    itemCount: entries.length,
                    itemBuilder: (context, index) {
                      final entry = entries[index];
                      final rank = index + 1;
                      final medalColor = switch (rank) {
                        1 => AppTheme.goldAccent,
                        2 => const Color(0xFFC0C0C0),
                        3 => const Color(0xFFCD7F32),
                        _ => Colors.grey,
                      };

                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        color: entry.isCurrentUser
                            ? AppTheme.emeraldPrimary.withOpacity(0.16)
                            : null,
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: medalColor.withOpacity(0.2),
                            foregroundColor: medalColor,
                            child: Text(
                              '#$rank',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          title: Text(
                            entry.displayName,
                            style: TextStyle(
                              fontWeight: entry.isCurrentUser
                                  ? FontWeight.bold
                                  : FontWeight.w500,
                            ),
                          ),
                          trailing: Text(
                            '${entry.totalCount} تسبيحة',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.emeraldPrimary,
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
