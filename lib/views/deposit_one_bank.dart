import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../utils/constants.dart';
import '../controllers/deposit_one_bank_controller.dart';

class DepositOneBank extends StatefulWidget {
  const DepositOneBank({super.key});

  @override
  State<DepositOneBank> createState() => _DepositOneBankState();
}

class _DepositOneBankState extends State<DepositOneBank> {
  final DepositOneBankController controller = Get.put(
    DepositOneBankController(),
  );
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  final TextEditingController _receiverAccountController =
      TextEditingController();

  String? _errorMessage;
  bool _isTransferring = false;

  @override
  void dispose() {
    _amountController.dispose();
    _notesController.dispose();
    _receiverAccountController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    controller.fetchAccounts();
    controller.fetchCurrencies();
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
          title: AppTitle.styledTitleWithBack(
            () => Get.toNamed('/deposit-type'),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildTitle(),
              const SizedBox(height: 16),
              Expanded(child: _buildTransferForm()),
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
        'إيداع',
        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildTransferForm() {
    return SingleChildScrollView(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Obx(
          () => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (controller.accounts.isEmpty)
                const Text('لا توجد حسابات متاحة')
              else
                _buildAccountDropdown(),
              const SizedBox(height: 20),
              _buildTextField(
                'رقم الحساب المستقبل',
                _receiverAccountController,
                TextInputType.text,
              ),
              const SizedBox(height: 20),
              _buildTextField(
                'المبلغ',
                _amountController,
                TextInputType.number,
              ),
              const SizedBox(height: 20),
              Obx(() {
                if (controller.currencies.isEmpty) {
                  return const Text('لا توجد عملات متاحة');
                }
                return DropdownButtonFormField<int>(
                  value:
                      controller.selectedCurrencyId.value == 0
                          ? null
                          : controller.selectedCurrencyId.value,
                  items:
                      controller.currencies.map((currency) {
                        return DropdownMenuItem<int>(
                          value: currency['id'],
                          child: Text(currency['name']),
                        );
                      }).toList(),
                  onChanged: (val) {
                    controller.selectedCurrencyId.value = val!;
                  },
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  hint: const Text('اختر نوع العملة'),
                );
              }),
              const SizedBox(height: 20),
              _buildTextField(
                'ملاحظات',
                _notesController,
                TextInputType.text,
                maxLines: 3,
              ),
              const SizedBox(height: 30),
              const Divider(thickness: 1, color: Colors.grey),
              const SizedBox(height: 20),
              _buildSubmitButton(),
              if (_errorMessage != null) ...[
                const SizedBox(height: 10),
                Center(
                  child: Text(
                    _errorMessage!,
                    style: const TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAccountDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'اختر الحساب المرسل منه',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: controller.selectedSenderAccount.value,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
          items:
              controller.accounts.map((account) {
                return DropdownMenuItem<String>(
                  value: account['id'],
                  child: Text(account['display']!),
                );
              }).toList(),
          onChanged: (value) {
            controller.selectedSenderAccount.value = value!;
          },
          hint: const Text('اختر الحساب'),
        ),
      ],
    );
  }

  Widget _buildTextField(
    String hint,
    TextEditingController controller,
    TextInputType type, {
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: type,
      maxLines: maxLines,
      decoration: InputDecoration(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        hintText: hint,
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isTransferring ? null : _initiateTransfer,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child:
            _isTransferring
                ? const CircularProgressIndicator(color: Colors.white)
                : const Text('إجراء التحويل', style: TextStyle(fontSize: 18)),
      ),
    );
  }

  Future<void> _initiateTransfer() async {
    setState(() {
      _errorMessage = null;
      _isTransferring = true;
    });

    final senderAccount = controller.selectedSenderAccount.value;
    final receiverAccount = _receiverAccountController.text.trim();
    final currencyId = controller.selectedCurrencyId.value;

    if (senderAccount == null ||
        senderAccount.isEmpty ||
        receiverAccount.isEmpty ||
        _amountController.text.isEmpty ||
        currencyId == 0) {
      setState(() {
        _errorMessage = 'يرجى تعبئة جميع الحقول المطلوبة';
        _isTransferring = false;
      });
      return;
    }

    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      setState(() {
        _errorMessage = 'المبلغ المدخل غير صالح';
        _isTransferring = false;
      });
      return;
    }

    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('تأكيد التحويل'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('هل تريد تحويل مبلغ $amount؟'),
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

    if (confirmed != true) {
      setState(() => _isTransferring = false);
      return;
    }

    final success = await controller.performInternalDeposit(
      senderAccountId: senderAccount,
      receiverAccountNum: receiverAccount,
      amount: amount,
      currencyId: currencyId,
      notes: _notesController.text.trim(),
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
                const Icon(Icons.check_circle, color: Colors.green, size: 60),
                const SizedBox(height: 16),
                const Text(
                  'تم التحويل بنجاح!',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Text('تم تحويل مبلغ $amount'),
                Text('من الحساب: $senderAccount'),
                Text('إلى الحساب: $receiverAccount'),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    Get.back();
                    Navigator.pop(context);
                  },
                  child: const Text('حسنًا'),
                ),
              ],
            ),
          ),
        ),
      );
    } else {
      setState(() {
        _errorMessage = 'فشل في تنفيذ العملية، يرجى المحاولة لاحقًا';
        _isTransferring = false;
      });
    }
  }
}
