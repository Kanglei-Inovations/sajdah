import 'package:get/get.dart';
import '../../../core/services/storage_service.dart';
import '../../../data/models/dua_model.dart';
import '../../../data/repository/prayer_repository.dart';

class DuaController extends GetxController {
  final StorageService _storageService = Get.find<StorageService>();
  final PrayerRepository _repository = Get.find<PrayerRepository>();

  final RxString selectedCategory = 'dua_morning'.obs;
  final RxString searchQuery = ''.obs;
  
  final RxList<DuaModel> allDuas = <DuaModel>[].obs;
  final RxList<String> bookmarkedIds = <String>[].obs;

  final List<Map<String, String>> categories = [
    {'key': 'dua_morning', 'icon': '🌅', 'label': 'dua_morning'},
    {'key': 'dua_evening', 'icon': '🌇', 'label': 'dua_evening'},
    {'key': 'dua_sleeping', 'icon': '🛌', 'label': 'dua_sleeping'},
    {'key': 'dua_travel', 'icon': '🚗', 'label': 'dua_travel'},
    {'key': 'dua_eating', 'icon': '🍏', 'label': 'dua_eating'},
    {'key': 'dua_protection', 'icon': '🛡️', 'label': 'dua_protection'},
    {'key': 'dua_parents', 'icon': '👵👴', 'label': 'dua_parents'},
    {'key': 'dua_children', 'icon': '👶', 'label': 'dua_children'},
    {'key': 'dua_rain', 'icon': '🌧️', 'label': 'dua_rain'},
    {'key': 'dua_sickness', 'icon': '🤒', 'label': 'dua_sickness'},
    {'key': 'favorites', 'icon': '⭐', 'label': 'favorites'},
  ];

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
    if (cat == 'favorites') {
      list = allDuas.where((d) => bookmarkedIds.contains(d.id)).toList();
    } else {
      list = allDuas.where((d) => d.categoryKey == cat).toList();
    }

    if (query.isNotEmpty) {
      list = list.where((d) =>
          d.translation.toLowerCase().contains(query) ||
          d.transliteration.toLowerCase().contains(query) ||
          d.arabic.contains(query)).toList();
    }

    return list;
  }
}
