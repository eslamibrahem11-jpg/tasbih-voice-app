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
    titles: {
      'ar': 'آية الكرسي', 'en': 'Ayat Al-Kursi', 'fr': 'Verset du Trône',
      'tr': 'Ayetel Kürsi', 'id': 'Ayat Kursi', 'ur': 'آیت الکرسی', 'es': 'Aleya del Trono',
    },
    text: 'اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ ۚ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ ۚ لَهُ مَا فِي السَّمَاوَاتِ وَمَا فِي الْأَرْضِ ۗ مَنْ ذَا الَّذِي يَشْفَعُ عِنْدَهُ إِلَّا بِإِذْنِهِ ۚ يَعْلَمُ مَا بَيْنَ أَيْدِيهِمْ وَمَا خَلْفَهُمْ ۖ وَلَا يُحِيطُونَ بِشَيْءٍ مِنْ عِلْمِهِ إِلَّا بِمَا شَاءَ ۚ وَسِعَ كُرْسِيُّهُ السَّمَاوَاتِ وَالْأَرْضَ ۖ وَلَا يَئُودُهُ حِفْظُهُمَا ۚ وَهُوَ الْعَلِيُّ الْعَظِيمُ.',
    targetCount: 1,
    virtues: {
      'ar': 'من قالها حين يصبح أُجير من الجن حتى يمسي.',
      'en': 'Whoever recites it in the morning is protected from harm until evening.',
      'fr': 'Celui qui la récite le matin est protégé jusqu’au soir.',
      'tr': 'Sabah okuyan akşama kadar kötülüklerden korunur.',
      'id': 'Barang siapa membacanya di pagi hari akan dilindungi hingga petang.',
      'ur': 'جو صبح کے وقت پڑھے شام تک حفاظت میں رہتا ہے۔',
      'es': 'Quien la recita por la mañana queda protegido hasta la tarde.',
    },
  ),
  AdhkarItem(
    id: 'm_ikhlas',
    titles: {
      'ar': 'سورة الإخلاص والمعوذتين', 'en': 'Al-Ikhlas, Al-Falaq & An-Nas',
      'fr': 'Al-Ikhlas, Al-Falaq & An-Nas', 'tr': 'İhlas, Felak ve Nas Sureleri',
      'id': 'Al-Ikhlas, Al-Falaq & An-Nas', 'ur': 'اخلاص، فلق اور ناس', 'es': 'Al-Ikhlas, Al-Falaq y An-Nas',
    },
    text: 'قُلْ هُوَ اللَّهُ أَحَدٌ... • قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ... • قُلْ أَعُوذُ بِرَبِّ النَّاسِ...',
    targetCount: 3,
    virtues: {
      'ar': 'من قالها ثلاث مرات حين يصبح وحين يمسي كفته من كل شيء.',
      'en': 'Reciting them 3 times morning and evening suffices you against everything.',
      'fr': 'Les réciter 3 fois matin et soir suffit comme protection contre tout.',
      'tr': 'Sabah ve akşam 3 kez okumak her şeye karşı yeterlidir.',
      'id': 'Membacanya 3 kali pagi dan petang mencukupimu dari segala sesuatu.',
      'ur': 'صبح و شام 3 بار پڑھنا ہر چیز سے کافی ہو جاتا ہے۔',
      'es': 'Recitarlas 3 veces mañana y tarde te basta contra todo mal.',
    },
  ),
  AdhkarItem(
    id: 'm_sayyid',
    titles: {
      'ar': 'سيد الاستغفار', 'en': 'Sayyid Al-Istighfar (Master of Forgiveness)',
      'fr': 'Maître de la demande de pardon', 'tr': 'Seyyidü’l-İstiğfar',
      'id': 'Sayyidul Istighfar', 'ur': 'سید الاستغفار', 'es': 'Súplica Suprema de Perdón',
    },
    text: 'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ بِذَنْبِي فَاغْفِرْ لِي فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنْتَ.',
    targetCount: 1,
    virtues: {
      'ar': 'من قالها موقناً بها حين يصبح فمات من يومه دخل الجنة.',
      'en': 'Whoever recites it with conviction in the morning and passes away that day enters Paradise.',
      'fr': 'Quiconque la récite avec certitude le matin et décède ce jour-là entrera au Paradis.',
      'tr': 'İnanarak sabah okuyan ve o gün vefat eden cennete girer.',
      'id': 'Barang siapa membacanya dengan yakin di pagi hari lalu wafat hari itu, ia masuk surga.',
      'ur': 'جو یقین کے ساتھ صبح پڑھے اور اسی دن وفات پا جائے تو جنت میں جائے گا۔',
      'es': 'Quien la recita con convicción por la mañana y fallece ese día entrará al Paraíso.',
    },
  ),
  AdhkarItem(
    id: 'm_bismillah',
    titles: {
      'ar': 'بسم الله الذي لا يضر مع اسمه شيء', 'en': 'In the Name of Allah (Protection)',
      'fr': 'Au nom d’Allah (Protection)', 'tr': 'Bismillahillezi Duası',
      'id': 'Bismillahilladzi La Yadhurru', 'ur': 'حفاظت کی دعا', 'es': 'En el Nombre de Allah (Protección)',
    },
    text: 'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ.',
    targetCount: 3,
    virtues: {
      'ar': 'لم يضره شيء بإذن الله.',
      'en': 'Nothing will harm you by Allah’s permission.',
      'fr': 'Rien ne vous nuira avec la permission d’Allah.',
      'tr': 'Allah'ın izniyle hiçbir şey zarar veremez.',
      'id': 'Tidak ada sesuatu pun yang dapat membahayakanmu atas izin Allah.',
      'ur': 'اللہ کے حکم سے کوئی چیز نقصان نہیں پہنچائے گی۔',
      'es': 'Nada te hará daño con el permiso de Allah.',
    },
  ),
  AdhkarItem(
    id: 'm_hasbi',
    titles: {
      'ar': 'حسبي الله لا إله إلا هو', 'en': 'Allah is Sufficient for Me',
      'fr': 'Allah me suffit', 'tr': 'Hasbiyallahu Duası',
      'id': 'Hasbiyallahu La Ilaha Illa Huwa', 'ur': 'حسبی اللہ', 'es': 'Allah me Basta',
    },
    text: 'حَسْبِيَ اللَّهُ لَا إِلَهَ إِلَّا هُوَ عَلَيْهِ تَوَكَّلْتُ وَهُوَ رَبُّ الْعَرْشِ الْعَظِيمِ.',
    targetCount: 7,
    virtues: {
      'ar': 'كفاه الله ما أهمّه من أمر الدنيا والآخرة.',
      'en': 'Allah will suffice you regarding all worries of this world and the Hereafter.',
      'fr': 'Allah vous suffira face à tous les soucis de ce monde et de l’au-delà.',
      'tr': 'Allah dünya ve ahiret sıkıntılarına karşı ona yeter.',
      'id': 'Allah akan mencukupkan segala urusan dunia dan akhiratnya.',
      'ur': 'اللہ دنیا اور آخرت کے تمام غموں سے کافی ہو جائے گا۔',
      'es': 'Allah te bastará para todas las preocupaciones de esta vida y la otra.',
    },
  ),
  AdhkarItem(
    id: 'm_subhan',
    titles: {
      'ar': 'سبحان الله وبحمده', 'en': 'SubhanAllahi wa Bihamdihi',
      'fr': 'SubhanAllahi wa Bihamdihi', 'tr': 'Sübhanallahi ve Bihamdihi',
      'id': 'Subhanallahi wa Bihamdihi', 'ur': 'سبحان اللہ وبحمدہ', 'es': 'SubhanAllahi wa Bihamdihi',
    },
    text: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ.',
    targetCount: 100,
    virtues: {
      'ar': 'حُطّت خطاياه وإن كانت مثل زبد البحر.',
      'en': 'Your sins are forgiven even if they are like the foam of the sea.',
      'fr': 'Vos péchés sont pardonnés même s'ils sont aussi nombreux que l’écume de la mer.',
      'tr': 'Günahları deniz köpüğü kadar olsa bile bağışlanır.',
      'id': 'Dosa-dosanya diampuni meski sebanyak buih di lautan.',
      'ur': 'گناہ معاف کر دیے جاتے ہیں چاہے سمندر کی جھاگ کے برابر ہوں۔',
      'es': 'Tus pecados son perdonados aunque sean como la espuma del mar.',
    },
  ),
];

const List<AdhkarItem> kEveningAdhkar = kMorningAdhkar;
