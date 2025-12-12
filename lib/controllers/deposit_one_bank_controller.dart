import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:get_storage/get_storage.dart';
import '../config.dart';

class DepositOneBankController extends GetxController {
  final box = GetStorage();
  var isLoading = false.obs;
  RxList<Map<String, dynamic>> currencies = <Map<String, dynamic>>[].obs;

  var accounts = <Map<String, String>>[].obs;
  var selectedSenderAccount = Rxn<String>();
  var selectedCurrencyId = 0.obs;

  final String baseUrl = '${AppConfig.baseUrl}:3060';

  @override
  void onInit() {
    super.onInit();
    fetchAccounts();
    fetchCurrencies();
  }

  Future<void> fetchAccounts() async {
    try {
      isLoading(true);
      final token = getToken();
      if (token.isEmpty) return;

      final response = await http.post(
        Uri.parse('$baseUrl/api/transfer/accounts/by-bank-and-customer'),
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
        print('Failed to load accounts: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching accounts: $e');
    } finally {
      isLoading(false);
    }
  }

  Future<void> fetchCurrencies() async {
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
            data.map<Map<String, dynamic>>((currency) {
              return {
                'id': currency['Id_Currency'],
                'name': currency['Name_Currency'],
              };
            }).toList();
      } else {
        print('Failed to load currencies: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching currencies: $e');
    } finally {
      isLoading(false);
    }
  }

  Future<bool> performInternalDeposit({
    required String senderAccountId,
    required String receiverAccountNum,
    required double amount,
    required int currencyId,
    String? notes,
  }) async {
    try {
      isLoading(true);
      final token = getToken();

      final response = await http.post(
        Uri.parse('$baseUrl/api/deposit/internal'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'senderAccountId': senderAccountId,
          'receiverAccountNum': receiverAccountNum,
          'amount': amount,
          'currencyId': currencyId,
          'notes': notes ?? '',
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['success'] == true;
      } else {
        print('Internal deposit failed: ${response.body}');
        return false;
      }
    } catch (e) {
      print('Error during internal deposit: $e');
      return false;
    } finally {
      isLoading(false);
    }
  }

  String getToken() {
    return box.read('token') ?? '';
  }
}
