import 'package:get/get.dart';
import '../../modules/payment/controllers/payment_controller.dart';
import '../../data/repositories/payment_repository.dart';
import '../../data/repositories/nfc_repository.dart';
import '../../data/datasources/stripe_remote_datasource.dart';
import '../../data/datasources/nfc_local_datasource.dart';
import '../../domain/repositories/incf_repository.dart';
import '../../shared/services/storage_service.dart';
import '../../shared/services/stripe_terminal_service.dart';
import '../../shared/services/stripe_payment_method_service.dart';

class PaymentBindings extends Bindings {
  @override
  void dependencies() {
    // Initialize services
    Get.lazyPut<StripeTerminalService>(() => StripeTerminalService());
    Get.lazyPut<StripePaymentMethodService>(() => StripePaymentMethodService());
    
    // Initialize datasources
    Get.lazyPut<StripeRemoteDatasource>(() => StripeRemoteDatasource());
    Get.lazyPut<NfcLocalDatasource>(() => NfcLocalDatasource());
    
    // Initialize repositories
    Get.lazyPut<PaymentRepository>(() => PaymentRepository(
      Get.find<StripeRemoteDatasource>(),
    ));
    Get.lazyPut<INfcRepository>(() => NfcRepository(
      Get.find<NfcLocalDatasource>(),
    ));
    
    // Initialize controllers
    Get.lazyPut<PaymentController>(() => PaymentController(
      Get.find<PaymentRepository>(),
      Get.find<INfcRepository>(),
      Get.find<StorageService>(),
      Get.find<StripeTerminalService>(),
    ));
  }
}
