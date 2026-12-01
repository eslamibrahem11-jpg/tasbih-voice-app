class DhikrPreset {
  final String id;
  final String title;
  final String subtitle;
  final int defaultTarget;
  final List<String> voiceVariants;

  const DhikrPreset({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.defaultTarget,
    required this.voiceVariants,
  });
}

const List<DhikrPreset> kDefaultDhikrPresets = [
  DhikrPreset(
    id: 'subhanallah',
    title: 'سبحان الله',
    subtitle: 'التسبيح',
    defaultTarget: 33,
    voiceVariants: ['سبحان الله', 'سبحانالله', 'سبحان'],
  ),
  DhikrPreset(
    id: 'alhamdulillah',
    title: 'الحمد لله',
    subtitle: 'التحميد',
    defaultTarget: 33,
    voiceVariants: ['الحمد لله', 'الحمدلله', 'حمد لله'],
  ),
  DhikrPreset(
    id: 'allahuakbar',
    title: 'الله أكبر',
    subtitle: 'التكبير',
    defaultTarget: 33,
    voiceVariants: ['الله اكبر', 'الله اكبر', 'اللهأكبر', 'اكبر'],
  ),
  DhikrPreset(
    id: 'astaghfirullah',
    title: 'أستغفر الله',
    subtitle: 'الاستغفار',
    defaultTarget: 100,
    voiceVariants: ['استغفر الله', 'استغفرالله', 'استغفر'],
  ),
  DhikrPreset(
    id: 'tahlil',
    title: 'لا إله إلا الله',
    subtitle: 'التهليل',
    defaultTarget: 100,
    voiceVariants: ['لا اله الا الله', 'لااله الا الله', 'الا الله'],
  ),
  DhikrPreset(
    id: 'salawat',
    title: 'اللهم صل على محمد',
    subtitle: 'الصلاة على النبي ﷺ',
    defaultTarget: 100,
    voiceVariants: ['اللهم صل علي محمد', 'صلي علي محمد', 'عليه الصلاه والسلام'],
  ),
];
