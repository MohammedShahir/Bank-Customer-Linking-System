import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../config.dart';

class CreateAccountController extends GetxController {
  final nameAr = ''.obs;
  final nameEn = ''.obs;
  final phone = ''.obs;
  final directorate = ''.obs;
  final idNumber = ''.obs;
  final idIssuePlace = ''.obs;
  var customerPassword = TextEditingController();
  var confirmPassword = TextEditingController();

  final selectedBirthDate = Rxn<DateTime>();
  final selectedNationality = Rxn<int>();
  final selectedGender = Rxn<int>();
  final selectedDirectorate = Rxn<int>();
  final selectedProvince = Rxn<int>();
  final selectedIdType = Rxn<int>();
  final selectedIdDateIssue = Rxn<DateTime>();
  final selectedIdDateEnd = Rxn<DateTime>();

  final isLoading = false.obs;
  final passwordError = ''.obs;

  @override
  void onClose() {
    customerPassword.dispose();
    confirmPassword.dispose();
    super.onClose();
  }

  final nationalities =
      <Map<String, dynamic>>[
        {'id': 1, 'name': 'سعودي'},
        {'id': 2, 'name': 'مصري'},
        {'id': 3, 'name': 'أردني'},
      ].obs;

  final genders =
      <Map<String, dynamic>>[
        {'id': 1, 'name': 'ذكر'},
        {'id': 2, 'name': 'أنثى'},
      ].obs;

  final Directorate =
      <Map<String, dynamic>>[
        {'id': 1, 'name': 'كريتر'},
        {'id': 2, 'name': 'المنصورة'},
        {'id': 3, 'name': 'البريقة'},
        {'id': 4, 'name': 'الشيخ عثمان'},
        {'id': 5, 'name': 'خور مكسر'},
        {'id': 6, 'name': 'المعلا'},
        {'id': 7, 'name': 'الشعب'},
      ].obs;

  final Province =
      <Map<String, dynamic>>[
        {'id': 4, 'name': 'عدن'},
        {'id': 2, 'name': 'حظرموت'},
        {'id': 3, 'name': 'لحج'},
      ].obs;

  final idTypes =
      <Map<String, dynamic>>[
        {'id': 1, 'name': 'هوية وطنية'},
        {'id': 2, 'name': 'جواز سفر'},
      ].obs;

  bool validatePasswords() {
    if (customerPassword.text.isEmpty || confirmPassword.text.isEmpty) {
      passwordError.value = 'يرجى إدخال كلمة المرور وتأكيدها';
      return false;
    }

    if (customerPassword.text != confirmPassword.text) {
      passwordError.value = 'كلمتا المرور غير متطابقتين';
      return false;
    }

    passwordError.value = '';
    return true;
  }

  Future<void> submitForm() async {
    if (!validatePasswords()) return;

    if (nameAr.value.isEmpty ||
        phone.value.isEmpty ||
        selectedNationality.value == null ||
        selectedGender.value == null ||
        selectedDirectorate.value == null ||
        selectedIdType.value == null) {
      Get.snackbar('تنبيه', 'يرجى تعبئة جميع الحقول الإلزامية');
      return;
    }

    isLoading.value = true;

    const url = '${AppConfig.baseUrl}:3060/api/customer';

    final body = {
      "Name_CST_AR": nameAr.value,
      "Name_CST_EN": nameEn.value,
      "Phone_CST": phone.value,
      "Identity_Number": idNumber.value,
      "Release_Center": idIssuePlace.value,
      "Birthday_CST": selectedBirthDate.value?.toIso8601String() ?? "",
      "Id_Nationality": selectedNationality.value.toString(),
      "Id_Gender": selectedGender.value.toString(),
      "Id_Adders_CST": selectedDirectorate.value.toString(),
      "Identity_type": selectedIdType.value.toString(),
      "Date_Of_Release": selectedIdDateIssue.value?.toIso8601String() ?? "",
      "Date_Of_Expiration": selectedIdDateEnd.value?.toIso8601String() ?? "",
      "Password": customerPassword.text, // ✔ إرسال كلمة المرور كما هي
    };

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        Get.snackbar('نجاح', 'تم إنشاء الحساب بنجاح');
        resetForm();
        Get.offAllNamed('/login');
      } else {
        Get.snackbar('خطأ', 'فشل في إنشاء الحساب: ${response.body}');
      }
    } catch (e) {
      Get.snackbar('خطأ', 'حدث خطأ أثناء الإتصال بالخادم: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void resetForm() {
    nameAr.value = '';
    nameEn.value = '';
    phone.value = '';
    idNumber.value = '';
    idIssuePlace.value = '';
    customerPassword.clear();
    confirmPassword.clear();
    selectedBirthDate.value = null;
    selectedNationality.value = null;
    selectedGender.value = null;
    selectedDirectorate.value = null;
    selectedProvince.value = null;
    selectedIdType.value = null;
    selectedIdDateIssue.value = null;
    selectedIdDateEnd.value = null;
    passwordError.value = '';
  }
}
