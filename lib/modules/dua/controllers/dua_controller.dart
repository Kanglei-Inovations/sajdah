import 'package:get/get.dart';
import '../../../core/services/storage_service.dart';
import '../../../data/models/dua_model.dart';
import '../../../data/repository/prayer_repository.dart';

class DuaController extends GetxController {
  final StorageService _storageService = Get.find<StorageService>();
  final PrayerRepository _repository = Get.find<PrayerRepository>();

  final List<Map<String, String>> categories = [
    {'key': 'all', 'icon': '📚', 'label': 'All Duas'},
    {'key': 'favorites', 'icon': '⭐', 'label': 'Favorites'},
    {'key': 'dua_morning', 'icon': '🌅', 'label': 'Morning'},
    {'key': 'dua_evening', 'icon': '🌇', 'label': 'Evening'},
    {'key': 'dua_sleeping', 'icon': '🛌', 'label': 'Sleeping & Waking'},
    {'key': 'dua_toilet', 'icon': '🚪', 'label': 'Bathroom / Toilet'},
    {'key': 'dua_eating', 'icon': '🍏', 'label': 'Food & Drinks'},
    {'key': 'dua_travel', 'icon': '🚗', 'label': 'Travel & Vehicle'},
    {'key': 'dua_protection', 'icon': '🛡️', 'label': 'Protection & Safety'},
    {'key': 'dua_parents', 'icon': '👵👴', 'label': 'Parents & Family'},
    {'key': 'dua_children', 'icon': '👶', 'label': 'Children'},
    {'key': 'dua_rain', 'icon': '🌧️', 'label': 'Weather & Rain'},
    {'key': 'dua_sickness', 'icon': '🤒', 'label': 'Health & Healing'},
    {'key': 'dua_prayer', 'icon': '🕌', 'label': 'Prayer & Mosque'},
    {'key': 'dua_daily', 'icon': '✨', 'label': 'Daily Manners'},
  ];

  final RxString selectedCategory = 'all'.obs;
  final RxString searchQuery = ''.obs;

  final RxList<DuaModel> allDuas = <DuaModel>[].obs;
  final RxList<String> bookmarkedIds = <String>[].obs;

  @override
  void onInit() {
    super.onInit();
    // Load datas
    allDuas.assignAll(_repository.getDuas());
    _syncBookmarks();
  }

  void _syncBookmarks() {
    bookmarkedIds.assignAll(_storageService.bookmarkedDuas);
    // Update local variables inside allDuas
    for (final d in allDuas) {
      d.isFavorite = bookmarkedIds.contains(d.id);
    }
    allDuas.refresh();
  }

  void toggleBookmark(String id) {
    _storageService.toggleDuaBookmark(id);
    _syncBookmarks();
  }

  bool isBookmarked(String id) {
    return bookmarkedIds.contains(id);
  }

  List<DuaModel> get filteredDuas {
    final query = searchQuery.value.trim().toLowerCase();
    final cat = selectedCategory.value;

    List<DuaModel> list = [];
    if (cat == 'all') {
      list = List.from(allDuas);
    } else if (cat == 'favorites') {
      list = allDuas.where((d) => bookmarkedIds.contains(d.id)).toList();
    } else {
      list = allDuas.where((d) => d.categoryKey == cat).toList();
    }

    if (query.isNotEmpty) {
      list = list
          .where(
            (d) =>
                d.title.toLowerCase().contains(query) ||
                d.translation.toLowerCase().contains(query) ||
                d.transliteration.toLowerCase().contains(query) ||
                d.arabic.contains(query),
          )
          .toList();
    }

    return list;
  }
}
