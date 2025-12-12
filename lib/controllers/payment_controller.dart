import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../config.dart';

class PaymentController extends GetxController {
  var isLoading = true.obs;
  var accounts = <Map<String, dynamic>>[].obs;
  var selectedAccount = RxnString();
  var errorMessage = ''.obs;
  var isProcessing = false.obs;
  var selectedCurrencyId = RxnInt();
  var currencies = <Map<String, dynamic>>[].obs;
  var selectedAccountNum = Rxn<String>();

  @override
  void onInit() {
    super.onInit();
    fetchAccounts();
    fetchCurrencies();
  }

  String getToken() {
    return GetStorage().read('token') ?? '';
  }

  Future<void> fetchCurrencies() async {
    try {
      final token = getToken();
      final response = await http.get(
        Uri.parse('${AppConfig.baseUrl}:3060/api/currencies'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        currencies.value =
            data
                .map(
                  (currency) => {
                    'id': currency['Id_Currency'],
                    'name': currency['Name_Currency'],
                  },
                )
                .toList();
        // if (currencies.isNotEmpty) {
        //   //selectedCurrencyId.value = currencies[0]['id'];
        // }
      }
    } catch (e) {
      print('Error fetching currencies: $e');
    }
  }

  Future<void> fetchAccounts() async {
    try {
      isLoading(true);
      final token = getToken();
      if (token.isEmpty) return;

      final response = await http.post(
        Uri.parse(
          '${AppConfig.baseUrl}:3060/api/transfer/accounts/by-bank-and-customer',
        ),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'Id_Bank': 2}),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        accounts.value =
            data.map<Map<String, String>>((account) {
              return {
                'id': account['Id_Account'].toString(),
                'display':
                    "${account['Account_Num']} - ${account['Currency_Name']}",
              };
            }).toList();
      } else {
        errorMessage.value = 'فشل في تحميل الحسابات: ${response.statusCode}';
      }
    } catch (e) {
      print('Error fetching accounts: $e');
      errorMessage.value = 'خطأ في الاتصال بالخادم: $e';
    } finally {
      isLoading(false);
    }
  }

  void onAccountSelected(String? accountId) {
    if (accountId != null) {
      final selected = accounts.firstWhere(
        (acc) => acc['id'] == accountId,
        orElse: () => {},
      );

      if (selected.isNotEmpty) {
        selectedAccount.value = accountId;
        selectedAccountNum.value =
            selected['account_num']; // حفظ رقم الحساب هنا
        print('تم اختيار الحساب: ${selected['account_num']}');
      }
    }
  }

  Future<bool> processPayment({
    required String posNumber,
    required String amount,
    required String notes,
    required int currencyId,
  }) async {
    try {
      isProcessing(true);
      errorMessage.value = '';
      final token = getToken();

      final response = await http.post(
        Uri.parse('${AppConfig.baseUrl}:3060/api/payment/process'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          "accountId": selectedAccount.value,
          "currencyId": currencyId,
          "posNumber": posNumber,
          "amount": amount,
          "notes": notes,
        }),
      );

      if (response.statusCode == 200) {
        return true;
      } else {
        final errorData = json.decode(response.body);
        errorMessage.value = errorData['message'] ?? 'حدث خطأ أثناء المعالجة';
        return false;
      }
    } catch (e) {
      errorMessage.value = 'خطأ في الاتصال بالخادم: $e';
      return false;
    } finally {
      isProcessing(false);
    }
  }
}
