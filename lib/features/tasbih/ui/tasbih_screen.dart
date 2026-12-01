import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/config/supabase_config.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/ui/profile_sheet.dart';
import '../../prayer_times/ui/next_prayer_banner.dart';
import '../logic/tasbih_controller.dart';

class TasbihScreen extends ConsumerWidget {
  const TasbihScreen({super.key});

  void _showAddCustomDhikrDialog(
    BuildContext context,
    TasbihController controller,
  ) {
    final titleCtrl = TextEditingController();
    final targetCtrl = TextEditingController(text: '33');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إضافة ذكر مخصص'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(
                labelText: 'نص الذكر (مثلاً: يا حي يا قيوم)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: targetCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'الهدف (مثلاً: 33 أو 100)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () {
              final t = int.tryParse(targetCtrl.text) ?? 33;
              controller.addCustomDhikr(titleCtrl.text, t);
              Navigator.pop(ctx);
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(tasbihControllerProvider);
    final controller = ref.read(tasbihControllerProvider.notifier);
    final isSignedIn = SupabaseConfig.isConfigured &&
        Supabase.instance.client.auth.currentUser != null;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          children: [
            // Header row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'المسبحة الصوتية',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    Text(
                      'مجموع اليوم: ${state.todayTotal} تسبيحة',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.emeraldPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    IconButton(
                      tooltip: 'الاهتزاز المخصص',
                      onPressed: controller.toggleVibration,
                      icon: Icon(
                        state.vibrationEnabled
                            ? Icons.vibration_rounded
                            : Icons.smartphone_rounded,
                        color: state.vibrationEnabled
                            ? AppTheme.emeraldPrimary
                            : Colors.grey,
                      ),
                    ),
                    IconButton(
                      tooltip: 'صوت وإشعار إتمام الهدف',
                      onPressed: controller.toggleNotifications,
                      icon: Icon(
                        state.notificationsEnabled
                            ? Icons.notifications_active_rounded
                            : Icons.notifications_off_rounded,
                        color: state.notificationsEnabled
                            ? AppTheme.goldAccent
                            : Colors.grey,
                      ),
                    ),
                    IconButton(
                      tooltip: 'تصفير العدّاد',
                      onPressed: controller.resetCurrent,
                      icon: const Icon(Icons.refresh_rounded),
                    ),
                    IconButton(
                      tooltip: 'حسابي وتسجيل الدخول',
                      onPressed: () => showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        builder: (_) => const ProfileSheet(),
                      ),
                      icon: Icon(
                        Icons.account_circle_rounded,
                        color:
                            isSignedIn ? AppTheme.emeraldPrimary : Colors.grey,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Live Next Prayer Countdown Bar
            const NextPrayerBanner(),
            const SizedBox(height: 12),

            // Crisp zero-clipping horizontal Dhikr selector
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: state.presets.length + 1,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  if (index == state.presets.length) {
                    return InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () =>
                          _showAddCustomDhikrDialog(context, controller),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.16),
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.add_rounded, size: 18),
                            SizedBox(width: 4),
                            Text('ذكر مخصص', style: TextStyle(fontSize: 13)),
                          ],
                        ),
                      ),
                    );
                  }

                  final preset = state.presets[index];
                  final selected = preset.id == state.activeDhikr.id;
                  return InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => controller.selectDhikr(preset),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selected
                            ? AppTheme.emeraldPrimary.withValues(alpha: 0.22)
                            : Theme.of(context).cardTheme.color,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: selected
                              ? AppTheme.emeraldPrimary
                              : Colors.white.withValues(alpha: 0.1),
                        ),
                      ),
                      child: Builder(
                        builder: (_) {
                          final c = state.countsByDhikr[preset.id] ?? 0;
                          return Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                preset.title,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: selected
                                      ? FontWeight.bold
                                      : FontWeight.w500,
                                  color: selected
                                      ? Colors.white
                                      : Colors.grey[300],
                                ),
                              ),
                              if (c > 0) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? AppTheme.emeraldPrimary
                                        : Colors.white.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    '$c',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          );
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),

            // Crisp zero-clipping Target selector pills
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [33, 99, 100].map((target) {
                final isSelected = state.target == target;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => controller.setTarget(target),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppTheme.goldAccent.withValues(alpha: 0.2)
                            : Theme.of(context).cardTheme.color,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? AppTheme.goldAccent
                              : Colors.white.withValues(alpha: 0.08),
                        ),
                      ),
                      child: Text(
                        'الهدف $target',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.w500,
                          color: isSelected
                              ? AppTheme.goldAccent
                              : Colors.grey[300],
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),

            const Spacer(),

            // Main circular counter
            GestureDetector(
              onTap: () => controller.incrementBy(1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 280),
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Theme.of(context).cardTheme.color,
                  boxShadow: [
                    if (state.isListening)
                      BoxShadow(
                        color: AppTheme.emeraldPrimary.withValues(alpha: 0.35),
                        blurRadius: 36,
                        spreadRadius: 4,
                      ),
                    if (state.justHitMilestone)
                      BoxShadow(
                        color: AppTheme.goldAccent.withValues(alpha: 0.45),
                        blurRadius: 42,
                        spreadRadius: 6,
                      ),
                  ],
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 216,
                      height: 216,
                      child: CircularProgressIndicator(
                        value: state.progress == 0 && state.count > 0
                            ? 1.0
                            : state.progress,
                        strokeWidth: 10,
                        strokeCap: StrokeCap.round,
                        backgroundColor: Colors.white.withValues(alpha: 0.08),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          state.justHitMilestone
                              ? AppTheme.goldAccent
                              : AppTheme.emeraldPrimary,
                        ),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          state.activeDhikr.title,
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(
                                color: AppTheme.goldAccent,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${state.count}',
                          style: Theme.of(context)
                              .textTheme
                              .displayLarge
                              ?.copyWith(
                                fontWeight: FontWeight.w800,
                                fontSize: 62,
                              ),
                        ),
                        Text(
                          'الدورة ${state.completedCycles + 1} • الهدف ${state.target}',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: Colors.grey),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Live speech transcript pill
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: Theme.of(context).cardTheme.color,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
              ),
              child: Text(
                state.lastTranscript.isNotEmpty
                    ? 'سمعتك بتقول: "${state.lastTranscript}"'
                    : (state.statusMessage ??
                        'اضغط على زر المايك وسبّح بصوتك بدون لمس الشاشة'),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: state.isListening
                          ? AppTheme.emeraldPrimary
                          : Colors.grey[400],
                    ),
              ),
            ),

            const Spacer(),

            // Hands-free Mic Button
            SizedBox(
              width: double.infinity,
              height: 58,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: state.isListening
                      ? Colors.redAccent
                      : AppTheme.emeraldPrimary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                onPressed: controller.toggleVoiceListening,
                icon: Icon(
                  state.isListening ? Icons.stop_rounded : Icons.mic_rounded,
                  size: 28,
                ),
                label: Text(
                  state.isListening
                      ? 'إيقاف الاستماع'
                      : 'ابدأ التسبيح بالصوت (Hands-Free)',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
          ],
        ),
      ),
    );
  }
}
