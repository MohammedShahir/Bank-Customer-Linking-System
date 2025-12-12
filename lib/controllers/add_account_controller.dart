// import 'package:get/get.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';
// import 'package:get_storage/get_storage.dart';

// class AddAccountController extends GetxController {
//   final box = GetStorage();
//   var isLoading = false.obs;
//   var errorMessage = RxnString();
//   var currencies = <String>[].obs;
//   var selectedCurrency = RxnString();
//   var addedAccounts = <Map<String, dynamic>>[].obs;

//   final userId = GetStorage().read('user_id');

//   final String baseUrl = 'http://localhost:3060';

//   @override
//   void onInit() {
//     super.onInit();
//     loadCurrencies();
//   }

//   Future<void> loadCurrencies() async {
//     try {
//       isLoading(true);
//       final token = getToken();
//       print("Stored token: ${getToken()}");
//       if (token.isEmpty) {
//         print('Token is empty, skipping currencies load');
//         return;
//       }

//       final response = await http.get(
//         Uri.parse('$baseUrl/api/transfer/currencies'),
//         headers: {'Authorization': 'Bearer $token'},
//       );

//       print('Currencies response status: ${response.statusCode}');
//       print('Currencies response body: ${response.body}');
//       print(userId);

//       if (response.statusCode == 200) {
//         final List<dynamic> data = json.decode(response.body);
//         currencies.value =
//             data.map<String>((currency) {
//               return currency['Name_Currency'].toString();
//             }).toList();
//         print('Loaded currencies: $currencies');
//       } else {
//         print('Failed to load currencies: ${response.statusCode}');
//         print('Error details: ${response.body}');
//       }
//     } catch (e) {
//       print('Error fetching currencies: $e');
//     } finally {
//       isLoading(false);
//     }
//   }

//   void addAccount({
//     required String accountNumber,
//     required String currency,
//     required double initialBalance,
//   }) {
//     addedAccounts.add({
//       'accountNumber': accountNumber,
//       'currency': currency,
//       'initialBalance': initialBalance,
//     });
//   }

//   void removeAccount(Map<String, dynamic> account) {
//     addedAccounts.remove(account);
//   }

//   Future<void> submitForm({required String bankName}) async {
//     try {
//       isLoading(true);
//       errorMessage.value = null;
//       final token = getToken();
//       if (token.isEmpty) {
//         errorMessage.value = 'يرجى تسجيل الدخول أولاً';
//         return;
//       }

//       final accounts =
//           addedAccounts.map((acc) {
//             return {
//               'accountNumber': acc['accountNumber'],
//               'currency': acc['currency'],
//               'initialBalance': acc['initialBalance'],
//             };
//           }).toList();

//       final response = await http.post(
//         Uri.parse('$baseUrl/api/banks/add-accounts'),
//         headers: {
//           'Content-Type': 'application/json',
//           'Authorization': 'Bearer $token',
//         },
//         body: json.encode({'bankName': bankName, 'accounts': accounts}),
//       );

//       if (response.statusCode == 200) {
//         Get.snackbar('نجاح', 'تم إضافة البنك والحسابات بنجاح');
//         addedAccounts.clear();
//         Get.toNamed('account');
//       } else {
//         final error = json.decode(response.body);
//         errorMessage.value = error['message'] ?? 'حدث خطأ أثناء الحفظ';
//       }
//     } catch (e) {
//       errorMessage.value = 'خطأ في الاتصال بالخادم';
//     } finally {
//       isLoading(false);
//     }
//   }

//   String getToken() {
//     return box.read('token') ?? '';
//   }
// }
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:get_storage/get_storage.dart';
import '../config.dart';

class AddAccountController extends GetxController {
  final box = GetStorage();
  var isLoading = false.obs;
  var errorMessage = RxnString();
  var currencies = <String>[].obs;
  var banks = <Map<String, dynamic>>[].obs;
  var selectedBank = Rxn<Map<String, dynamic>>();
  var selectedCurrency = RxnString();
  var addedAccounts = <Map<String, dynamic>>[].obs;

  final userId = GetStorage().read('user_id');

  final String baseUrl = '${AppConfig.baseUrl}:3060'; // قاعدة bcls
  //final String externalApiUrl = 'http://localhost:3070'; // قاعدة bank_a_system

  @override
  void onInit() {
    super.onInit();
    loadCurrencies();
    loadBanks();
  }

  Future<void> loadCurrencies() async {
    try {
      isLoading(true);
      final token = getToken();
      if (token.isEmpty) return;

      final response = await http.get(
        Uri.parse('$baseUrl/api/transfer/currencies'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        currencies.value =
            data
                .map<String>((currency) => currency['Name_Currency'].toString())
                .toList();
      }
    } catch (e) {
      print('Error fetching currencies: $e');
    } finally {
      isLoading(false);
    }
  }

  Future<void> loadBanks() async {
    try {
      isLoading(true);
      final token = getToken();
      if (token.isEmpty) return;

      final response = await http.get(
        Uri.parse('$baseUrl/api/banks'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        banks.value =
            data
                .map<Map<String, dynamic>>(
                  (bank) => {'id': bank['Id_Bank'], 'name': bank['Name_Bank']},
                )
                .toList();
      }
    } catch (e) {
      print('Error fetching banks: $e');
    } finally {
      isLoading(false);
    }
  }

  void addAccount({
    required String accountNumber,
    required String currency,
    //required double initialBalance,
  }) {
    addedAccounts.add({
      'accountNumber': accountNumber,
      'currency': currency,
      //'initialBalance': initialBalance,
    });
  }

  void removeAccount(Map<String, dynamic> account) {
    addedAccounts.remove(account);
  }

  Future<bool> verifyAccountInBankSystem(
    String accountNumber,
    int bankId,
  ) async {
    final isBankA = bankId == 6;
    final targetBaseUrl =
        isBankA ? '${AppConfig.baseUrl}:3070' : '${AppConfig.baseUrl}:3080';

    try {
      final response = await http.post(
        Uri.parse('$targetBaseUrl/api/account/verify'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'accountNumber': accountNumber}),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['matched'] == true;
      }
      return false;
    } catch (e) {
      print('Verification error: $e');
      return false;
    }
  }

  Future<void> submitForm() async {
    try {
      isLoading(true);
      errorMessage.value = null;
      final token = getToken();
      if (token.isEmpty) {
        errorMessage.value = 'يرجى تسجيل الدخول أولاً';
        return;
      }

      if (selectedBank.value == null) {
        errorMessage.value = 'يرجى اختيار البنك أولاً';
        return;
      }

      final bankId = selectedBank.value!['id'];

      for (var acc in addedAccounts) {
        final matched = await verifyAccountInBankSystem(
          acc['accountNumber'],
          bankId,
        );
        if (!matched) {
          errorMessage.value =
              'الحساب ${acc['accountNumber']} غير موجود في النظام الخارجي';
          return;
        }
      }

      final accounts =
          addedAccounts
              .map(
                (acc) => {
                  'accountNumber': acc['accountNumber'],
                  'currency': acc['currency'],
                },
              )
              .toList();

      final response = await http.post(
        Uri.parse('$baseUrl/api/banks/add-accounts-to-bank'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'bankId': selectedBank.value!['id'],
          'accounts': accounts,
        }),
      );

      if (response.statusCode == 200) {
        // Get.snackbar('نجاح', 'تم إضافة البنك والحسابات بنجاح');
        addedAccounts.clear();
        // Get.toNamed('account');
        Get.dialog(
          Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            backgroundColor: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.check_circle_outline,
                    color: Colors.green,
                    size: 60,
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'تمت عملية إضافة الحسابات بنجاح',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Get.toNamed('/account');
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('حسنًا'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      } else {
        final error = json.decode(response.body);
        errorMessage.value = error['message'] ?? 'حدث خطأ أثناء الحفظ';
      }
    } catch (e) {
      errorMessage.value = 'خطأ في الاتصال بالخادم';
    } finally {
      isLoading(false);
    }
  }

  String getToken() {
    return box.read('token') ?? '';
  }
}
