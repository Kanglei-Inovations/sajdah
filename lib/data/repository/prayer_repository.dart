import '../../data/models/dua_model.dart';

class PrayerRepository {
  // Pre-loaded Hadiths
  final List<Map<String, String>> _hadiths = [
    {
      'arabic': 'إِنَّ أَوَّلَ مَا يُحَاسَبُ بِهِ الْعَبْدُ يَوْمَ الْقِيَامَةِ مِنْ عَمَلِهِ صَلَاتُهُ',
      'english': 'The first thing for which a person will be brought to account on the Day of Resurrection will be their prayer.',
      'reference': 'Sunan an-Nasa\'i 465'
    },
    {
      'arabic': 'مَنْ سَلَكَ طَرِيقًا يَلْتَمِسُ فِيهِ عِلْمًا سَهَّلَ اللَّهُ لَهُ بِهِ طَرِيقًا إِلَى الْجَنَّةِ',
      'english': 'Whoever takes a path upon which to seek knowledge, Allah will make the path to Paradise easy for them.',
      'reference': 'Sahih Muslim 2699'
    },
    {
      'arabic': 'الدُّعَاءُ هُوَ الْعِبَادَةُ',
      'english': 'Supplication (Dua) is the essence of worship.',
      'reference': 'Sunan Abi Dawud 1479'
    },
    {
      'arabic': 'لاَ يَشْكُرُ اللَّهَ مَنْ لاَ يَشْكُرُ النَّاسَ',
      'english': 'He who does not thank people, does not thank Allah.',
      'reference': 'Sunan Abi Dawud 4811'
    },
    {
      'arabic': 'خَيْرُكُمْ مَنْ تَعَلَّمَ الْقُرْآنَ وَعَلَّمَهُ',
      'english': 'The best among you are those who learn the Qur\'an and teach it.',
      'reference': 'Sahih al-Bukhari 5027'
    }
  ];

  // Pre-loaded Duas
  final List<DuaModel> _duas = [
    // Morning
    DuaModel(
      id: 'm1',
      categoryKey: 'dua_morning',
      arabic: 'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ',
      transliteration: 'Asbahna wa-asbahal-mulku lillah, wal-hamdu lillah.',
      translation: 'We have entered a new day and with it all sovereignty belongs to Allah, and all praise is for Allah.',
      reference: 'Sahih Muslim 2723',
    ),
    // Evening
    DuaModel(
      id: 'e1',
      categoryKey: 'dua_evening',
      arabic: 'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ وَالْحَمْدُ لِلَّهِ',
      transliteration: 'Amsayna wa-amsal-mulku lillah, wal-hamdu lillah.',
      translation: 'We have entered the evening and with it all sovereignty belongs to Allah, and all praise is for Allah.',
      reference: 'Sahih Muslim 2723',
    ),
    // Sleeping
    DuaModel(
      id: 's1',
      categoryKey: 'dua_sleeping',
      arabic: 'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا',
      transliteration: 'Bismika Allahumma amutu wa-ahya.',
      translation: 'In Your name, O Allah, I die and I live.',
      reference: 'Sahih al-Bukhari 6324',
    ),
    // Travel
    DuaModel(
      id: 't1',
      categoryKey: 'dua_travel',
      arabic: 'سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَذَا وَمَا كُنَّا لَهُ مُقْرِنِينَ',
      transliteration: 'Subhanal-ladhi sakh-khara lana hadha wa ma kunna lahu muqrinin.',
      translation: 'Glory is to Him Who has subjected this to us, whereas we were not able to do it themselves.',
      reference: 'Surah Az-Zukhruf 13-14',
    ),
    // Eating
    DuaModel(
      id: 'et1',
      categoryKey: 'dua_eating',
      arabic: 'بِسْمِ اللَّهِ وَعَلَى بَرَكَةِ اللَّهِ',
      transliteration: 'Bismillahi wa \'ala barakatillah.',
      translation: 'In the name of Allah and with the blessings of Allah.',
      reference: 'Al-Hakim',
    ),
    // Protection
    DuaModel(
      id: 'p1',
      categoryKey: 'dua_protection',
      arabic: 'بِسْمِ اللَّهِ الَّذِي لَا يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الْأَرْضِ وَلَا فِي السَّمَاءِ',
      transliteration: 'Bismillahil-ladhi la yadurru ma\'as-mihi shay\'un fil-ardi wa la fis-sama\'.',
      translation: 'In the name of Allah, with Whose name nothing can cause harm on earth or in the heaven.',
      reference: 'Sunan Abi Dawud 5088',
    ),
    // Parents
    DuaModel(
      id: 'pr1',
      categoryKey: 'dua_parents',
      arabic: 'رَّبِّ ارْحَمْهُمَا كَمَا رَبَّيَانِي صَغِيرًا',
      transliteration: 'Rabbi irhamhuma kama rabbayani saghira.',
      translation: 'My Lord, have mercy upon them as they brought me up when I was small.',
      reference: 'Surah Al-Isra 24',
    ),
    // Children
    DuaModel(
      id: 'c1',
      categoryKey: 'dua_children',
      arabic: 'رَبَّنَا هَبْ لَنَا مِنْ أَزْوَاجِنَا وَذُرِّيَّاتِنَا قُرَّةَ أَعْيُنٍ',
      transliteration: 'Rabbana hab lana min azwajina wa dhurriyyatina qurrata a\'yun.',
      translation: 'Our Lord, grant us from among our wives and offspring comfort to our eyes.',
      reference: 'Surah Al-Furqan 74',
    ),
    // Rain
    DuaModel(
      id: 'r1',
      categoryKey: 'dua_rain',
      arabic: 'اللَّهُمَّ صَيِّبًا نَافِعًا',
      transliteration: 'Allahumma sayyiban nafi\'a.',
      translation: 'O Allah, make it a beneficial rain.',
      reference: 'Sahih al-Bukhari 1032',
    ),
    // Sickness
    DuaModel(
      id: 'sk1',
      categoryKey: 'dua_sickness',
      arabic: 'أَذْهِبِ الْبَاسَ رَبَّ النَّاسِ وَاشْفِ أَنْتَ الشَّافِي',
      transliteration: 'Adhibil-bas Rabban-nas washfi Antash-Shafi.',
      translation: 'Remove the disease, O Lord of the people! Cure, for You are the Curer.',
      reference: 'Sahih al-Bukhari 5675',
    ),
  ];

  /// Get Hadith of the day based on the calendar day of the year
  Map<String, String> getHadithOfTheDay() {
    final dayOfYear = DateTime.now().difference(DateTime(DateTime.now().year, 1, 1)).inDays;
    final index = dayOfYear % _hadiths.length;
    return _hadiths[index];
  }

  /// Get Dua of the day
  DuaModel getDuaOfTheDay() {
    final dayOfYear = DateTime.now().difference(DateTime(DateTime.now().year, 1, 1)).inDays;
    final index = dayOfYear % _duas.length;
    return _duas[index];
  }

  /// Get all pre-loaded Duas
  List<DuaModel> getDuas() => _duas;
}
