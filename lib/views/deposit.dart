import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../utils/constants.dart';
import '../controllers/deposit_controller.dart';

class DepositPage extends StatefulWidget {
  const DepositPage({super.key});

  @override
  State<DepositPage> createState() => _DepositPageState();
}

class _DepositPageState extends State<DepositPage> {
  final DepositController controller = Get.put(DepositController());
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
    controller.loadExternalBanks();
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
        'إيداع بين البنوك',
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
            Obx(
              () => _buildDropdownAccounts(
                'اختر بنك المرسل ',
                controller.externalBanks,
                controller.selectedSenderBank.value,
                (val) {
                  controller.selectedSenderBank.value = val!;
                  controller.selectedSenderAccount.value = null;
                  controller.fetchAccountsOfUserByBank(val);
                },
              ),
            ),
            const SizedBox(height: 20),
            Obx(
              () =>
                  controller.accounts.isEmpty
                      ? const Text('لا توجد حسابات في هذا البنك')
                      : _buildDropdownAccounts(
                        'اختر الحساب المرسل منه',
                        controller.accounts,
                        controller.selectedSenderAccount.value,
                        (val) {
                          controller.onAccountSelected(val);
                        },
                      ),
            ),
            const SizedBox(height: 20),
            Obx(
              () => _buildDropdownBanks(
                'اختر البنك المستقبل',
                controller.externalBanks,
                controller.selectedReceiverBank.value,
                (val) {
                  controller.selectedReceiverBank.value = val!;
                },
              ),
            ),
            const SizedBox(height: 20),
            _buildTextField(
              'رقم الحساب المستقبل',
              _receiverAccountController,
              TextInputType.text,
            ),
            const SizedBox(height: 20),
            Obx(() {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'اختر نوع العملة',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: DropdownButton<String>(
                      isExpanded: true,
                      value: controller.selectedCurrency.value,
                      hint: const Text('اختر العملة'),
                      underline: const SizedBox(),
                      items:
                          controller.currencies.map((currencyName) {
                            return DropdownMenuItem<String>(
                              value: currencyName,
                              child: Text(currencyName),
                            );
                          }).toList(),
                      onChanged: (value) {
                        controller.selectedCurrency.value = value;
                      },
                    ),
                  ),
                ],
              );
            }),

            const SizedBox(height: 20),
            _buildTextField('المبلغ', _amountController, TextInputType.number),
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
    );
  }

  Widget _buildDropdownAccounts(
    String label,
    List<Map<String, String>> items,
    String? value,
    void Function(String?) onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: value,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
          items:
              items.map((item) {
                return DropdownMenuItem<String>(
                  value: item['id'],
                  child: Text(item['display'] ?? 'حساب بدون اسم'),
                );
              }).toList(),
          onChanged: onChanged,
          hint: Text(label),
        ),
      ],
    );
  }

  Widget _buildDropdownBanks(
    String label,
    List<Map<String, String>> items,
    String? value,
    void Function(String?) onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: value != '' ? value : null,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
          items:
              items
                  .map(
                    (item) => DropdownMenuItem(
                      value: item['id'],
                      child: Text(item['name']!),
                    ),
                  )
                  .toList(),
          onChanged: onChanged,
          hint: Text(label),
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
        onPressed: _isTransferring ? null : _executeTransfer,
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
                : const Text('بدء التحويل', style: TextStyle(fontSize: 18)),
      ),
    );
  }

  Future<void> _executeTransfer() async {
    setState(() {
      _errorMessage = null;
      _isTransferring = true;
    });

    final senderBankId = controller.selectedSenderBank.value;
    final senderAccount = controller.selectedSenderAccount.value;
    final receiverBankId = controller.selectedReceiverBank.value;
    final currency = controller.selectedCurrency.value;
    final receiverAccount = _receiverAccountController.text.trim();

    if (senderBankId == null ||
        senderAccount == null ||
        receiverBankId == null ||
        currency == null ||
        receiverAccount.isEmpty ||
        _amountController.text.isEmpty) {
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

    // ✅ عرض تأكيد قبل التنفيذ
    final confirm = await Get.dialog<bool>(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'تأكيد التحويل',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              //Text('📤 البنك المرسل: ${controller.getBankName(int.parse(senderBankId))}'),
              Text('💳 الحساب: ${controller.selectedAccountNum.value}'),
              Text('💱 العملة: $currency'),
              const Divider(height: 32),
              //Text('📥 البنك المستقبل: ${controller.getBankName(int.parse(receiverBankId))}'),
              Text('💳 الحساب: $receiverAccount'),
              Text('💱 العملة: $currency'),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(result: false),
                      child: const Text('إلغاء'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Get.back(result: true),
                      child: const Text('تأكيد'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (confirm != true) {
      setState(() => _isTransferring = false);
      return;
    }

    try {
      final success = await controller.executeCrossDeposit(
        senderBankId: int.parse(senderBankId),
        senderAccount: senderAccount,
        receiverBankId: int.parse(receiverBankId),
        receiverAccount: receiverAccount,
        amount: amount,
        currencyId: controller.getCurrencyId(currency),
      );

      if (success) {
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
                    'تمت العملية بنجاح!',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'تم تحويل مبلغ ${_amountController.text} ريال',
                    style: TextStyle(fontSize: 16),
                  ),
                  Text(
                    'من الحساب: ${controller.selectedAccountNum.value}',
                    style: TextStyle(fontSize: 16),
                  ),
                  Text(
                    'إلى الحساب: $receiverAccount',
                    style: TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Get.toNamed('/deposit-type');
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
        setState(() {
          _errorMessage = 'فشل في التحويل. يرجى المحاولة لاحقًا';
          _isTransferring = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'حدث خطأ غير متوقع: ${e.toString()}';
        _isTransferring = false;
      });
    }
  }
}
