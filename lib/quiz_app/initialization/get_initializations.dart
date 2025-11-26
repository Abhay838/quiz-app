import 'package:get/get.dart';
import 'package:quiz_app/quiz_app/services/auth_services.dart';
import 'package:quiz_app/quiz_app/services/firestore_services.dart';

class GetInitializations {
  static void init() {
    Get.lazyPut<AuthServices>(() => AuthServices());
    Get.lazyPut<FireStoreServices>(() => FireStoreServices());
  }
}
