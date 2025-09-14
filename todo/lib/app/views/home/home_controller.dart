import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../data/database_helper.dart';
import '../../models/task_model.dart';
import '../../routes/app_routes.dart';

class HomeController extends GetxController {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final TextEditingController searchController = TextEditingController();

  final RxList<Task> tasks = <Task>[].obs;
  final RxList<Task> filteredTasks = <Task>[].obs;
  final RxString searchQuery = ''.obs;
  final RxBool isLoading = false.obs;
  final RxString currentFilter = 'all'.obs;
  final RxString currentSort = 'priority'.obs;

  @override
  void onInit() {
    super.onInit();
    loadTasks();
    searchController.addListener(_onSearchChanged);
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  void _onSearchChanged() {
    searchQuery.value = searchController.text;
    _applyFiltersAndSort();
  }

  Future<void> loadTasks() async {
    try {
      isLoading.value = true;
      final taskList = await _dbHelper.getAllTasks();
      tasks.value = taskList;
      _applyFiltersAndSort();
    } catch (e) {
      Get.snackbar('Hata', 'Görevler yüklenirken bir hata oluştu');
    } finally {
      isLoading.value = false;
    }
  }

  void _applyFiltersAndSort() {
    List<Task> baseList = tasks.toList();

    // Önce filtreleme yap
    switch (currentFilter.value) {
      case 'completed':
        baseList = baseList.where((task) => task.isCompleted).toList();
        break;
      case 'pending':
        baseList = baseList.where((task) => !task.isCompleted).toList();
        break;
      case 'all':
      default:
        // Tüm görevleri al
        break;
    }

    // Arama varsa arama filtresi de uygula
    if (searchQuery.value.isNotEmpty) {
      baseList = baseList
          .where((task) =>
              task.title
                  .toLowerCase()
                  .contains(searchQuery.value.toLowerCase()) ||
              task.description
                  .toLowerCase()
                  .contains(searchQuery.value.toLowerCase()))
          .toList();
    }

    // Sıralama uygula
    switch (currentSort.value) {
      case 'priority':
        baseList.sort((a, b) {
          if (a.priority.value != b.priority.value) {
            return a.priority.value.compareTo(b.priority.value);
          }
          return b.createdAt.compareTo(a.createdAt);
        });
        break;
      case 'date_desc':
        baseList.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case 'date_asc':
        baseList.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        break;
    }

    filteredTasks.value = baseList;
  }

  // 🔍 Filtreleme Fonksiyonları
  void filterTasks(String filterType) {
    currentFilter.value = filterType;
    _applyFiltersAndSort();

    String filterName = '';
    switch (filterType) {
      case 'completed':
        filterName = 'Tamamlanan görevler';
        break;
      case 'pending':
        filterName = 'Bekleyen görevler';
        break;
      case 'all':
        filterName = 'Tüm görevler';
        break;
    }

    Get.snackbar(
      'Filtre Uygulandı',
      '$filterName gösteriliyor (${filteredTasks.length} görev)',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
      backgroundColor: const Color(0xFF6C7CE7),
      colorText: Colors.white,
    );
  }

  // 📊 Sıralama Fonksiyonları
  void sortByPriority() {
    currentSort.value = 'priority';
    _applyFiltersAndSort();

    Get.snackbar(
      'Sıralama Değişti',
      'Görevler önceliğe göre sıralandı',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
      backgroundColor: const Color(0xFF2196F3),
      colorText: Colors.white,
    );
  }

  void sortByDate() {
    if (currentSort.value == 'date_desc') {
      currentSort.value = 'date_asc';
    } else {
      currentSort.value = 'date_desc';
    }
    _applyFiltersAndSort();

    String sortName =
        currentSort.value == 'date_desc' ? 'Yeniden eskiye' : 'Eskiden yeniye';
    Get.snackbar(
      'Sıralama Değişti',
      'Görevler tarihe göre sıralandı ($sortName)',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
      backgroundColor: const Color(0xFF9C27B0),
      colorText: Colors.white,
    );
  }

  // 🗑️ Tamamlanan Görevleri Silme
  Future<void> deleteCompletedTasks() async {
    try {
      final completedTasks = tasks.where((task) => task.isCompleted).toList();

      if (completedTasks.isEmpty) {
        Get.snackbar(
          'Bilgi',
          'Silinecek tamamlanmış görev yok',
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 2),
        );
        return;
      }

      // Kullanıcıdan onay al
      final result = await Get.dialog<bool>(
        AlertDialog(
          title: const Text('Tamamlanan Görevleri Sil'),
          content: Text(
              '${completedTasks.length} tamamlanmış görev silinecek. Emin misiniz?'),
          actions: [
            TextButton(
              onPressed: () => Get.back(result: false),
              child: const Text('İptal'),
            ),
            TextButton(
              onPressed: () => Get.back(result: true),
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Sil'),
            ),
          ],
        ),
      );

      if (result == true) {
        for (final task in completedTasks) {
          await _dbHelper.deleteTask(task.id!);
        }

        tasks.removeWhere((task) => task.isCompleted);
        _applyFiltersAndSort();

        Get.snackbar(
          'Başarılı',
          '${completedTasks.length} tamamlanmış görev silindi',
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 2),
          backgroundColor: const Color(0xFF4CAF50),
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar('Hata', 'Görevler silinirken bir hata oluştu');
    }
  }

  Future<void> toggleTaskCompletion(Task task) async {
    try {
      final newStatus = !task.isCompleted;
      await _dbHelper.toggleTaskCompletion(task.id!, newStatus);

      // Update local task
      final index = tasks.indexWhere((t) => t.id == task.id);
      if (index != -1) {
        tasks[index] = task.copyWith(
          isCompleted: newStatus,
          completedAt: newStatus ? DateTime.now() : null,
        );
        _applyFiltersAndSort();
      }

      Get.snackbar(
        'Başarılı',
        newStatus
            ? 'Görev tamamlandı!'
            : 'Görev tamamlanmamış olarak işaretlendi',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      Get.snackbar('Hata', 'Görev durumu güncellenirken bir hata oluştu');
    }
  }

  Future<void> deleteTask(Task task) async {
    try {
      await _dbHelper.deleteTask(task.id!);
      tasks.removeWhere((t) => t.id == task.id);
      _applyFiltersAndSort();

      Get.snackbar(
        'Başarılı',
        'Görev silindi',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      Get.snackbar('Hata', 'Görev silinirken bir hata oluştu');
    }
  }

  void goToAddTask() {
    Get.toNamed(AppRoutes.addTask)?.then((_) => loadTasks());
  }

  void goToEditTask(Task task) {
    Get.toNamed(AppRoutes.editTask, arguments: task)?.then((_) => loadTasks());
  }

  void clearSearch() {
    searchController.clear();
    searchQuery.value = '';
    _applyFiltersAndSort();
  }

  String get completedTasksCount =>
      '${tasks.where((task) => task.isCompleted).length}';

  String get totalTasksCount => '${tasks.length}';

  String get currentFilterName {
    switch (currentFilter.value) {
      case 'completed':
        return 'Tamamlanan';
      case 'pending':
        return 'Bekleyen';
      case 'all':
      default:
        return 'Tüm Görevler';
    }
  }
}
