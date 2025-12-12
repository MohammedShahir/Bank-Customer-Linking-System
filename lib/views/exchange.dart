// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import '../controllers/exchange_controller.dart';
// import '../utils/constants.dart';

// class ExchangePage extends StatelessWidget {
//   final ExchangeController controller = Get.put(ExchangeController());

//   ExchangePage({super.key});

//   @override
//   Widget build(BuildContext context) {
//     controller.loadCurrencies();

//     return Directionality(
//       textDirection: TextDirection.rtl,
//       child: Scaffold(
//         backgroundColor: AppColors.secondaryColor,
//         automaticallyImplyLeading: false,
          // title: AppTitle.styledTitleWithBack(() => Get.back()),
//         ),
//         body: Padding(
//           padding: const EdgeInsets.all(16),
//           child: Column(
//             children: [
//               _buildTitle(),
//               const SizedBox(height: 16),
//               Expanded(child: _buildForm()),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildTitle() {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(20),
//       ),
//       child: const Text(
//         'عملية المصارفة',
//         style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
//       ),
//     );
//   }

//   Widget _buildForm() {
//     return SingleChildScrollView(
//       child: Container(
//         padding: const EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(20),
//         ),
//         child: Column(
//           children: [
//             Obx(() => DropdownButtonFormField<String>(
//                   value: controller.selectedFromCurrency.value,
//                   items: controller.currencies
//                       .map((currency) => DropdownMenuItem(
//                           value: currency, child: Text(currency)))
//                       .toList(),
//                   onChanged: (value) =>
//                       controller.selectedFromCurrency.value = value!,
//                   decoration: InputDecoration(
//                     labelText: 'من عملة',
//                     border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12)),
//                   ),
//                 )),
//             const SizedBox(height: 20),
//             Obx(() => DropdownButtonFormField<String>(
//                   value: controller.selectedToCurrency.value,
//                   items: controller.currencies
//                       .map((currency) => DropdownMenuItem(
//                           value: currency, child: Text(currency)))
//                       .toList(),
//                   onChanged: (value) =>
//                       controller.selectedToCurrency.value = value!,
//                   decoration: InputDecoration(
//                     labelText: 'إلى عملة',
//                     border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12)),
//                   ),
//                 )),
//             const SizedBox(height: 20),
//             TextFormField(
//               decoration: InputDecoration(
//                 labelText: 'المبلغ',
//                 border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(12)),
//               ),
//               keyboardType: TextInputType.number,
//               onChanged: (value) =>
//                   controller.amount.value = double.tryParse(value) ?? 0.0,
//             ),
//             const SizedBox(height: 30),
//             ElevatedButton(
//               onPressed: controller.performExchange,
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: AppColors.primaryColor,
//                 foregroundColor: Colors.white,
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 24,
//                   vertical: 12,
//                 ),
//               ),
//               child: const Text('تنفيذ المصارفة'),
//             ),
//             const SizedBox(height: 20),
//             Obx(() => controller.isLoading.value
//                 ? const CircularProgressIndicator()
//                 : const SizedBox()),
//             Obx(() => controller.errorMessage.value != null
//                 ? Text(
//                     controller.errorMessage.value!,
//                     style: const TextStyle(color: Colors.red),
//                   )
//                 : const SizedBox()),
//           ],
//         ),
//       ),
//     );
//   }
// }
