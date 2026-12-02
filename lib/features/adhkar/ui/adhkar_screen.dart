import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/services/haptic_service.dart';
import '../../../core/theme/app_theme.dart';
import '../data/adhkar_data.dart';

class AdhkarScreen extends ConsumerStatefulWidget {
  const AdhkarScreen({super.key});

  @override
  ConsumerState<AdhkarScreen> createState() => _AdhkarScreenState();
}

class _AdhkarScreenState extends ConsumerState<AdhkarScreen> {
  bool _isMorning = DateTime.now().hour < 15;
  final Map<String, int> _counts = {};

  List<AdhkarItem> get _items => _isMorning ? kMorningAdhkar : kEveningAdhkar;

  int _completedCount() =>
      _items.where((item) => (_counts[item.id] ?? 0) >= item.targetCount).length;

  Future<void> _tapItem(AdhkarItem item) async {
    final current = _counts[item.id] ?? 0;
    if (current >= item.targetCount) return;
    final next = current + 1;
    setState(() => _counts[item.id] = next);
    if (next == item.targetCount) {
      await HapticService.onMilestoneReached();
    } else {
      await HapticService.onSingleTasbih();
    }
  }

  void _resetAll() {
    setState(() {
      for (final item in _items) {
        _counts[item.id] = 0;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final theme = ref.watch(themeControllerProvider);
    final done = _completedCount();
    final total = _items.length;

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
                  S.tr(lang, 'adhkar_title'),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                IconButton(
                  onPressed: _resetAll,
                  icon: const Icon(Icons.refresh_rounded),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<bool>(
                segments: [
                  ButtonSegment(
                    value: true,
                    icon: const Icon(Icons.wb_sunny_outlined),
                    label: Text(S.tr(lang, 'adhkar_morning')),
                  ),
                  ButtonSegment(
                    value: false,
                    icon: const Icon(Icons.nights_stay_outlined),
                    label: Text(S.tr(lang, 'adhkar_evening')),
                  ),
                ],
                selected: {_isMorning},
                onSelectionChanged: (s) => setState(() => _isMorning = s.first),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '$done / $total',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: theme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Text(
                  '${((done / total) * 100).round()}%',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: theme.accent,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: done / total,
                minHeight: 8,
                backgroundColor: Colors.white.withValues(alpha: 0.08),
                valueColor: AlwaysStoppedAnimation(theme.primary),
              ),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: ListView.builder(
                itemCount: _items.length,
                itemBuilder: (context, index) {
                  final item = _items[index];
                  final count = _counts[item.id] ?? 0;
                  final isDone = count >= item.targetCount;

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    color: isDone ? theme.primary.withValues(alpha: 0.14) : null,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(24),
                      onTap: () => _tapItem(item),
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    item.titleFor(lang.code),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                          color: theme.accent,
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isDone
                                        ? theme.primary
                                        : Colors.white.withValues(alpha: 0.08),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Text(
                                    isDone
                                        ? S.tr(lang, 'done_badge')
                                        : '$count / ${item.targetCount}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: isDone ? Colors.white : theme.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Directionality(
                              textDirection: TextDirection.rtl,
                              child: Text(
                                item.text,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.copyWith(height: 1.75),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              item.virtueFor(lang.code),
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    ),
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
