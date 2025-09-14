import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../data/database_helper.dart';
import '../../models/task_model.dart';

class EditTaskController extends GetxController {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final Rx<TaskPriority> selectedPriority = TaskPriority.medium.obs;
  final RxBool isLoading = false.obs;

  late Task originalTask;
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  @override
  void onInit() {
    super.onInit();
    originalTask = Get.arguments as Task;
    _initializeFields();
  }

  void _initializeFields() {
    titleController.text = originalTask.title;
    descriptionController.text = originalTask.description;
    selectedPriority.value = originalTask.priority;
  }

  @override
  void onClose() {
    titleController.dispose();
    descriptionController.dispose();
    super.onClose();
  }

  String? validateTitle(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Görev başlığı gerekli';
    }
    if (value.trim().length < 3) {
      return 'Görev başlığı en az 3 karakter olmalı';
    }
    return null;
  }

  String? validateDescription(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Görev açıklaması gerekli';
    }
    if (value.trim().length < 5) {
      return 'Görev açıklaması en az 5 karakter olmalı';
    }
    return null;
  }

  void setPriority(TaskPriority priority) {
    selectedPriority.value = priority;
  }

  Future<void> updateTask() async {
    if (!formKey.currentState!.validate()) return;

    try {
      isLoading.value = true;

      final updatedTask = originalTask.copyWith(
        title: titleController.text.trim(),
        description: descriptionController.text.trim(),
        priority: selectedPriority.value,
      );

      await _dbHelper.updateTask(updatedTask);

      Get.back();
      Get.snackbar(
        'Başarılı',
        'Görev başarıyla güncellendi',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF4CAF50),
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      Get.snackbar(
        'Hata',
        'Görev güncellenirken bir hata oluştu',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFFF4444),
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  void goBack() {
    Get.back();
  }
}
