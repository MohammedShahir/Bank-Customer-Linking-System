import 'dart:async';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../config.dart';

class HomeController extends GetxController {
  var isLoading = true.obs;
  var currentIndex = 0.obs;
  var accounts = <Map<String, dynamic>>[].obs;
  var currencies = <String>[].obs;
  var selectedCurrency = 'الكل'.obs;
  var filteredAccounts = <Map<String, dynamic>>[].obs;

  // إضافة مؤقت للتحديث التلقائي
  Timer? _autoRefreshTimer;

  @override
  void onInit() {
    super.onInit();
    // تحميل الحسابات أول مرة
    _loadInitialAccounts();
    // بدء التحديث التلقائي
    // _startAutoRefresh();
  }

  @override
  void onClose() {
    // إيقاف المؤقت عند إغلاق الصفحة
    _autoRefreshTimer?.cancel();
    super.onClose();
  }

  // تحميل الحسابات أول مرة
  void _loadInitialAccounts() {
    final userId = GetStorage().read('user_id');
    if (userId != null) {
      fetchCustomerAccounts(userId.toString());
    } else {
      print('لم يتم العثور على مستخدم');
      isLoading(false);
    }
  }

  // بدء التحديث التلقائي كل 5 ثوانٍ
  // void _startAutoRefresh() {
  //   _autoRefreshTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
  //     // التحديث فقط إذا لم يكن هناك تحميل حالياً
  //     if (!isLoading.value) {
  //       _loadInitialAccounts();
  //       print('تم التحديث التلقائي للحسابات');
  //     }
  //   });
  // }

  Future<void> fetchCustomerAccounts(String id) async {
    try {
      isLoading(true);
      final token = GetStorage().read('token') ?? '';

      final response = await http.get(
        Uri.parse('${AppConfig.baseUrl}:3060/api/customer/by-currencies/$id'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        accounts.value =
            data
                .map(
                  (item) => {
                    'name': item['Name_CST_AR'],
                    'account_number': item['Account_Num'],
                    'currency': item['Name_Currency'],
                    'balance': item['Amount'].toString(),
                  },
                )
                .toList();

        final uniqueCurrencies =
            accounts.map((acc) => acc['currency'] as String).toSet().toList();
        uniqueCurrencies.insert(0, 'الكل');
        currencies.value = uniqueCurrencies;
        filteredAccounts.value = accounts;
      } else {
        Get.snackbar('خطأ', 'فشل في تحميل الحسابات');
      }
    } catch (e) {
      Get.snackbar('خطأ', 'فشل الاتصال بالخادم: $e');
    } finally {
      isLoading(false);
    }
  }

  // دالة لتصفية الحسابات حسب العملة
  void filterAccountsByCurrency(String currency) {
    if (currency == 'الكل') {
      filteredAccounts.value = accounts;
    } else {
      filteredAccounts.value =
          accounts.where((account) => account['currency'] == currency).toList();
    }
    currentIndex.value = 0;
  }

  Map<String, dynamic> get currentAccount =>
      accounts.isNotEmpty ? accounts[currentIndex.value] : {};
}
