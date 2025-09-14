import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../data/database_helper.dart';
import '../../models/task_model.dart';

class AddTaskController extends GetxController {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final Rx<TaskPriority> selectedPriority = TaskPriority.medium.obs;
  final RxBool isLoading = false.obs;

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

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

  Future<void> saveTask() async {
    if (!formKey.currentState!.validate()) return;

    try {
      isLoading.value = true;

      final task = Task(
        title: titleController.text.trim(),
        description: descriptionController.text.trim(),
        priority: selectedPriority.value,
      );

      await _dbHelper.insertTask(task);

      Get.back();
      Get.snackbar(
        'Başarılı',
        'Görev başarıyla eklendi',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF4CAF50),
        colorText: Colors.white,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      Get.snackbar(
        'Hata',
        'Görev eklenirken bir hata oluştu',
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
