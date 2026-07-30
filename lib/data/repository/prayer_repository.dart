import '../../data/models/dua_model.dart';

class PrayerRepository {
  // Pre-loaded Hadiths
  final List<Map<String, String>> _hadiths = [
    {
      'arabic':
          'إِنَّ أَوَّلَ مَا يُحَاسَبُ بِهِ الْعَبْدُ يَوْمَ الْقِيَامَةِ مِنْ عَمَلِهِ صَلَاتُهُ',
      'english':
          'The first thing for which a person will be brought to account on the Day of Resurrection will be their prayer.',
      'reference': 'Sunan an-Nasa\'i 465',
    },
    {
      'arabic':
          'مَنْ سَلَكَ طَرِيقًا يَلْتَمِسُ فِيهِ عِلْمًا سَهَّلَ اللَّهُ لَهُ بِهِ طَرِيقًا إِلَى الْجَنَّةِ',
      'english':
          'Whoever takes a path upon which to seek knowledge, Allah will make the path to Paradise easy for them.',
      'reference': 'Sahih Muslim 2699',
    },
    {
      'arabic': 'الدُّعَاءُ هُوَ الْعِبَادَةُ',
      'english': 'Supplication (Dua) is the essence of worship.',
      'reference': 'Sunan Abi Dawud 1479',
    },
    {
      'arabic': 'لاَ يَشْكُرُ اللَّهَ مَنْ لاَ يَشْكُرُ النَّاسَ',
      'english': 'He who does not thank people, does not thank Allah.',
      'reference': 'Sunan Abi Dawud 4811',
    },
    {
      'arabic': 'خَيْرُكُمْ مَنْ تَعَلَّمَ الْقُرْآنَ وَعَلَّمَهُ',
      'english':
          'The best among you are those who learn the Qur\'an and teach it.',
      'reference': 'Sahih al-Bukhari 5027',
    },
  ];

  // Pre-loaded Duas
  final List<DuaModel> _duas = [
    // Sleeping & Waking Up
    DuaModel(
      id: 's1',
      title: 'Dua Before Sleeping',
      categoryKey: 'dua_sleeping',
      arabic: 'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا',
      transliteration: 'Bismika Allahumma amutu wa-ahya.',
      translation: 'In Your name, O Allah, I die and I live.',
      reference: 'Sahih al-Bukhari 6324',
    ),
    DuaModel(
      id: 's2',
      title: 'Dua Upon Waking Up',
      categoryKey: 'dua_sleeping',
      arabic:
          'الْحَمْدُ لِلَّهِ الَّذِي أَحْيَانَا بَعْدَ مَا أَمَاتَنَا وَإِلَيْهِ النُّشُورُ',
      transliteration:
          'Alhamdu lillahil-ladhi ahyana ba\'da ma amatana wa ilaihin-nushur.',
      translation:
          'All praise is for Allah who gave us life after having taken it from us, and unto Him is the resurrection.',
      reference: 'Sahih al-Bukhari 6312',
    ),
    DuaModel(
      id: 's3',
      title: 'Dua If You Turn Over During the Night',
      categoryKey: 'dua_sleeping',
      arabic:
          'لَا إِلَهَ إِلَّا اللَّهُ الْوَاحِدُ الْقَهَّارُ، رَبُّ السَّمَاوَاتِ وَالْأَرْضِ وَمَا بَيْنَهُمَا الْعَزِيزُ الْغَفَّارُ',
      transliteration:
          'La ilaha illallahul-Wahidul-Qahhar, Rabbus-samawati wal-ardi wa ma bainahumal-Azizul-Ghaffar.',
      translation:
          'There is no deity except Allah, the One, the Subduer, Lord of the heavens and the earth.',
      reference: 'Al-Hakim 1/540',
    ),

    // Toilet & Bathroom
    DuaModel(
      id: 'tl1',
      title: 'Dua Before Entering the Toilet',
      categoryKey: 'dua_toilet',
      arabic: 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْخُبُثِ وَالْخَبَائِثِ',
      transliteration:
          'Allahumma inni a\'udhu bika minal-khubuthi wal-khaba\'ith.',
      translation:
          'O Allah, I seek refuge with You from all evil and evil spirits.',
      reference: 'Sahih al-Bukhari 142',
    ),
    DuaModel(
      id: 'tl2',
      title: 'Dua After Leaving the Toilet',
      categoryKey: 'dua_toilet',
      arabic: 'غُفْرَانَكَ',
      transliteration: 'Ghufranaka.',
      translation: 'I seek Your forgiveness.',
      reference: 'Sunan Abi Dawud 30',
    ),

    // Morning & Evening
    DuaModel(
      id: 'm1',
      title: 'Morning Supplication of Sovereignty',
      categoryKey: 'dua_morning',
      arabic: 'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ',
      transliteration: 'Asbahna wa-asbahal-mulku lillah, wal-hamdu lillah.',
      translation:
          'We have entered a new day and with it all sovereignty belongs to Allah, and all praise is for Allah.',
      reference: 'Sahih Muslim 2723',
    ),
    DuaModel(
      id: 'm2',
      title: 'Sayyidul Istighfar (The Master Supplication for Forgiveness)',
      categoryKey: 'dua_morning',
      arabic:
          'اللَّهُمَّ أَنْتَ رَبِّي لَا إِلَهَ إِلَّا أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ',
      transliteration:
          'Allahumma anta Rabbi la ilaha illa anta, khalaqtani wa ana \'abduka...',
      translation:
          'O Allah, You are my Lord, there is no god but You. You created me and I am Your servant...',
      reference: 'Sahih al-Bukhari 6306',
    ),
    DuaModel(
      id: 'e1',
      title: 'Evening Supplication of Gratitude',
      categoryKey: 'dua_evening',
      arabic: 'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ وَالْحَمْدُ لِلَّهِ',
      transliteration: 'Amsayna wa-amsal-mulku lillah, wal-hamdu lillah.',
      translation:
          'We have entered the evening and with it all sovereignty belongs to Allah, and all praise is for Allah.',
      reference: 'Sahih Muslim 2723',
    ),
    DuaModel(
      id: 'e2',
      title: 'Evening Protection Supplication',
      categoryKey: 'dua_evening',
      arabic: 'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ',
      transliteration:
          'A\'udhu bi-kalimatillahit-tammati min sharri ma khalaq.',
      translation:
          'I seek refuge in the Perfect Words of Allah from the evil of what He has created.',
      reference: 'Sahih Muslim 2709',
    ),

    // Food & Drinks
    DuaModel(
      id: 'et1',
      title: 'Dua Before Eating',
      categoryKey: 'dua_eating',
      arabic: 'بِسْمِ اللَّهِ وَعَلَى بَرَكَةِ اللَّهِ',
      transliteration: 'Bismillahi wa \'ala barakatillah.',
      translation: 'In the name of Allah and with the blessings of Allah.',
      reference: 'Al-Hakim',
    ),
    DuaModel(
      id: 'et2',
      title: 'If You Forget Bismillah Before Eating',
      categoryKey: 'dua_eating',
      arabic: 'بِسْمِ اللَّهِ فِي أَوَّلِهِ وَآخِرِهِ',
      transliteration: 'Bismillahi fi awwalihi wa akhirih.',
      translation: 'In the name of Allah at its beginning and its end.',
      reference: 'Sunan Abi Dawud 3767',
    ),
    DuaModel(
      id: 'et3',
      title: 'Dua After Finishing a Meal',
      categoryKey: 'dua_eating',
      arabic:
          'الْحَمْدُ لِلَّهِ الَّذِي أَطْعَمَنَا وَسَقَانَا وَجَعَلَنَا مُسْلِمِينَ',
      transliteration:
          'Alhamdu lillahil-ladhi at\'amana wa saqana wa ja\'alana muslimin.',
      translation:
          'Praise be to Allah Who has fed us and given us drink and made us Muslims.',
      reference: 'Sunan Abi Dawud 3850',
    ),
    DuaModel(
      id: 'et4',
      title: 'Dua Upon Breaking Fast (Iftar)',
      categoryKey: 'dua_eating',
      arabic:
          'ذَهَبَ الظَّمَأُ وَابْتَلَّتِ الْعُرُوقُ وَثَبَتَ الْأَجْرُ إِنْ شَاءَ اللَّهُ',
      transliteration:
          'Dhahabadh-dhama\'u wabtallatil-\'uruqu wa thabatal-ajru in sha\'Allah.',
      translation:
          'The thirst is gone, the veins are moistened, and the reward is confirmed, if Allah wills.',
      reference: 'Sunan Abi Dawud 2357',
    ),

    // Dressing & Clothes
    DuaModel(
      id: 'dr1',
      title: 'Dua When Putting On New Clothes',
      categoryKey: 'dua_daily',
      arabic:
          'الْحَمْدُ لِلَّهِ الَّذِي كَسَانِي هَذَا وَرَزَقَنِيهِ مِنْ غَيْرِ حَوْلٍ مِنِّي وَلَا قُوَّةٍ',
      transliteration:
          'Alhamdu lillahil-ladhi kasani hadha wa razaqanihi min ghairi haulin minni wa la quwwah.',
      translation:
          'Praise be to Allah who has clothed me with this garment and provided it for me without any might or power from myself.',
      reference: 'Sunan Abi Dawud 4023',
    ),

    // Travel & Vehicle
    DuaModel(
      id: 't1',
      title: 'Dua Upon Mounting a Vehicle / Travel',
      categoryKey: 'dua_travel',
      arabic:
          'سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَذَا وَمَا كُنَّا لَهُ مُقْرِنِينَ وَإِنَّا إِلَى رَبِّنَا لَمُنْقَلِبُونَ',
      transliteration:
          'Subhanal-ladhi sakh-khara lana hadha wa ma kunna lahu muqrinin wa inna ila Rabbina lamunqalibun.',
      translation:
          'Glory is to Him Who has subjected this to us, whereas we were not able to do it ourselves, and to our Lord we shall return.',
      reference: 'Surah Az-Zukhruf 13-14',
    ),
    DuaModel(
      id: 't2',
      title: 'Dua Upon Leaving Home',
      categoryKey: 'dua_travel',
      arabic:
          'بِسْمِ اللَّهِ تَوَكَّلْتُ عَلَى اللَّهِ، وَلَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
      transliteration:
          'Bismillahi tawakkaltu \'alallah, wa la haula wa la quwwata illa billah.',
      translation:
          'In the name of Allah, I place my trust in Allah. There is no power nor might except with Allah.',
      reference: 'Sunan Abi Dawud 5095',
    ),
    DuaModel(
      id: 't3',
      title: 'Dua Upon Entering Home',
      categoryKey: 'dua_travel',
      arabic:
          'بِسْمِ اللَّهِ وَلَجْنَا، وَبِسْمِ اللَّهِ خَرَجْنَا، وَعَلَى رَبِّنَا تَوَكَّلْنَا',
      transliteration:
          'Bismillahi walajna, wa bismillahi kharajna, wa \'ala Rabbina tawakkalna.',
      translation:
          'In the name of Allah we enter, in the name of Allah we leave, and upon our Lord we place our trust.',
      reference: 'Sunan Abi Dawud 5096',
    ),

    // Mosque & Prayer
    DuaModel(
      id: 'mq1',
      title: 'Dua Upon Entering the Mosque',
      categoryKey: 'dua_prayer',
      arabic: 'اللَّهُمَّ افْتَحْ لِي أَبْوَابَ رَحْمَتِكَ',
      transliteration: 'Allahumma-ftah li abwaba rahmatik.',
      translation: 'O Allah, open for me the doors of Your mercy.',
      reference: 'Sahih Muslim 713',
    ),
    DuaModel(
      id: 'mq2',
      title: 'Dua Upon Leaving the Mosque',
      categoryKey: 'dua_prayer',
      arabic: 'اللَّهُمَّ إِنِّي أَسْأَلُكَ مِنْ فَضْلِكَ',
      transliteration: 'Allahumma inni as\'aluka min fadlik.',
      translation: 'O Allah, I ask You from Your bounty.',
      reference: 'Sahih Muslim 713',
    ),
    DuaModel(
      id: 'mq3',
      title: 'Dua After Adhan (Call to Prayer)',
      categoryKey: 'dua_prayer',
      arabic:
          'اللَّهُمَّ رَبَّ هَذِهِ الدَّعْوَةِ التَّامَّةِ وَالصَّلَاةِ الْقَائِمَةِ آتِ مُحَمَّدًا الْوَسِيلَةَ وَالْفَضِيلَةَ',
      transliteration:
          'Allahumma Rabba hadhihid-da\'watit-tammah was-salatil-qa\'imah, ati Muhammadanil-wasilata wal-fadilah...',
      translation:
          'O Allah, Lord of this perfect call and established prayer, grant Muhammad the intercession and favor...',
      reference: 'Sahih al-Bukhari 614',
    ),

    // Protection & Safety
    DuaModel(
      id: 'p1',
      title: 'Dua for Total Protection from Harm',
      categoryKey: 'dua_protection',
      arabic:
          'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ',
      transliteration:
          'Bismillahil-ladhi la yadurru ma\'as-mihi shay\'un fil-ardi wa la fis-sama\'i wa Huwas-Sami\'ul-\'Alim.',
      translation:
          'In the name of Allah, with Whose name nothing can cause harm on earth or in the heaven, and He is the All-Hearing, All-Knowing.',
      reference: 'Sunan Abi Dawud 5088',
    ),
    DuaModel(
      id: 'p2',
      title: 'Dua for Relief from Distress and Anxiety',
      categoryKey: 'dua_protection',
      arabic:
          'لَا إِلَهَ إِلَّا أَنْتَ سُبْحَانَكَ إِنِّي كُنْتُ مِنَ الظَّالِمِينَ',
      transliteration: 'La ilaha illa Anta Subhanaka inni kuntu minaz-zalamin.',
      translation:
          'There is no deity except You; exalted are You. Indeed, I have been of the wrongdoers.',
      reference: 'Surah Al-Anbiya 87',
    ),

    // Health & Healing
    DuaModel(
      id: 'sk1',
      title: 'Dua When Visiting the Sick / For Healing',
      categoryKey: 'dua_sickness',
      arabic:
          'أَذْهِبِ الْبَاسَ رَبَّ النَّاسِ وَاشْفِ أَنْتَ الشَّافِي لَا شِفَاءَ إِلَّا شِفَاؤُكَ',
      transliteration:
          'Adhibil-bas Rabban-nas washfi Antash-Shafi la shifa\'a illa shifa\'uk.',
      translation:
          'Remove the disease, O Lord of the people! Cure, for You are the Curer; there is no cure except Your cure.',
      reference: 'Sahih al-Bukhari 5675',
    ),
    DuaModel(
      id: 'sk2',
      title: 'Dua When Feeling Pain in the Body',
      categoryKey: 'dua_sickness',
      arabic:
          'أَعُوذُ بِاللَّهِ وَقُدْرَتِهِ مِنْ شَرِّ مَا أَجِدُ وَأُحَاذِرُ',
      transliteration:
          'A\'udhu billahi wa qudratihi min sharri ma ajidu wa uhadhir.',
      translation:
          'I seek refuge in Allah and His Power from the evil of what I feel and fear.',
      reference: 'Sahih Muslim 2202',
    ),

    // Family & Parents
    DuaModel(
      id: 'pr1',
      title: 'Dua for Parents',
      categoryKey: 'dua_parents',
      arabic: 'رَّبِّ ارْحَمْهُمَا كَمَا رَبَّيَانِي صَغِيرًا',
      transliteration: 'Rabbi irhamhuma kama rabbayani saghira.',
      translation:
          'My Lord, have mercy upon them both as they brought me up when I was small.',
      reference: 'Surah Al-Isra 24',
    ),
    DuaModel(
      id: 'c1',
      title: 'Dua for Righteous Spouse and Offspring',
      categoryKey: 'dua_children',
      arabic:
          'رَبَّنَا هَبْ لَنَا مِنْ أَزْوَاجِنَا وَذُرِّيَّاتِنَا قُرَّةَ أَعْيُنٍ وَاجْعَلْنَا لِلْمُتَّقِينَ إِمَامًا',
      transliteration:
          'Rabbana hab lana min azwajina wa dhurriyyatina qurrata a\'yunin waj\'alna lil-muttaqina imama.',
      translation:
          'Our Lord, grant us from among our wives and offspring comfort to our eyes and make us a leader for the righteous.',
      reference: 'Surah Al-Furqan 74',
    ),

    // Weather & Rain
    DuaModel(
      id: 'r1',
      title: 'Dua When Rain Falls',
      categoryKey: 'dua_rain',
      arabic: 'اللَّهُمَّ صَيِّبًا نَافِعًا',
      transliteration: 'Allahumma sayyiban nafi\'a.',
      translation: 'O Allah, make it a beneficial rain.',
      reference: 'Sahih al-Bukhari 1032',
    ),
    DuaModel(
      id: 'r2',
      title: 'Dua When Hearing Thunder',
      categoryKey: 'dua_rain',
      arabic:
          'سُبْحَانَ الَّذِي يُسَبِّحُ الرَّعْدُ بِحَمْدِهِ وَالْمَلَائِكَةُ مِنْ خِيفَتِهِ',
      transliteration:
          'Subhanal-ladhi yusabbihur-ra\'du bihamdihi wal-mala\'ikatu min khifatih.',
      translation:
          'Glory is to Him Whom thunder praises with His praise, and the angels from fear of Him.',
      reference: 'Muwatta Malik 1801',
    ),
  ];

  /// Get Hadith of the day based on the calendar day of the year
  Map<String, String> getHadithOfTheDay() {
    final dayOfYear = DateTime.now()
        .difference(DateTime(DateTime.now().year, 1, 1))
        .inDays;
    final index = dayOfYear % _hadiths.length;
    return _hadiths[index];
  }

  /// Get Dua of the day
  DuaModel getDuaOfTheDay() {
    final dayOfYear = DateTime.now()
        .difference(DateTime(DateTime.now().year, 1, 1))
        .inDays;
    final index = dayOfYear % _duas.length;
    return _duas[index];
  }

  /// Get all pre-loaded Duas
  List<DuaModel> getDuas() => _duas;
}
