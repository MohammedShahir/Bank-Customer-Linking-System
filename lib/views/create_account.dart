import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/create_account_controller.dart';
import '../utils/constants.dart';

class PasswordFieldWithValidation extends StatefulWidget {
  final TextEditingController controller;

  const PasswordFieldWithValidation({super.key, required this.controller});

  @override
  _PasswordFieldWithValidationState createState() =>
      _PasswordFieldWithValidationState();
}

class _PasswordFieldWithValidationState
    extends State<PasswordFieldWithValidation> {
  bool _obscurePassword = true;
  final RegExp _upperCaseRegExp = RegExp(r'[A-Z]');
  final RegExp _digitRegExp = RegExp(r'[0-9]');
  final RegExp _specialCharRegExp = RegExp(r'[!@#$%^&*(),.?":{}|<>]');

  bool get _isMinLength => widget.controller.text.length >= 8;
  bool get _hasUpperCase => _upperCaseRegExp.hasMatch(widget.controller.text);
  bool get _hasDigit => _digitRegExp.hasMatch(widget.controller.text);
  bool get _hasSpecialChar =>
      _specialCharRegExp.hasMatch(widget.controller.text);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextFormField(
          controller: widget.controller,
          obscureText: _obscurePassword,
          onChanged: (value) => setState(() {}),
          validator: (value) {
            if (value == null || value.isEmpty) return 'حقل مطلوب';
            if (value.length < 8) {
              return 'يجب أن تكون كلمة السر على الأقل 8 أحرف';
            }
            if (!_upperCaseRegExp.hasMatch(value)) {
              return 'يجب أن تحتوي على حرف كبير واحد على الأقل';
            }
            if (!_digitRegExp.hasMatch(value)) {
              return 'يجب أن تحتوي على رقم واحد على الأقل';
            }
            if (!_specialCharRegExp.hasMatch(value)) {
              return 'يجب أن تحتوي على رمز خاص واحد على الأقل';
            }
            return null;
          },
          decoration: InputDecoration(
            labelText: 'كلمة السر',
            suffixIcon: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(
                    _obscurePassword ? Icons.visibility_off : Icons.visibility,
                    color: Colors.grey,
                  ),
                  onPressed:
                      () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                ),
                if (_isMinLength &&
                    _hasUpperCase &&
                    _hasDigit &&
                    _hasSpecialChar)
                  const Icon(Icons.check_circle, color: Colors.green),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        _buildValidationRow('8 أحرف على الأقل', _isMinLength),
        _buildValidationRow('حرف كبير واحد على الأقل', _hasUpperCase),
        _buildValidationRow('رقم واحد على الأقل', _hasDigit),
        _buildValidationRow('رمز خاص واحد على الأقل', _hasSpecialChar),
      ],
    );
  }

  Widget _buildValidationRow(String text, bool isValid) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: isValid ? Colors.green : Colors.transparent,
              border: Border.all(color: Colors.grey),
              borderRadius: BorderRadius.circular(4),
            ),
            child:
                isValid
                    ? const Icon(Icons.check, size: 14, color: Colors.white)
                    : null,
          ),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(
              color: isValid ? Colors.green : Colors.grey,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class OpenAccountPage extends StatefulWidget {
  const OpenAccountPage({super.key});

  @override
  _OpenAccountPageState createState() => _OpenAccountPageState();
}

class _OpenAccountPageState extends State<OpenAccountPage> {
  final CreateAccountController controller = Get.put(CreateAccountController());
  final _formKey = GlobalKey<FormState>();

  // دالة لفتح اختيار تاريخ
  Future<void> _selectDate(
    BuildContext context,
    Rxn<DateTime> selectedDate,
  ) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate.value ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      locale: const Locale('ar'),
    );
    if (picked != null) {
      selectedDate.value = picked;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'إنشاء حساب جديد',
            style: TextStyle(color: Colors.white),
          ),
          backgroundColor: AppColors.secondaryColor,
          centerTitle: true,
          iconTheme: const IconThemeData(color: Colors.white),
        ),
        body: Obx(() {
          if (controller.isLoading.value) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: AppColors.primaryColor),
                  const SizedBox(height: 20),
                  const Text('جاري تحميل البيانات...'),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                children: [
                  _buildPersonalInfoSection(context),
                  const SizedBox(height: 20),
                  _buildContactInfoSection(),
                  const SizedBox(height: 20),
                  _buildCustomerPassword(),
                  const SizedBox(height: 30),
                  _buildActionButtons(),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildPersonalInfoSection(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              'المعلومات الشخصية',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            TextFormField(
              decoration: const InputDecoration(labelText: 'الاسم بالعربية'),
              onChanged: (val) => controller.nameAr.value = val,
              validator:
                  (val) =>
                      (val == null || val.isEmpty)
                          ? 'الرجاء إدخال الاسم'
                          : null,
            ),
            const SizedBox(height: 15),
            TextFormField(
              decoration: const InputDecoration(labelText: 'الاسم بالانجليزية'),
              onChanged: (val) => controller.nameEn.value = val,
              validator: (v) => v!.isEmpty ? 'حقل مطلوب' : null,
            ),
            const SizedBox(height: 15),
            Obx(
              () => DropdownButtonFormField<int>(
                decoration: const InputDecoration(labelText: 'الجنسية'),
                value: controller.selectedNationality.value,
                items:
                    controller.nationalities
                        .map(
                          (nat) => DropdownMenuItem<int>(
                            value: nat['id'] as int,
                            child: Text(nat['name'] as String),
                          ),
                        )
                        .toList(),
                onChanged: (val) => controller.selectedNationality.value = val,
                validator:
                    (val) => val == null ? 'الرجاء اختيار الجنسية' : null,
              ),
            ),
            const SizedBox(height: 15),
            Obx(
              () => DropdownButtonFormField<int>(
                decoration: const InputDecoration(labelText: 'الجنس'),
                value: controller.selectedGender.value,
                items:
                    controller.genders
                        .map(
                          (g) => DropdownMenuItem<int>(
                            value: g['id'] as int,
                            child: Text(g['name'] as String),
                          ),
                        )
                        .toList(),
                onChanged: (val) => controller.selectedGender.value = val,
                validator: (val) => val == null ? 'الرجاء اختيار الجنس' : null,
              ),
            ),
            const SizedBox(height: 15),
            Obx(
              () => InkWell(
                onTap: () => _selectDate(context, controller.selectedBirthDate),
                child: InputDecorator(
                  decoration: const InputDecoration(labelText: 'تاريخ الميلاد'),
                  child: Text(
                    controller.selectedBirthDate.value == null
                        ? 'اختر التاريخ'
                        : controller.selectedBirthDate.value!
                            .toLocal()
                            .toString()
                            .split(' ')[0],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 15),
            Obx(
              () => DropdownButtonFormField<int>(
                decoration: const InputDecoration(labelText: 'نوع الهوية'),
                value: controller.selectedIdType.value,
                items:
                    controller.idTypes
                        .map(
                          (id) => DropdownMenuItem<int>(
                            value: id['id'] as int,
                            child: Text(id['name'] as String),
                          ),
                        )
                        .toList(),
                onChanged: (val) => controller.selectedIdType.value = val,
                validator:
                    (val) => val == null ? 'الرجاء اختيار نوع الهوية' : null,
              ),
            ),
            const SizedBox(height: 15),
            TextFormField(
              decoration: const InputDecoration(labelText: 'رقم الهوية'),
              onChanged: (val) => controller.idNumber.value = val,
              validator: (v) => v!.isEmpty ? 'حقل مطلوب' : null,
            ),
            const SizedBox(height: 15),
            Obx(
              () => InkWell(
                onTap:
                    () => _selectDate(context, controller.selectedIdDateIssue),
                child: InputDecorator(
                  decoration: const InputDecoration(labelText: 'تاريخ الاصدار'),
                  child: Text(
                    controller.selectedIdDateIssue.value == null
                        ? 'اختر التاريخ'
                        : controller.selectedIdDateIssue.value!
                            .toLocal()
                            .toString()
                            .split(' ')[0],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 15),
            Obx(
              () => InkWell(
                onTap: () => _selectDate(context, controller.selectedIdDateEnd),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'تاريخ الانتهاء',
                  ),
                  child: Text(
                    controller.selectedIdDateEnd.value == null
                        ? 'اختر التاريخ'
                        : controller.selectedIdDateEnd.value!
                            .toLocal()
                            .toString()
                            .split(' ')[0],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 15),
            TextFormField(
              decoration: const InputDecoration(labelText: 'مكان اصدار الهوية'),
              onChanged: (val) => controller.idIssuePlace.value = val,
              validator: (v) => v!.isEmpty ? 'حقل مطلوب' : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactInfoSection() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              'معلومات الاتصال',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            TextFormField(
              decoration: const InputDecoration(labelText: 'رقم الهاتف'),
              onChanged: (val) => controller.phone.value = val,
              keyboardType: TextInputType.phone,
              validator: (v) => v!.isEmpty ? 'حقل مطلوب' : null,
            ),
            const SizedBox(height: 15),
            Obx(
              () => DropdownButtonFormField<int>(
                decoration: const InputDecoration(labelText: 'المحافظة'),
                value: controller.selectedProvince.value,
                items:
                    controller.Province.map(
                      (prov) => DropdownMenuItem<int>(
                        value: prov['id'] as int,
                        child: Text(prov['name'] as String),
                      ),
                    ).toList(),
                onChanged: (val) => controller.selectedProvince.value = val,
                validator:
                    (val) => val == null ? 'الرجاء اختيار المحافظة' : null,
              ),
            ),
            const SizedBox(height: 15),
            Obx(
              () => DropdownButtonFormField<int>(
                decoration: const InputDecoration(labelText: 'المديرية'),
                value: controller.selectedDirectorate.value,
                items:
                    controller.Directorate.map(
                      (prov) => DropdownMenuItem<int>(
                        value: prov['id'] as int,
                        child: Text(prov['name'] as String),
                      ),
                    ).toList(),
                onChanged: (val) => controller.selectedDirectorate.value = val,
                validator:
                    (val) => val == null ? 'الرجاء اختيار المديرية' : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomerPassword() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              'رمز الدخول',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            PasswordFieldWithValidation(
              controller: controller.customerPassword,
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: controller.confirmPassword,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'تأكيد كلمة المرور',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value != controller.customerPassword.text) {
                  return 'كلمتا المرور غير متطابقتين';
                }
                return null;
              },
            ),
            Obx(
              () =>
                  controller.passwordError.isNotEmpty
                      ? Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          controller.passwordError.value,
                          style: const TextStyle(color: Colors.red),
                        ),
                      )
                      : const SizedBox(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Obx(() {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed:
              controller.isLoading.value
                  ? null
                  : () {
                    if (_formKey.currentState!.validate() &&
                        controller.validatePasswords()) {
                      controller.submitForm();
                    }
                  },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryColor,
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
          child:
              controller.isLoading.value
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('إنشاء الحساب', style: TextStyle(fontSize: 18)),
        ),
      );
    });
  }
}
