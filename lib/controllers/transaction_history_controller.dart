import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../config.dart';

class BclsTransactionController extends GetxController {
  final isLoading = false.obs;
  final transactions = [].obs;

  final box = GetStorage();
  final String baseUrl = '${AppConfig.baseUrl}:3060/api';

  @override
  void onInit() {
    fetchTransactions();
    super.onInit();
  }

  void fetchTransactions() async {
    isLoading.value = true;

    final userId = box.read('user_id');
    final token = box.read('token');

    if (userId == null || token == null) {
      print('لا يوجد user_id أو token في التخزين المحلي');
      transactions.clear();
      isLoading.value = false;
      return;
    }

    final url = Uri.parse('$baseUrl/operations/transactions/user/$userId');

    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        transactions.value = json.decode(response.body);
      } else {
        print('فشل في جلب العمليات: ${response.statusCode}');
        transactions.clear();
      }
    } catch (e) {
      print('Error fetching transactions: $e');
      transactions.clear();
    } finally {
      isLoading.value = false;
    }
  }
}
