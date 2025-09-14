import 'package:get/get.dart';
import 'edit_task_controller.dart';

class EditTaskBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => EditTaskController());
  }
}
