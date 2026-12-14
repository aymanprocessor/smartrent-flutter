import 'package:get/get.dart';
import '../views/profile_view/controller/profile_view_controller.dart';

class ProfileViewBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ProfileViewController());
  }
}
