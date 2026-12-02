class AdhkarItem {
  final String id;
  final Map<String, String> titles;
  final String text;
  final int targetCount;
  final Map<String, String> virtues;

  const AdhkarItem({
    required this.id,
    required this.titles,
    required this.text,
    required this.targetCount,
    required this.virtues,
  });

  String titleFor(String code) => titles[code] ?? titles['en'] ?? titles['ar']!;
  String virtueFor(String code) => virtues[code] ?? virtues['en'] ?? virtues['ar']!;
}

const List<AdhkarItem> kMorningAdhkar = [
  AdhkarItem(
    id: 'm_kursi',
    titles: {'ar': 'آية الكرسي', 'en': 'Ayat Al-Kursi'},
    text: 'اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ ۚ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ ۚ لَهُ مَا فِي السَّمَاوَاتِ وَمَا فِي الْأَرْضِ ۗ مَنْ ذَا الَّذِي يَشْفَعُ عِنْدَهُ إِلَّا بِإِذْنِهِ ۚ يَعْلَمُ مَا بَيْنَ أَيْدِيهِمْ وَمَا خَلْفَهُمْ ۖ وَلَا يُحِيطُونَ بِشَيْءٍ مِنْ عِلْمِهِ إِلَّا بِمَا شَاءَ ۚ وَسِعَ كُرْسِيُّهُ السَّمَاوَاتِ وَالْأَرْضَ ۖ وَلَا يَئُودُهُ حِفْظُهُمَا ۚ وَهُوَ الْعَلِيُّ الْعَظِيمُ.',
    targetCount: 1,
    virtues: {
      'ar': 'من قالها حين يصبح أُجير من الجن حتى يمسي.',
      'en': 'Whoever recites it in the morning is protected until evening.',
    },
  ),
  AdhkarItem(
    id: 'm_ikhlas',
    titles: {'ar': 'سورة الإخلاص', 'en': 'Surah Al-Ikhlas'},
    text: 'قُلْ هُوَ اللَّهُ أَحَدٌ ۝ اللَّهُ الصَّمَدُ ۝ لَمْ يَلِدْ وَلَمْ يُولَدْ ۝ وَلَمْ يَكُنْ لَهُ كُفُوًا أَحَدٌ.',
    targetCount: 3,
    virtues: {
      'ar': 'تعدل ثلث القرآن، ومن قالها مع المعوذتين ثلاثاً حين يصبح كفته من كل شيء.',
      'en': 'Equals a third of the Quran; reciting it 3 times with Al-Falaq & An-Nas suffices against everything.',
    },
  ),
  AdhkarItem(
    id: 'm_falaq',
    titles: {'ar': 'سورة الفلق', 'en': 'Surah Al-Falaq'},
    text: 'قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ ۝ مِنْ شَرِّ مَا خَلَقَ ۝ وَمِنْ شَرِّ غَاسِقٍ إِذَا وَقَبَ ۝ وَمِنْ شَرِّ النَّفَّاثَاتِ فِي الْعُقَدِ ۝ وَمِنْ شَرِّ حَاسِدٍ إِذَا حَسَدَ.',
    targetCount: 3,
    virtues: {
      'ar': 'حصن ووقاية من الحسد والسحر وشرور المخلوقات بإذن الله.',
      'en': 'Protection from envy, harm, and all evil by Allah’s permission.',
    },
  ),
  AdhkarItem(
    id: 'm_nas',
    titles: {'ar': 'سورة الناس', 'en': 'Surah An-Nas'},
    text: 'قُلْ أَعُوذُ بِرَبِّ النَّاسِ ۝ مَلِكِ النَّاسِ ۝ إِلَٰهِ النَّاسِ ۝ مِنْ شَرِّ الْوَسْوَاسِ الْخَنَّاسِ ۝ الَّذِي يُوَسْوِسُ فِي صُدُورِ النَّاسِ ۝ مِنَ الْجِنَّةِ وَالنَّاسِ.',
    targetCount: 3,
    virtues: {
      'ar': 'حفظ من وساوس الشيطان وشرور الإنس والجن.',
      'en': 'Protection from the whispers of Shaytan and harm of mankind and jinn.',
    },
  ),
  AdhkarItem(
    id: 'm_sayyid',
    titles: {'ar': 'سيد الاستغفار', 'en': 'Sayyid Al-Istighfar'},
    text: 'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ بِذَنْبِي فَاغْفِرْ لِي فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ.',
    targetCount: 1,
    virtues: {
      'ar': 'من قالها موقناً بها حين يصبح فمات من يومه دخل الجنة.',
      'en': 'Whoever recites it with conviction in the morning and passes away that day enters Paradise.',
    },
  ),
  AdhkarItem(
    id: 'm_ashhaduk',
    titles: {'ar': 'اللهم إني أصبحت أشهدك', 'en': 'Witnessing Allah’s Oneness'},
    text: 'اللَّهُمَّ إِنِّي أَصْبَحْتُ أُشْهِدُكَ وَأُشْهِدُ حَمَلَةَ عَرْشِكَ، وَمَلَائِكَتَكَ وَجَمِيعَ خَلْقِكَ، أَنَّكَ أَنْتَ اللَّهُ لَا إِلَهَ إِلَّا أَنْتَ وَحْدَكَ لَا شَرِيكَ لَكَ، وَأَنَّ مُحَمَّدًا عَبْدُكَ وَرَسُولُكَ.',
    targetCount: 4,
    virtues: {
      'ar': 'من قالها أربع مرات حين يصبح أعتقه الله من النار.',
      'en': 'Whoever recites it 4 times in the morning, Allah frees them from the Fire.',
    },
  ),
  AdhkarItem(
    id: 'm_afiya',
    titles: {'ar': 'دعاء العفو والعافية والحفظ', 'en': 'Supplication for Well-being & Protection'},
    text: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ الْعَفْوَ وَالْعَافِيَةَ فِي دِينِي وَدُنْيَايَ وَأَهْلِي وَمَالِي، اللَّهُمَّ اسْتُرْ عَوْرَاتِي وَآمِنْ رَوْعَاتِي، اللَّهُمَّ احْفَظْنِي مِنْ بَيْنِ يَدَيَّ وَمِنْ خَلْفِي وَعَنْ يَمِينِي وَعَنْ شِمَالِي وَمِنْ فَوْقِي، وَأَعُوذُ بِعَظَمَتِكَ أَنْ أُغْتَالَ مِنْ تَحْتِي.',
    targetCount: 1,
    virtues: {
      'ar': 'حفظ شامل من جميع الجهات وسؤال للعافية في الدين والدنيا والأهل والمال.',
      'en': 'Comprehensive protection from all directions and well-being in faith, family, and wealth.',
    },
  ),
  AdhkarItem(
    id: 'm_fitra',
    titles: {'ar': 'أصبحنا على فطرة الإسلام', 'en': 'Upon the Fitrah of Islam'},
    text: 'أَصْبَحْنَا عَلَى فِطْرَةِ الْإِسْلَامِ، وَكَلِمَةِ الْإِخْلَاصِ، وَعَلَى دِينِ نَبِيِّنَا مُحَمَّدٍ ﷺ، وَمِلَّةِ أَبِينَا إِبْرَاهِيمَ حَنِيفًا مُسْلِمًا وَمَا كَانَ مِنَ الْمُشْرِكِينَ.',
    targetCount: 1,
    virtues: {
      'ar': 'تجديد للعهد كل صباح على الفطرة السليمة والتوحيد الخالص.',
      'en': 'Renews your morning upon the pure natural faith and sincere monotheism.',
    },
  ),
  AdhkarItem(
    id: 'm_asbahna_mulk',
    titles: {'ar': 'أصبحنا وأصبح الملك لله', 'en': 'Morning Praise & Refuge'},
    text: 'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ وَالْحَمْدُ لِلَّهِ، لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، رَبِّ أَسْأَلُكَ خَيْرَ مَا فِي هَذَا الْيَوْمِ وَخَيْرَ مَا بَعْدَهُ، وَأَعُوذُ بِكَ مِنْ شَرِّ مَا فِي هَذَا الْيَوْمِ وَشَرِّ مَا بَعْدَهُ، رَبِّ أَعُوذُ بِكَ مِنَ الْكَسَلِ وَسُوءِ الْكِبَرِ، رَبِّ أَعُوذُ بِكَ مِنْ عَذَابٍ فِي النَّارِ وَعَذَابٍ فِي الْقَبْرِ.',
    targetCount: 1,
    virtues: {
      'ar': 'دعاء جامع لخير اليوم والاستعاذة من الكسل وشرور الدنيا وعذاب القبر والنار.',
      'en': 'Comprehensive supplication asking for the day’s goodness and refuge from laziness and hardship.',
    },
  ),
  AdhkarItem(
    id: 'm_alim_ghayb',
    titles: {'ar': 'اللهم عالم الغيب والشهادة', 'en': 'Refuge from Evil of Self & Shaytan'},
    text: 'اللَّهُمَّ عَالِمَ الْغَيْبِ وَالشَّهَادَةِ، فَاطِرَ السَّمَوَاتِ وَالْأَرْضِ، رَبَّ كُلِّ شَيْءٍ وَمَلِيكَهُ، أَشْهَدُ أَنْ لَا إِلَهَ إِلَّا أَنْتَ، أَعُوذُ بِكَ مِنْ شَرِّ نَفْسِي وَمِنْ شَرِّ الشَّيْطَانِ وَشِرْكِهِ، وَأَنْ أَقْتَرِفَ عَلَى نَفْسِي سُوءًا أَوْ أَجُرَّهُ إِلَى مُسْلِمٍ.',
    targetCount: 1,
    virtues: {
      'ar': 'وقاية من شر النفس ووساوس الشيطان والوقوع في أذى النفس أو الآخرين.',
      'en': 'Protection from the evil of one’s own soul, Shaytan, and harming oneself or others.',
    },
  ),
  AdhkarItem(
    id: 'm_fath_nasr',
    titles: {'ar': 'سؤال الفتح والنصر والبركة', 'en': 'Asking for Victory, Light & Blessing'},
    text: 'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ رَبِّ الْعَالَمِينَ، اللَّهُمَّ إِنِّي أَسْأَلُكَ خَيْرَ هَذَا الْيَوْمِ: فَتْحَهُ، وَنَصْرَهُ، وَنُورَهُ، وَبَرَكَتَهُ، وَهُدَاهُ، وَأَعُوذُ بِكَ مِنْ شَرِّ مَا فِيهِ وَشَرِّ مَا بَعْدَهُ.',
    targetCount: 1,
    virtues: {
      'ar': 'دعاء مبارك لطلب التوفيق والفتح والنور والبركة والهداية طوال اليوم.',
      'en': 'Seeks opening, success, light, blessing, and guidance throughout the entire day.',
    },
  ),
  AdhkarItem(
    id: 'm_yahayy',
    titles: {'ar': 'يا حي يا قيوم برحمتك أستغيث', 'en': 'Seeking Mercy & Rectification'},
    text: 'يَا حَيُّ يَا قَيُّومُ بِرَحْمَتِكَ أَسْتَغِيثُ، أَصْلِحْ لِي شَأْنِي كُلَّهُ، وَلَا تَكِلْنِي إِلَى نَفْسِي طَرْفَةَ عَيْنٍ.',
    targetCount: 1,
    virtues: {
      'ar': 'وصية النبي ﷺ؛ فيها تفويض الأمر كله لله وإصلاح جميع شؤون الحياة.',
      'en': 'A prophetic advice entrusting all of your affairs to Allah’s mercy and care.',
    },
  ),
  AdhkarItem(
    id: 'm_bismillah',
    titles: {'ar': 'بسم الله الذي لا يضر مع اسمه شيء', 'en': 'In the Name of Allah'},
    text: 'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ.',
    targetCount: 3,
    virtues: {
      'ar': 'من قالها ثلاث مرات صباحاً لم يضره شيء بإذن الله حتى يمسي.',
      'en': 'Reciting it 3 times in the morning protects you from any harm until evening.',
    },
  ),
  AdhkarItem(
    id: 'm_radeet',
    titles: {'ar': 'رضيت بالله رباً', 'en': 'Pleased with Allah as Lord'},
    text: 'رَضِيتُ بِاللَّهِ رَبًّا، وَبِالْإِسْلَامِ دِينًا، وَبِمُحَمَّدٍ ﷺ نَبِيًّا وَرَسُولًا.',
    targetCount: 3,
    virtues: {
      'ar': 'من قالها ثلاثاً حين يصبح كان حقاً على الله أن يرضيه يوم القيامة.',
      'en': 'Whoever recites it 3 times in the morning, Allah will surely please them on the Day of Judgment.',
    },
  ),
  AdhkarItem(
    id: 'm_tahlil_100',
    titles: {'ar': 'التهليل (١٠٠ مرة)', 'en': 'La ilaha illallah (100x)'},
    text: 'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ.',
    targetCount: 100,
    virtues: {
      'ar': 'عدل عشر رقاب، وتُكتب له مئة حسنة، وتُمحى مئة سيئة، وتكون حرزاً له من الشيطان يومه ذلك.',
      'en': 'Reward of freeing 10 slaves, 100 good deeds written, 100 sins erased, and a shield from Shaytan all day.',
    },
  ),
  AdhkarItem(
    id: 'm_subhan_100',
    titles: {'ar': 'سبحان الله وبحمده (١٠٠ مرة)', 'en': 'SubhanAllahi wa Bihamdihi (100x)'},
    text: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ.',
    targetCount: 100,
    virtues: {
      'ar': 'حُطّت خطاياه وإن كانت مثل زبد البحر، ولم يأتِ أحد بأفضل مما جاء به إلا من زاد عليه.',
      'en': 'Your sins are forgiven even if they are like the foam of the sea.',
    },
  ),
];

const List<AdhkarItem> kEveningAdhkar = [
  AdhkarItem(
    id: 'e_amsayna_mulk',
    titles: {'ar': 'أمسينا وأمسى الملك لله', 'en': 'Evening Praise & Refuge'},
    text: 'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ وَالْحَمْدُ لِلَّهِ، لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، رَبِّ أَسْأَلُكَ خَيْرَ مَا فِي هَذِهِ اللَّيْلَةِ وَخَيْرَ مَا بَعْدَهَا، وَأَعُوذُ بِكَ مِنْ شَرِّ مَا فِي هَذِهِ اللَّيْلَةِ وَشَرِّ مَا بَعْدَهَا، رَبِّ أَعُوذُ بِكَ مِنَ الْكَسَلِ وَسُوءِ الْكِبَرِ، رَبِّ أَعُوذُ بِكَ مِنْ عَذَابٍ فِي النَّارِ وَعَذَابٍ فِي الْقَبْرِ.',
    targetCount: 1,
    virtues: {
      'ar': 'دعاء جامع لخير الليلة والاستعاذة من الكسل وشرور الليل وعذاب القبر والنار.',
      'en': 'Comprehensive evening supplication asking for the night’s goodness and refuge from harm.',
    },
  ),
  AdhkarItem(
    id: 'e_kursi',
    titles: {'ar': 'آية الكرسي', 'en': 'Ayat Al-Kursi'},
    text: 'اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ ۚ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ ۚ لَهُ مَا فِي السَّمَاوَاتِ وَمَا فِي الْأَرْضِ ۗ مَنْ ذَا الَّذِي يَشْفَعُ عِنْدَهُ إِلَّا بِإِذْنِهِ ۚ يَعْلَمُ مَا بَيْنَ أَيْدِيهِمْ وَمَا خَلْفَهُمْ ۖ وَلَا يُحِيطُونَ بِشَيْءٍ مِنْ عِلْمِهِ إِلَّا بِمَا شَاءَ ۚ وَسِعَ كُرْسِيُّهُ السَّمَاوَاتِ وَالْأَرْضَ ۖ وَلَا يَئُودُهُ حِفْظُهُمَا ۚ وَهُوَ الْعَلِيُّ الْعَظِيمُ.',
    targetCount: 1,
    virtues: {
      'ar': 'من قالها حين يمسي أُجير من الجن حتى يصبح.',
      'en': 'Whoever recites it in the evening is protected until morning.',
    },
  ),
  AdhkarItem(
    id: 'e_ikhlas',
    titles: {'ar': 'سورة الإخلاص', 'en': 'Surah Al-Ikhlas'},
    text: 'قُلْ هُوَ اللَّهُ أَحَدٌ ۝ اللَّهُ الصَّمَدُ ۝ لَمْ يَلِدْ وَلَمْ يُولَدْ ۝ وَلَمْ يَكُنْ لَهُ كُفُوًا أَحَدٌ.',
    targetCount: 3,
    virtues: {
      'ar': 'تعدل ثلث القرآن، ومن قالها مع المعوذتين ثلاثاً حين يمسي كفته من كل شيء.',
      'en': 'Equals a third of the Quran; reciting it 3 times with Al-Falaq & An-Nas suffices against everything.',
    },
  ),
  AdhkarItem(
    id: 'e_falaq',
    titles: {'ar': 'سورة الفلق', 'en': 'Surah Al-Falaq'},
    text: 'قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ ۝ مِنْ شَرِّ مَا خَلَقَ ۝ وَمِنْ شَرِّ غَاسِقٍ إِذَا وَقَبَ ۝ وَمِنْ شَرِّ النَّفَّاثَاتِ فِي الْعُقَدِ ۝ وَمِنْ شَرِّ حَاسِدٍ إِذَا حَسَدَ.',
    targetCount: 3,
    virtues: {
      'ar': 'حصن ووقاية من الحسد والسحر وشرور الليل والمخلوقات بإذن الله.',
      'en': 'Protection from envy, harm, and darkness of the night by Allah’s permission.',
    },
  ),
  AdhkarItem(
    id: 'e_nas',
    titles: {'ar': 'سورة الناس', 'en': 'Surah An-Nas'},
    text: 'قُلْ أَعُوذُ بِرَبِّ النَّاسِ ۝ مَلِكِ النَّاسِ ۝ إِلَٰهِ النَّاسِ ۝ مِنْ شَرِّ الْوَسْوَاسِ الْخَنَّاسِ ۝ الَّذِي يُوَسْوِسُ فِي صُدُورِ النَّاسِ ۝ مِنَ الْجِنَّةِ وَالنَّاسِ.',
    targetCount: 3,
    virtues: {
      'ar': 'حفظ من وساوس الشيطان وشرور الإنس والجن طوال الليل.',
      'en': 'Protection from the whispers of Shaytan and harm of mankind and jinn.',
    },
  ),
  AdhkarItem(
    id: 'e_sayyid',
    titles: {'ar': 'سيد الاستغفار', 'en': 'Sayyid Al-Istighfar'},
    text: 'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ بِذَنْبِي فَاغْفِرْ لِي فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ.',
    targetCount: 1,
    virtues: {
      'ar': 'من قالها موقناً بها حين يمسي فمات من ليلته دخل الجنة.',
      'en': 'Whoever recites it with conviction in the evening and passes away that night enters Paradise.',
    },
  ),
  AdhkarItem(
    id: 'e_bika_amsayna',
    titles: {'ar': 'اللهم بك أمسينا وبك أصبحنا', 'en': 'By You We Reach Evening'},
    text: 'اللَّهُمَّ بِكَ أَمْسَيْنَا وَبِكَ أَصْبَحْنَا، وَبِكَ نَحْيَا وَبِكَ نَمُوتُ وَإِلَيْكَ الْمَصِيرُ.',
    targetCount: 10,
    virtues: {
      'ar': 'تفويض الأمر والحياة والموت لله وحده مع إقبال المساء.',
      'en': 'Entrusting life, death, and our ultimate return to Allah alone as evening arrives.',
    },
  ),
  AdhkarItem(
    id: 'e_radeet',
    titles: {'ar': 'رضيت بالله رباً', 'en': 'Pleased with Allah as Lord'},
    text: 'رَضِيتُ بِاللَّهِ رَبًّا وَبِالْإِسْلَامِ دِينًا وَبِمُحَمَّدٍ ﷺ نَبِيًّا.',
    targetCount: 3,
    virtues: {
      'ar': 'من قالها ثلاثاً حين يمسي كان حقاً على الله أن يرضيه يوم القيامة.',
      'en': 'Whoever recites it 3 times in the evening, Allah will surely please them on the Day of Judgment.',
    },
  ),
  AdhkarItem(
    id: 'e_hasbi',
    titles: {'ar': 'حسبي الله لا إله إلا هو', 'en': 'Allah is Sufficient for Me'},
    text: 'حَسْبِيَ اللَّهُ لَا إِلَهَ إِلَّا هُوَ عَلَيْهِ تَوَكَّلْتُ وَهُوَ رَبُّ الْعَرْشِ الْعَظِيمِ.',
    targetCount: 7,
    virtues: {
      'ar': 'من قالها حين يمسي سبع مرات كفاه الله ما أهمّه من أمر الدنيا والآخرة.',
      'en': 'Reciting it 7 times in the evening suffices you against all worries of this world and the Hereafter.',
    },
  ),
  AdhkarItem(
    id: 'e_astaghfir',
    titles: {'ar': 'أستغفر الله وأتوب إليه', 'en': 'Seeking Forgiveness'},
    text: 'أَسْتَغْفِرُ اللَّهَ وَأَتُوبُ إِلَيْهِ.',
    targetCount: 3,
    virtues: {
      'ar': 'سبب لمغفرة الذنوب وانشراح الصدر وتفريج الكروب.',
      'en': 'A means for forgiveness of sins, peace of heart, and relief from distress.',
    },
  ),
  AdhkarItem(
    id: 'e_subhan_100',
    titles: {'ar': 'سبحان الله وبحمده (١٠٠ مرة)', 'en': 'SubhanAllahi wa Bihamdihi (100x)'},
    text: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ.',
    targetCount: 100,
    virtues: {
      'ar': 'حُطّت خطاياه وإن كانت مثل زبد البحر، ولم يأتِ أحد يوم القيامة بأفضل مما جاء به إلا من زاد عليه.',
      'en': 'Your sins are forgiven even if they are like the foam of the sea.',
    },
  ),
  AdhkarItem(
    id: 'e_tahlil_100',
    titles: {'ar': 'التهليل (١٠٠ مرة)', 'en': 'La ilaha illallah (100x)'},
    text: 'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ.',
    targetCount: 100,
    virtues: {
      'ar': 'عدل عشر رقاب، وتُكتب له مئة حسنة، وتُمحى مئة سيئة، وحرز من الشيطان.',
      'en': 'Reward of freeing 10 slaves, 100 good deeds written, 100 sins erased, and protection from Shaytan.',
    },
  ),
];
