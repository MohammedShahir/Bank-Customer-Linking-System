import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../config.dart';

class LoginController extends GetxController {
  var isLoading = false.obs;

  final box = GetStorage();

  final accountController = TextEditingController();
  final passwordController = TextEditingController();

  Future<void> login() async {
    final account = accountController.text.trim();
    final password = passwordController.text.trim();

    if (account.isEmpty || password.isEmpty) {
      Get.snackbar('خطأ', 'يرجى إدخال رقم الحساب وكلمة المرور');
      return;
    }

    isLoading.value = true;

    try {
      final response = await http.post(
        Uri.parse('${AppConfig.baseUrl}:3060/api/account/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'Phone_CST': account, 'Password': password}),
      );

      print('Status code: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final token = data['token'];
        final userId = data['id'];
        GetStorage().write('user_id', userId);
        GetStorage().write('token', token);

        if (token == null || token.isEmpty) {
          Get.snackbar('فشل الدخول', 'لم يتم استلام توكن، تحقق من الخادم');
          return;
        }
        Get.snackbar('نجاح', 'تم تسجيل الدخول بنجاح');
        Get.offAllNamed('/home');
      } else {
        final error = jsonDecode(response.body);
        Get.snackbar('خطأ', error['message'] ?? 'فشل الدخول');
      }
    } catch (e) {
      print('Login error: $e');
      Get.snackbar('خطأ', 'تعذر الاتصال بالخادم');
    } finally {
      isLoading.value = false;
    }
  }
}
