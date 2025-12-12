// import 'package:flutter/material.dart';
// import 'package:get/get.dart';

// class ExchangeController extends GetxController {
//   var isLoading = false.obs;
//   var errorMessage = RxString? null;
//   var currencies = <String>[].obs;
//   var selectedFromCurrency = RxString? null;
//   var selectedToCurrency = RxString? null;
//   var amount = 0.0.obs;

//   // محاكاة تحميل العملات (يمكن ربطها لاحقاً بـ API)
//   void loadCurrencies() {
//     currencies.value = ['USD', 'YER', 'SAR', 'EUR'];
//   }

//   void performExchange() {
//     if (selectedFromCurrency.value == null ||
//         selectedToCurrency.value == null ||
//         amount.value <= 0) {
//       errorMessage.value = 'يرجى تعبئة جميع الحقول بشكل صحيح';
//       return;
//     }

//     isLoading.value = true;

//     Future.delayed(const Duration(seconds: 2), () {
//       isLoading.value = false;
//       Get.snackbar('نجاح', 'تمت المصارفة بنجاح');
//     });
//   }
// }
