import 'package:get/get.dart';
import '../../modules/home/controllers/home_controller.dart';
import '../../shared/services/stripe_service.dart';
import '../../shared/services/nfc_service.dart';
import '../../shared/services/storage_service.dart';

class AppBindings extends Bindings {
  @override
  void dependencies() {
    // Initialize services
    Get.put<StorageService>(StorageService(), permanent: true);
    Get.put<NfcService>(NfcService(), permanent: true);
    Get.put<StripeService>(StripeService(), permanent: true);
    
    // Initialize controllers
    Get.lazyPut<HomeController>(() => HomeController(
      Get.find<StorageService>(),
    ));
  }
}
