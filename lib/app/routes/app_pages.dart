import 'package:get/get.dart';
import '../bindings/app_bindings.dart';
import '../bindings/payment_bindings.dart';
import '../bindings/nfc_bindings.dart';
import '../../modules/home/views/home_page.dart';
import '../../modules/payment/views/payment_page.dart';
import '../../modules/payment/views/payment_success_page.dart';
import '../../modules/payment/views/payment_error_page.dart';
import 'app_routes.dart';

class AppPages {
  static final routes = [
    GetPage(
      name: Routes.HOME,
      page: () => const HomePage(),
      binding: AppBindings(),
    ),
    GetPage(
      name: Routes.PAYMENT,
      page: () => const PaymentPage(),
      binding: PaymentBindings(),
    ),
    GetPage(
      name: Routes.PAYMENT_SUCCESS,
      page: () => const PaymentSuccessPage(),
      binding: PaymentBindings(),
    ),
    GetPage(
      name: Routes.PAYMENT_ERROR,
      page: () => const PaymentErrorPage(),
      binding: PaymentBindings(),
    ),
  ];
}
