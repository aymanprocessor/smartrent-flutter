import 'package:get/get.dart';
import '../views/update_profile/controller/mobile_change_controller.dart';
import '../views/update_profile/controller/update_profile_controller.dart';

class UpdateProfileBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(UpdateProfileController());
    Get.lazyPut(() => MobileChangeController(), fenix: true);
  }
}
