import 'package:get/get.dart';
import 'package:todo/app/views/edit_task/edit_task_binging.dart';
import '../views/home/home_view.dart';
import '../views/home/home_binding.dart';
import '../views/add_task/add_task_view.dart';
import '../views/add_task/add_task_binding.dart';
import '../views/edit_task/edit_task_view.dart';
import 'app_routes.dart';

class AppPages {
  static final routes = [
    GetPage(
      name: AppRoutes.home,
      page: () => HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: AppRoutes.addTask,
      page: () => AddTaskView(),
      binding: AddTaskBinding(),
    ),
    GetPage(
      name: AppRoutes.editTask,
      page: () => EditTaskView(),
      binding: EditTaskBinding(),
    ),
  ];
}
