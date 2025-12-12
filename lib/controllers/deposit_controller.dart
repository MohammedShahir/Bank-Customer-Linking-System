import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:get_storage/get_storage.dart';
import '../config.dart';

class DepositController extends GetxController {
  final box = GetStorage();
  var isLoading = false.obs;

  // قائمة الحسابات والبنوك والعملات
  var accounts = <Map<String, String>>[].obs;
  var externalBanks = <Map<String, String>>[].obs;
  var currencies = <String>[].obs;

  // متغيرات الاختيار (منفصلة للمرسل والمستقبل)
  var selectedSenderBank = Rxn<String>();
  var selectedSenderAccount = Rxn<String>();
  var selectedReceiverBank = Rxn<String>();
  var selectedCurrency = RxnString();
  var selectedAccountNum = Rxn<String>();

  final Map<String, int> currencyIds = {'ريال يمني': 1, 'EUR': 2, 'SAR': 3};
  final String baseUrl = '${AppConfig.baseUrl}:3060';
  final String bankAUrl = '${AppConfig.baseUrl}:3070';
  final String bankBUrl = '${AppConfig.baseUrl}:3080';
  final int localBankId = 2;

  @override
  void onInit() {
    super.onInit();
    final savedBankId = box.read('selectedSenderBank');
    if (savedBankId != null) {
      fetchAccountsOfUserByBank(savedBankId);
    }
    fetchCurrencies();
    loadExternalBanks();
  }

  Future<void> loadExternalBanks() async {
    try {
      isLoading(true);
      final token = getToken();
      if (token.isEmpty) return;

      final response = await http.get(
        Uri.parse('$baseUrl/api/transfer/external-banks'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        externalBanks.value =
            data.map<Map<String, String>>((bank) {
              return {
                'id': bank['Id_Bank'].toString(),
                'name': bank['Name_Bank'],
                'display': bank['Name_Bank'],
              };
            }).toList();
      }
    } catch (e) {
      print('Error fetching banks: $e');
    } finally {
      isLoading(false);
    }
  }

  Future<void> fetchAccountsOfUserByBank(String bankId) async {
    try {
      isLoading(true);
      final token = getToken();
      final userId = box.read('user_id')?.toString();
      if (token.isEmpty || userId == null) return;

      final response = await http.get(
        Uri.parse('$baseUrl/api/transfer/accounts/$userId/$bankId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        accounts.value =
            data.map<Map<String, String>>((account) {
              return {
                'id': account['Id_Account'].toString(),
                'account_num': account['Account_Num'].toString(),
                'display': account['display'],
              };
            }).toList();
      }
    } catch (e) {
      print('Error fetching accounts: $e');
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
        selectedSenderAccount.value = accountId;
        selectedAccountNum.value = selected['account_num'];
        print('تم اختيار الحساب: ${selected['account_num']}');
      }
    }
  }

  Future<void> fetchCurrencies() async {
    try {
      isLoading(true);
      final token = getToken();
      if (token.isEmpty) return;

      final response = await http.get(
        Uri.parse('$baseUrl/api/transfer/currencies'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        currencies.value =
            data.map<String>((currency) {
              return currency['Name_Currency'].toString();
            }).toList();
        if (currencies.isNotEmpty && selectedCurrency.value == null) {
          selectedCurrency.value = currencies.first;
        }
      }
    } catch (e) {
      print('Error fetching currencies: $e');
    } finally {
      isLoading(false);
    }
  }

  Future<bool> executeCrossDeposit({
    required int senderBankId,
    required String senderAccount,
    required int receiverBankId,
    required String receiverAccount,
    required double amount,
    required int currencyId,
  }) async {
    try {
      isLoading(true);
      final token = getToken();

      if (receiverBankId == localBankId) {
        final isSenderBankA = senderBankId == 6;
        final senderUrl = isSenderBankA ? bankAUrl : bankBUrl;

        final checkResponse = await http.post(
          Uri.parse('$senderUrl/api/account/check-balance'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode({
            'accountNumber': selectedAccountNum.toString(),
            'amount': amount,
          }),
        );

        if (checkResponse.statusCode != 200 ||
            !jsonDecode(checkResponse.body)['enough']) {
          print('الرصيد غير كافٍ');
          return false;
        }

        final withdrawResponse = await http.post(
          Uri.parse('$senderUrl/api/account/withdraw'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode({
            'accountNumber': selectedAccountNum.toString(),
            'amount': amount,
          }),
        );

        if (withdrawResponse.statusCode != 200) {
          print('فشل في الخصم من البنك الخارجي');
          return false;
        }

        final recordResponse = await http.post(
          Uri.parse('$baseUrl/api/transfer/deposit'),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode({
            'senderBankId': senderBankId,
            'senderAccount': senderAccount,
            'receiverAccount': receiverAccount,
            'amount': amount,
            'currencyId': currencyId,
          }),
        );

        if (recordResponse.statusCode == 200) {
          print('تم الإيداع في البنك المحلي');
          return true;
        } else {
          print('فشل تسجيل الإيداع في البنك المحلي');
          return false;
        }
      }

      final isSenderBankA = senderBankId == 6;
      final senderUrl = isSenderBankA ? bankAUrl : bankBUrl;
      final receiverUrl = isSenderBankA ? bankBUrl : bankAUrl;

      final checkResponse = await http.post(
        Uri.parse('$senderUrl/api/account/check-balance'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'accountNumber': selectedAccountNum.toString(),
          'amount': amount,
        }),
      );

      if (checkResponse.statusCode != 200) {
        print('فشل التحقق من الرصيد');
        return false;
      }

      final checkResult = jsonDecode(checkResponse.body);
      if (checkResult['enough'] != true) {
        print('لا يوجد رصيد كافٍ');
        return false;
      }

      final withdrawResponse = await http.post(
        Uri.parse('$senderUrl/api/account/withdraw'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'accountNumber': selectedAccountNum.toString(),
          'amount': amount,
        }),
      );

      if (withdrawResponse.statusCode != 200) {
        print('فشل في خصم الرصيد من المرسل');
        return false;
      }

      final verifyReceiverResponse = await http.post(
        Uri.parse('$receiverUrl/api/account/verify'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'accountNumber': receiverAccount}),
      );

      if (verifyReceiverResponse.statusCode != 200) {
        print('فشل في التحقق من حساب المستقبل');
        return false;
      }

      final verifyResult = jsonDecode(verifyReceiverResponse.body);
      if (verifyResult['matched'] != true) {
        print('حساب المستقبل غير موجود');
        return false;
      }

      final depositResponse = await http.post(
        Uri.parse('$receiverUrl/api/account/deposit'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'accountNumber': receiverAccount, 'amount': amount}),
      );

      if (depositResponse.statusCode == 200) {
        print('تم التحويل بنجاح');
        return true;
      } else {
        print('فشل في الإيداع لدى المستقبل');
        return false;
      }
    } catch (e) {
      print('خطأ أثناء التحويل: $e');
      return false;
    } finally {
      isLoading(false);
    }
  }

  int getCurrencyId(String currencyName) {
    return currencyIds[currencyName] ?? 1;
  }

  String getToken() {
    return box.read('token') ?? '';
  }

  String getBankName(String bankId) {
    final bank = externalBanks.firstWhere(
      (b) => b['id'] == bankId,
      orElse: () => {'name': 'غير معروف'},
    );
    return bank['name']!;
  }
}
