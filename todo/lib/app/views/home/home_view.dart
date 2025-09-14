import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'home_controller.dart';
import '../../models/task_model.dart';

class HomeView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final HomeController controller = Get.find();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('Görevlerim',
            style: TextStyle(fontWeight: FontWeight.w600)),
        backgroundColor: const Color(0xFF6C7CE7),
        elevation: 0,
        actions: [
          Obx(
            () => controller.searchQuery.value.isNotEmpty
                ? IconButton(
                    onPressed: controller.clearSearch,
                    icon: const Icon(Icons.clear),
                  )
                : PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert),
                    offset: const Offset(0, 45),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    onSelected: (String value) {
                      switch (value) {
                        case 'filter_all':
                          controller.filterTasks('all');
                          break;
                        case 'filter_completed':
                          controller.filterTasks('completed');
                          break;
                        case 'filter_pending':
                          controller.filterTasks('pending');
                          break;
                        case 'sort_priority':
                          controller.sortByPriority();
                          break;
                        case 'sort_date':
                          controller.sortByDate();
                          break;
                        case 'delete_completed':
                          controller.deleteCompletedTasks();
                          break;
                      }
                    },
                    itemBuilder: (BuildContext context) => [
                      // Filtreleme seçenekleri
                      const PopupMenuItem<String>(
                        value: 'filter_all',
                        child: Row(
                          children: [
                            Icon(Icons.list,
                                color: Color(0xFF6C7CE7), size: 20),
                            SizedBox(width: 12),
                            Text('Tüm Görevler',
                                style: TextStyle(fontSize: 14)),
                          ],
                        ),
                      ),
                      const PopupMenuItem<String>(
                        value: 'filter_completed',
                        child: Row(
                          children: [
                            Icon(Icons.check_circle,
                                color: Color(0xFF4CAF50), size: 20),
                            SizedBox(width: 12),
                            Text('Tamamlananlar',
                                style: TextStyle(fontSize: 14)),
                          ],
                        ),
                      ),
                      const PopupMenuItem<String>(
                        value: 'filter_pending',
                        child: Row(
                          children: [
                            Icon(Icons.pending,
                                color: Color(0xFFFF8800), size: 20),
                            SizedBox(width: 12),
                            Text('Bekleyenler', style: TextStyle(fontSize: 14)),
                          ],
                        ),
                      ),
                      const PopupMenuDivider(),
                      // Sıralama seçenekleri
                      const PopupMenuItem<String>(
                        value: 'sort_priority',
                        child: Row(
                          children: [
                            Icon(Icons.sort,
                                color: Color(0xFF2196F3), size: 20),
                            SizedBox(width: 12),
                            Text('Önceliğe Göre Sırala',
                                style: TextStyle(fontSize: 14)),
                          ],
                        ),
                      ),
                      const PopupMenuItem<String>(
                        value: 'sort_date',
                        child: Row(
                          children: [
                            Icon(Icons.date_range,
                                color: Color(0xFF9C27B0), size: 20),
                            SizedBox(width: 12),
                            Text('Tarihe Göre Sırala',
                                style: TextStyle(fontSize: 14)),
                          ],
                        ),
                      ),
                      const PopupMenuDivider(),
                      // Toplu işlemler
                      const PopupMenuItem<String>(
                        value: 'delete_completed',
                        child: Row(
                          children: [
                            Icon(Icons.delete_sweep,
                                color: Color(0xFFFF4444), size: 20),
                            SizedBox(width: 12),
                            Text('Tamamlananları Sil',
                                style: TextStyle(fontSize: 14)),
                          ],
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Header with stats
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: Color(0xFF6C7CE7),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(24),
                bottomRight: Radius.circular(24),
              ),
            ),
            child: Column(
              children: [
                // Search bar
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: TextField(
                      controller: controller.searchController,
                      decoration: const InputDecoration(
                        hintText: 'Görev ara...',
                        prefixIcon: Icon(Icons.search, color: Colors.grey),
                        border: InputBorder.none,
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                    ),
                  ),
                ),
                // Stats
                Padding(
                  padding:
                      const EdgeInsets.only(bottom: 24, left: 16, right: 16),
                  child: Obx(() => Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _buildStatCard(
                                  'Tamamlanan',
                                  controller.completedTasksCount,
                                  Icons.check_circle_outline,
                                  const Color(0xFF4CAF50),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildStatCard(
                                  'Toplam',
                                  controller.totalTasksCount,
                                  Icons.list_alt,
                                  const Color(0xFF2196F3),
                                ),
                              ),
                            ],
                          ),
                          // Aktif filtre göstergesi
                          if (controller.currentFilter.value != 'all') ...[
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.filter_alt,
                                      color: Colors.white, size: 16),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Filtre: ${controller.currentFilterName}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      )),
                ),
              ],
            ),
          ),

          // Task list
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(color: Color(0xFF6C7CE7)),
                      SizedBox(height: 16),
                      Text('Görevler yükleniyor...'),
                    ],
                  ),
                );
              }

              if (controller.filteredTasks.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        controller.searchQuery.value.isNotEmpty
                            ? Icons.search_off
                            : controller.currentFilter.value != 'all'
                                ? Icons.filter_alt_off
                                : Icons.task_alt,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        controller.searchQuery.value.isNotEmpty
                            ? 'Arama sonucu bulunamadı'
                            : controller.currentFilter.value != 'all'
                                ? '${controller.currentFilterName} görev yok'
                                : 'Henüz görev yok',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        controller.searchQuery.value.isNotEmpty
                            ? 'Farklı anahtar kelimeler deneyin'
                            : controller.currentFilter.value != 'all'
                                ? 'Farklı bir filtre deneyin'
                                : 'İlk görevinizi eklemek için + butonuna basın',
                        style: TextStyle(color: Colors.grey[500]),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: controller.filteredTasks.length,
                itemBuilder: (context, index) {
                  final task = controller.filteredTasks[index];
                  return _buildTaskCard(controller, task, index);
                },
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: controller.goToAddTask,
        backgroundColor: const Color(0xFF6C7CE7),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildStatCard(
      String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskCard(HomeController controller, Task task, int index) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Slidable(
        key: ValueKey(task.id),
        endActionPane: ActionPane(
          motion: const ScrollMotion(),
          children: [
            SlidableAction(
              onPressed: (_) => controller.goToEditTask(task),
              backgroundColor: const Color(0xFF21B7CA),
              foregroundColor: Colors.white,
              icon: Icons.edit,
              label: 'Düzenle',
              borderRadius:
                  const BorderRadius.horizontal(left: Radius.circular(12)),
            ),
            SlidableAction(
              onPressed: (_) => controller.deleteTask(task),
              backgroundColor: const Color(0xFFFF4444),
              foregroundColor: Colors.white,
              icon: Icons.delete,
              label: 'Sil',
              borderRadius:
                  const BorderRadius.horizontal(right: Radius.circular(12)),
            ),
          ],
        ),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                spreadRadius: 1,
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => controller.toggleTaskCompletion(task),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    // Checkbox
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: task.isCompleted
                              ? const Color(0xFF4CAF50)
                              : Colors.grey[400]!,
                          width: 2,
                        ),
                        color: task.isCompleted
                            ? const Color(0xFF4CAF50)
                            : Colors.transparent,
                      ),
                      child: task.isCompleted
                          ? const Icon(Icons.check,
                              color: Colors.white, size: 16)
                          : null,
                    ),

                    const SizedBox(width: 16),

                    // Task content
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            task.title,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: task.isCompleted
                                  ? Colors.grey[500]
                                  : Colors.black87,
                              decoration: task.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          if (task.description.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              task.description,
                              style: TextStyle(
                                fontSize: 14,
                                color: task.isCompleted
                                    ? Colors.grey[400]
                                    : Colors.grey[600],
                                decoration: task.isCompleted
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              // Priority indicator
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: task.priority.color.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  task.priority.label,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: task.priority.color,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              // Date
                              Text(
                                DateFormat('dd/MM/yyyy HH:mm')
                                    .format(task.createdAt),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[500],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
