import 'package:get/get.dart';
import '../../modules/nfc/controllers/nfc_controller.dart';
import '../../data/repositories/nfc_repository.dart';
import '../../data/datasources/nfc_local_datasource.dart';

class NfcBindings extends Bindings {
  @override
  void dependencies() {
    // Initialize datasources
    Get.lazyPut<NfcLocalDatasource>(() => NfcLocalDatasource());
    
    // Initialize repositories
    Get.lazyPut<NfcRepository>(() => NfcRepository(
      Get.find<NfcLocalDatasource>(),
    ));
    
    // Initialize controllers
    Get.lazyPut<NfcController>(() => NfcController(
      Get.find<NfcRepository>(),
    ));
  }
}
