import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:bcls/controllers/payment_controller.dart';
import '../utils/constants.dart';

class PaymentPage extends StatelessWidget {
  PaymentPage({super.key});

  final PaymentController controller = Get.put(PaymentController());
  final TextEditingController _posController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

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
          title: AppTitle.styledTitleWithBack(() => Get.toNamed('/home')),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTitle(),
              const SizedBox(height: 20),
              _buildPaymentForm(),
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
        'دفع المشتريات',
        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildPaymentForm() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            blurRadius: 10,
            spreadRadius: 3,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.accounts.isEmpty) {
          return const Center(child: Text('لا توجد حسابات متاحة'));
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildFormField('من حساب', _buildAccountDropdown()),
            const SizedBox(height: 20),
            _buildFormField('العملة', _buildCurrencyDropdown()),
            const SizedBox(height: 20),
            _buildFormField('رقم نقطة البيع', _buildTextField(_posController)),
            const SizedBox(height: 20),
            _buildFormField(
              'المبلغ',
              _buildTextField(_amountController, isAmount: true),
            ),
            const SizedBox(height: 20),
            _buildFormField('ملاحظات', _buildNotesField()),
            const SizedBox(height: 20),
            _buildActionButtons(),
            const SizedBox(height: 15),
            if (controller.errorMessage.isNotEmpty) _buildErrorMessage(),
          ],
        );
      }),
    );
  }

  Widget _buildFormField(String title, Widget field) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        field,
      ],
    );
  }

  Widget _buildAccountDropdown() {
    return Obx(() {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey),
          borderRadius: BorderRadius.circular(10),
        ),
        child: DropdownButton<String>(
          value: controller.selectedAccount.value,
          hint: const Text(
            'اختر الحساب',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
          isExpanded: true,
          underline: const SizedBox(),
          icon: const Icon(Icons.arrow_drop_down),
          items:
              controller.accounts.map((account) {
                return DropdownMenuItem<String>(
                  value: account['id'],
                  child: Text(
                    account['display'],
                    style: const TextStyle(fontSize: 16),
                  ),
                );
              }).toList(),
          onChanged: (value) {
            controller.onAccountSelected(value);
          },
        ),
      );
    });
  }

  Widget _buildTextField(
    TextEditingController controller, {
    bool isAmount = false,
  }) {
    return TextField(
      controller: controller,
      keyboardType: isAmount ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 15,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.grey),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.grey),
        ),
      ),
    );
  }

  Widget _buildNotesField() {
    return TextField(
      controller: _notesController,
      maxLines: 3,
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 15,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.grey),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.grey),
        ),
      ),
    );
  }

  Widget _buildCurrencyDropdown() {
    return Obx(() {
      if (controller.currencies.isEmpty) {
        return const Text('لا توجد عملات متاحة');
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: DropdownButton<int>(
                isExpanded: true,
                value: controller.selectedCurrencyId.value,
                underline: const SizedBox(),
                icon: const Icon(Icons.arrow_drop_down),
                hint: const Text(
                  'اختر العملة',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
                items:
                    controller.currencies.map((currency) {
                      return DropdownMenuItem<int>(
                        value: currency['id'],
                        child: Text(
                          currency['name'],
                          style: const TextStyle(fontSize: 16),
                        ),
                      );
                    }).toList(),
                onChanged: (value) {
                  controller.selectedCurrencyId.value = value;
                },
              ),
            ),
          ),
        ],
      );
    });
  }

  Widget _buildActionButtons() {
    return Obx(
      () => SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed:
              controller.isProcessing.value
                  ? null
                  : () async {
                    final amount = _amountController.text.trim();
                    final senderAccount = controller.selectedAccountNum.value;
                    final receiverAccount = _posController.text.trim();

                    final confirmed = await Get.dialog<bool>(
                      AlertDialog(
                        title: const Text('تأكيد الدفع'),
                        content: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('هل تريد دفع مبلغ $amount؟'),
                            const SizedBox(height: 10),
                            Text('من الحساب: $senderAccount'),
                            Text('إلى الحساب: $receiverAccount'),
                          ],
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Get.back(result: false),
                            child: const Text('إلغاء'),
                          ),
                          ElevatedButton(
                            onPressed: () => Get.back(result: true),
                            child: const Text('تأكيد'),
                          ),
                        ],
                      ),
                    );

                    if (confirmed != true) return;

                    final success = await controller.processPayment(
                      posNumber: _posController.text.trim(),
                      amount: amount,
                      notes: _notesController.text.trim(),
                      currencyId: controller.selectedCurrencyId.value!,
                    );

                    if (success) {
                      await Get.dialog(
                        Dialog(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.check_circle,
                                  color: Colors.green,
                                  size: 60,
                                ),
                                const SizedBox(height: 16),
                                const Text(
                                  'تم الدفع بنجاح!',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text('تم دفع مبلغ $amount'),
                                Text('من الحساب: $senderAccount'),
                                Text('إلى الحساب: $receiverAccount'),
                                const SizedBox(height: 24),
                                ElevatedButton(
                                  onPressed: () {
                                    Get.back(); // إغلاق الـ Dialog
                                    Navigator.of(
                                      Get.context!,
                                    ).pop(); // العودة للخلف
                                  },
                                  child: const Text('حسنًا'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }
                  },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryColor,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child:
              controller.isProcessing.value
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('إجراء الدفع', style: TextStyle(fontSize: 18)),
        ),
      ),
    );
  }

  Widget _buildErrorMessage() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red[50],
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.red[200]!),
      ),
      child: Text(
        controller.errorMessage.value,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
      ),
    );
  }
}
