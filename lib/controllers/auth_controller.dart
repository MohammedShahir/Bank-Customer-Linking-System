import 'package:get/get.dart';
import '../services/api_service.dart';

class AuthController extends GetxController {
  var isLoading = false.obs;
  var token = ''.obs;

  final ApiService _apiService = ApiService();

  Future<void> login(String username, String password) async {
    try {
      isLoading.value = true;
      final data = await _apiService.login(username, password);
      token.value = data['token'] ?? '';
      if (token.isNotEmpty) {
        Get.offNamed('/home');  // الانتقال للصفحة الرئيسية بعد تسجيل الدخول
      } else {
        Get.snackbar('Login Failed', 'Invalid credentials');
      }
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }
}
