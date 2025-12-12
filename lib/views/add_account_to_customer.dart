import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../utils/constants.dart';
import '../controllers/add_account_controller.dart';

class AddAccountToCustomer extends StatefulWidget {
  const AddAccountToCustomer({super.key});

  @override
  State<AddAccountToCustomer> createState() => _AddAccountToCustomerState();
}

class _AddAccountToCustomerState extends State<AddAccountToCustomer> {
  final AddAccountController controller = Get.put(AddAccountController());

  String? _currentAccountNumber;
  //double? _currentInitialBalance;

  @override
  void initState() {
    super.initState();
    controller.loadCurrencies();
    controller.loadBanks();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.secondaryColor,
        appBar: AppBar(
          backgroundColor: AppColors.secondaryColor,
          elevation: 0,
          automaticallyImplyLeading: false,
          title: AppTitle.styledTitleWithBack(() => Get.toNamed('/account')),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildTitle(),
              const SizedBox(height: 16),
              Expanded(child: _buildForm()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Text(
        'إضافة بنك وحسابات جديدة',
        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildForm() {
    return SingleChildScrollView(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'معلومات البنك',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Obx(() {
              return DropdownButtonFormField<Map<String, dynamic>>(
                value: controller.selectedBank.value,
                items:
                    controller.banks.map((bank) {
                      return DropdownMenuItem(
                        value: bank,
                        child: Text(bank['name']),
                      );
                    }).toList(),
                onChanged: (val) => controller.selectedBank.value = val,
                decoration: InputDecoration(
                  labelText: 'اختر البنك',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
              );
            }),
            const SizedBox(height: 30),
            const Divider(thickness: 1, color: Colors.grey),
            const SizedBox(height: 20),
            const Text(
              'الحسابات المراد إضافتها',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Obx(
              () =>
                  controller.addedAccounts.isNotEmpty
                      ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'الحسابات المضافة:',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ...controller.addedAccounts.map(
                            (account) => _buildAccountItem(account),
                          ),
                          const SizedBox(height: 20),
                        ],
                      )
                      : const SizedBox(),
            ),
            _buildAccountForm(),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton(
                  onPressed: _addAccount,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                  ),
                  child: const Text('إضافة حساب'),
                ),
                ElevatedButton(
                  onPressed: _submitForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                  ),
                  child: const Text('حفظ البنك والحسابات'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Obx(
              () =>
                  controller.isLoading.value
                      ? const Center(child: CircularProgressIndicator())
                      : const SizedBox(),
            ),
            Obx(
              () =>
                  controller.errorMessage.value != null
                      ? Center(
                        child: Text(
                          controller.errorMessage.value!,
                          style: const TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      )
                      : const SizedBox(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccountForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        const Text(
          'إضافة حساب جديد:',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        TextFormField(
          decoration: InputDecoration(
            labelText: 'رقم الحساب',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
          onChanged: (value) => _currentAccountNumber = value,
        ),
        const SizedBox(height: 20),
        _buildCurrencyDropdown(),
        // const SizedBox(height: 20),
        // TextFormField(
        //   decoration: InputDecoration(
        //     labelText: 'الرصيد الابتدائي',
        //     border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        //     contentPadding: const EdgeInsets.symmetric(
        //       horizontal: 16,
        //       vertical: 14,
        //     ),
        //   ),
        //   keyboardType: TextInputType.number,
        //   onChanged: (value) => _currentInitialBalance = double.tryParse(value),
        // ),
      ],
    );
  }

  Widget _buildCurrencyDropdown() {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }
      return DropdownButtonFormField<String>(
        value: controller.selectedCurrency.value,
        items:
            controller.currencies
                .map(
                  (currency) =>
                      DropdownMenuItem(value: currency, child: Text(currency)),
                )
                .toList(),
        onChanged: (value) => controller.selectedCurrency.value = value!,
        decoration: InputDecoration(
          labelText: 'اختر العملة',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
      );
    });
  }

  Widget _buildAccountItem(Map<String, dynamic> account) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        title: Text('رقم الحساب: ${account['accountNumber']}'),
        subtitle: Text(
          'العملة: ${account['currency']} - الرصيد: ${account['initialBalance']}',
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete, color: Colors.red),
          onPressed: () => controller.removeAccount(account),
        ),
      ),
    );
  }

  void _addAccount() {
    FocusScope.of(context).unfocus();
    if (_currentAccountNumber == null ||
        controller.selectedCurrency.value == null) {
      Get.snackbar('خطأ', 'يرجى تعبئة جميع حقول الحساب');
      return;
    }

    controller.addAccount(
      accountNumber: _currentAccountNumber!,
      currency: controller.selectedCurrency.value!,
      //initialBalance: _currentInitialBalance!,
    );

    _currentAccountNumber = null;
    controller.selectedCurrency.value = null;
    //_currentInitialBalance = null;

    Get.snackbar('نجاح', 'تم إضافة الحساب بنجاح');
  }

  void _submitForm() {
    if (controller.selectedBank.value == null) {
      Get.snackbar('خطأ', 'يرجى اختيار البنك أولاً');
      return;
    }

    if (controller.addedAccounts.isEmpty) {
      Get.snackbar('تحذير', 'يرجى إضافة حساب واحد على الأقل');
      return;
    }

    controller.submitForm();
  }
}
