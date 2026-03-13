import 'package:get/get.dart';
import 'package:trust_documents/admin/dashboard/controller/dashboard_controller.dart';
import 'package:trust_documents/admin/documaent/viewModel/document_controller.dart';
import 'package:trust_documents/admin/user%20screen/controller/user_controler.dart';
import 'package:trust_documents/user/home/viewModel/controller/dashboard_controller.dart';
import 'package:trust_documents/user/profile/controller/profile_controller.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DocumentController>(() => DocumentController());
    Get.lazyPut<UsersController>(() => UsersController());
    Get.lazyPut<DashboardController>(() => DashboardController());
    Get.lazyPut<UserDashboardController>(() => UserDashboardController());
    Get.lazyPut<ProfileController>(() => ProfileController());
  }
}