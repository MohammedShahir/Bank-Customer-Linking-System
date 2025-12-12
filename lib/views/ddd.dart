// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:http/http.dart' as http;
// import '../utils/constants.dart';

// // Controller
// class OpenAccountController extends GetxController {
//   // حقول المستخدم
//   final nameAr = ''.obs;
//   final nameEn = ''.obs;
//   final phone = ''.obs;
//   final directorate = ''.obs;
//   final idNumber = ''.obs;
//   final idIssuePlace = ''.obs;
//   final customerPassword = ''.obs;

//   final selectedBirthDate = Rxn<DateTime>();
//   final selectedNationality = Rxn<int>();
//   final selectedGender = Rxn<int>();
//   final selectedProvince = Rxn<int>();
//   final selectedIdType = Rxn<int>();
//   final selectedIdDateIssue = Rxn<DateTime>();
//   final selectedIdDateEnd = Rxn<DateTime>();

//   final isLoading = false.obs;

//   // بيانات ثابتة للقوائم
//   final nationalities =
//       <Map<String, dynamic>>[
//         {'id': 1, 'name': 'سعودي'},
//         {'id': 2, 'name': 'مصري'},
//         {'id': 3, 'name': 'أردني'},
//       ].obs;

//   final genders =
//       <Map<String, dynamic>>[
//         {'id': 1, 'name': 'ذكر'},
//         {'id': 2, 'name': 'أنثى'},
//       ].obs;

//   final provinces =
//       <Map<String, dynamic>>[
//         {'id': 1, 'name': 'الرياض'},
//         {'id': 2, 'name': 'جدة'},
//         {'id': 3, 'name': 'الدمام'},
//       ].obs;

//   final idTypes =
//       <Map<String, dynamic>>[
//         {'id': 1, 'name': 'هوية وطنية'},
//         {'id': 2, 'name': 'جواز سفر'},
//       ].obs;

//   // إرسال البيانات عبر API لإنشاء الحساب
//   Future<void> submitForm() async {
//     // تحقق من البيانات المطلوبة (مثال)
//     if (nameAr.value.isEmpty ||
//         phone.value.isEmpty ||
//         customerPassword.value.isEmpty ||
//         selectedNationality.value == null ||
//         selectedGender.value == null) {
//       Get.snackbar('تنبيه', 'يرجى تعبئة الحقول المطلوبة');
//       return;
//     }

//     isLoading.value = true;

//     // رابط API (غيره بالرابط الصحيح)
//     const url = 'https://localhost:3060/api/account';

//     final body = {
//       "name_ar": nameAr.value,
//       "name_en": nameEn.value,
//       "phone": phone.value,
//       "directorate": directorate.value,
//       "id_number": idNumber.value,
//       "id_issue_place": idIssuePlace.value,
//       "password": customerPassword.value,
//       "birth_date": selectedBirthDate.value?.toIso8601String() ?? "",
//       "nationality_id": selectedNationality.value.toString(),
//       "gender_id": selectedGender.value.toString(),
//       "province_id": selectedProvince.value?.toString() ?? "",
//       "id_type_id": selectedIdType.value?.toString() ?? "",
//       "id_date_issue": selectedIdDateIssue.value?.toIso8601String() ?? "",
//       "id_date_end": selectedIdDateEnd.value?.toIso8601String() ?? "",
//     };

//     try {
//       final response = await http.post(
//         Uri.parse(url),
//         headers: {"Content-Type": "application/json"},
//         body: jsonEncode(body),
//       );

//       if (response.statusCode == 200 || response.statusCode == 201) {
//         Get.snackbar('نجاح', 'تم إنشاء الحساب بنجاح');
//         // يمكنك هنا إعادة تعيين الحقول أو التوجه لصفحة أخرى
//       } else {
//         Get.snackbar('خطأ', 'فشل في إنشاء الحساب: ${response.body}');
//       }
//     } catch (e) {
//       Get.snackbar('خطأ', 'حدث خطأ أثناء الإتصال بالخادم');
//     } finally {
//       isLoading.value = false;
//     }
//   }
// }

// class PasswordFieldWithValidation extends StatefulWidget {
//   final TextEditingController controller;

//   const PasswordFieldWithValidation({super.key, required this.controller});

//   @override
//   _PasswordFieldWithValidationState createState() =>
//       _PasswordFieldWithValidationState();
// }

// class _PasswordFieldWithValidationState
//     extends State<PasswordFieldWithValidation> {
//   bool _obscurePassword = true;
//   final RegExp _upperCaseRegExp = RegExp(r'[A-Z]');
//   final RegExp _digitRegExp = RegExp(r'[0-9]');
//   final RegExp _specialCharRegExp = RegExp(r'[!@#$%^&*(),.?":{}|<>]');

//   bool get _isMinLength => widget.controller.text.length >= 8;
//   bool get _hasUpperCase => _upperCaseRegExp.hasMatch(widget.controller.text);
//   bool get _hasDigit => _digitRegExp.hasMatch(widget.controller.text);
//   bool get _hasSpecialChar =>
//       _specialCharRegExp.hasMatch(widget.controller.text);

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         TextFormField(
//           controller: widget.controller,
//           obscureText: _obscurePassword,
//           onChanged: (value) => setState(() {}),
//           validator: (value) {
//             if (value == null || value.isEmpty) return 'حقل مطلوب';
//             if (value.length < 8) {
//               return 'يجب أن تكون كلمة السر على الأقل 8 أحرف';
//             }
//             if (!_upperCaseRegExp.hasMatch(value)) {
//               return 'يجب أن تحتوي على حرف كبير واحد على الأقل';
//             }
//             if (!_digitRegExp.hasMatch(value)) {
//               return 'يجب أن تحتوي على رقم واحد على الأقل';
//             }
//             if (!_specialCharRegExp.hasMatch(value)) {
//               return 'يجب أن تحتوي على رمز خاص واحد على الأقل';
//             }
//             return null;
//           },
//           decoration: InputDecoration(
//             labelText: 'كلمة السر',
//             suffixIcon: Row(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 IconButton(
//                   icon: Icon(
//                     _obscurePassword ? Icons.visibility_off : Icons.visibility,
//                     color: Colors.grey,
//                   ),
//                   onPressed: () =>
//                       setState(() => _obscurePassword = !_obscurePassword),
//                 ),
//                 if (_isMinLength &&
//                     _hasUpperCase &&
//                     _hasDigit &&
//                     _hasSpecialChar)
//                   const Icon(Icons.check_circle, color: Colors.green),
//               ],
//             ),
//           ),
//         ),
//         const SizedBox(height: 10),
//         _buildValidationRow('8 أحرف على الأقل', _isMinLength),
//         _buildValidationRow('حرف كبير واحد على الأقل', _hasUpperCase),
//         _buildValidationRow('رقم واحد على الأقل', _hasDigit),
//         _buildValidationRow('رمز خاص واحد على الأقل', _hasSpecialChar),
//       ],
//     );
//   }

//   Widget _buildValidationRow(String text, bool isValid) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 2),
//       child: Row(
//         children: [
//           AnimatedContainer(
//             duration: const Duration(milliseconds: 200),
//             width: 20,
//             height: 20,
//             decoration: BoxDecoration(
//               color: isValid ? Colors.green : Colors.transparent,
//               border: Border.all(color: Colors.grey),
//               borderRadius: BorderRadius.circular(4),
//             ),
//             child: isValid
//                 ? const Icon(Icons.check, size: 14, color: Colors.white)
//                 : null,
//           ),
//           const SizedBox(width: 8),
//           Text(text,
//               style: TextStyle(
//                 color: isValid ? Colors.green : Colors.grey,
//                 fontSize: 12,
//               )),
//         ],
//       ),
//     );
//   }
// }

// // UI الصفحة
// class OpenAccountPage extends StatelessWidget {
//   OpenAccountPage({super.key});

//   final OpenAccountController controller = Get.put(OpenAccountController());

//   final _formKey = GlobalKey<FormState>();

//   // دالة لفتح اختيار تاريخ
//   Future<void> _selectDate(
//     BuildContext context,
//     Rxn<DateTime> selectedDate,
//   ) async {
//     final picked = await showDatePicker(
//       context: context,
//       initialDate: selectedDate.value ?? DateTime.now(),
//       firstDate: DateTime(1900),
//       lastDate: DateTime.now(),
//       locale: const Locale('ar'),
//     );
//     if (picked != null) {
//       selectedDate.value = picked;
//     }
//   }



//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('إنشاء حساب جديد')),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(16),
//         child: Form(
//           key: _formKey,
//           child: Column(
//             children: [
//               // الاسم بالعربية
//               TextFormField(
//                 decoration: const InputDecoration(labelText: 'الاسم بالعربية'),
//                 onChanged: (val) => controller.nameAr.value = val,
//                 validator:
//                     (val) =>
//                         (val == null || val.isEmpty)
//                             ? 'الرجاء إدخال الاسم'
//                             : null,
//               ),

//               // الاسم بالانجليزية
//               TextFormField(
//                 decoration: const InputDecoration(
//                   labelText: 'الاسم بالإنجليزية',
//                 ),
//                 onChanged: (val) => controller.nameEn.value = val,
//               ),

//               // رقم الهاتف
//               TextFormField(
//                 decoration: const InputDecoration(labelText: 'رقم الهاتف'),
//                 keyboardType: TextInputType.phone,
//                 onChanged: (val) => controller.phone.value = val,
//                 validator:
//                     (val) =>
//                         (val == null || val.isEmpty)
//                             ? 'الرجاء إدخال رقم الهاتف'
//                             : null,
//               ),

//               // كلمة المرور
//               TextFormField(
//                 decoration: const InputDecoration(labelText: 'كلمة المرور'),
//                 obscureText: true,
//                 onChanged: (val) => controller.customerPassword.value = val,
//                 validator:
//                     (val) =>
//                         (val == null || val.isEmpty)
//                             ? 'الرجاء إدخال كلمة المرور'
//                             : null,
//               ),

//               const SizedBox(height: 10),

//               // الجنسية - Dropdown
//               Obx(
//                 () => DropdownButtonFormField<int>(
//                   decoration: const InputDecoration(labelText: 'الجنسية'),
//                   value: controller.selectedNationality.value,
//                   items:
//                       controller.nationalities
//                           .map(
//                             (nat) => DropdownMenuItem<int>(
//                               value: nat['id'] as int,
//                               child: Text(nat['name'] as String),
//                             ),
//                           )
//                           .toList(),
//                   onChanged:
//                       (val) => controller.selectedNationality.value = val,
//                   validator:
//                       (val) => val == null ? 'الرجاء اختيار الجنسية' : null,
//                 ),
//               ),

//               // الجنس - Dropdown
//               Obx(
//                 () => DropdownButtonFormField<int>(
//                   decoration: const InputDecoration(labelText: 'الجنس'),
//                   value: controller.selectedGender.value,
//                   items:
//                       controller.genders
//                           .map(
//                             (g) => DropdownMenuItem<int>(
//                               value: g['id'] as int,
//                               child: Text(g['name'] as String),
//                             ),
//                           )
//                           .toList(),
//                   onChanged: (val) => controller.selectedGender.value = val,
//                   validator:
//                       (val) => val == null ? 'الرجاء اختيار الجنس' : null,
//                 ),
//               ),

//               // المحافظة - Dropdown (اختياري)
//               Obx(
//                 () => DropdownButtonFormField<int>(
//                   decoration: const InputDecoration(labelText: 'المحافظة'),
//                   value: controller.selectedProvince.value,
//                   items:
//                       controller.provinces
//                           .map(
//                             (p) => DropdownMenuItem<int>(
//                               value: p['id'] as int,
//                               child: Text(p['name'] as String),
//                             ),
//                           )
//                           .toList(),
//                   onChanged: (val) => controller.selectedProvince.value = val,
//                   // اختياري بدون تحقق
//                 ),
//               ),

//               const SizedBox(height: 10),

//               // تاريخ الميلاد - اختيار تاريخ
//               Obx(
//                 () => InkWell(
//                   onTap:
//                       () => _selectDate(context, controller.selectedBirthDate),
//                   child: InputDecorator(
//                     decoration: const InputDecoration(
//                       labelText: 'تاريخ الميلاد',
//                     ),
//                     child: Text(
//                       controller.selectedBirthDate.value == null
//                           ? 'اختر التاريخ'
//                           : controller.selectedBirthDate.value!
//                               .toLocal()
//                               .toString()
//                               .split(' ')[0],
//                     ),
//                   ),
//                 ),
//               ),

//               const SizedBox(height: 20),

//               // زر الإرسال
//               Obx(() {
//                 return SizedBox(
//                   width: double.infinity,
//                   child: ElevatedButton(
//                     onPressed:
//                         controller.isLoading.value
//                             ? null
//                             : () {
//                               if (_formKey.currentState!.validate()) {
//                                 controller.submitForm();
//                               }
//                             },
//                     child:
//                         controller.isLoading.value
//                             ? const CircularProgressIndicator(
//                               color: Colors.white,
//                             )
//                             : const Text('إنشاء الحساب'),
//                   ),
//                 );
//               }),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }





import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                color: Colors.blue.shade800,
              ),
              child: const Text(
                'القائمة',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('تسجيل الخروج'),
              onTap: () {
                // حذف البيانات من التخزين المؤقت
                final box = GetStorage();
                box.erase();

                // التوجيه إلى صفحة تسجيل الدخول
                Get.offAllNamed('/login'); // تأكد أن المسار صحيح
              },
            ),
          ],
        ),
      ),
      appBar: AppBar(
        backgroundColor: Colors.blue.shade800,
        elevation: 0,
        title: const Text("واجهة المستخدم"),
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu, color: Colors.white),
            onPressed: () {
              Scaffold.of(context).openDrawer();
            },
          ),
        ),
      ),
      body: const Center(child: Text("محتوى الصفحة الرئيسية")),
    );
  }
}
