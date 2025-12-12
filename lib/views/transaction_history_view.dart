import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/transaction_history_controller.dart';
import '../utils/constants.dart';

class BclsTransactionHistoryView extends StatelessWidget {
  const BclsTransactionHistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(BclsTransactionController());

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.secondaryColor,
        automaticallyImplyLeading: false,
        title: AppTitle.styledTitleWithBack(() => Get.toNamed('/home')),
      ),
      backgroundColor: AppColors.secondaryColor,
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.transactions.isEmpty) {
          return const Center(child: Text('لا توجد عمليات مسجلة'));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: controller.transactions.length,
          itemBuilder: (context, index) {
            final tx = controller.transactions[index];

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.receipt_long, color: Colors.blueAccent),
                        const SizedBox(width: 8),
                        Text(
                          tx['operation_type'] ?? 'غير معروف',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (tx['from_account'] != null)
                      Text('من الحساب: ${tx['from_account']}'),
                    if (tx['to_account'] != null)
                      Text('إلى الحساب: ${tx['to_account']}'),
                    Text('المبلغ: ${tx['Amount']} ${tx['currency']}'),
                    Text('التاريخ: ${_formatDate(tx['Date'])}'),
                    Text('الوقت: ${tx['Time']}'),
                  ],
                ),
              ),
            );
          },
        );
      }),
    );
  }

  String _formatDate(String date) {
    try {
      final parsed = DateTime.parse(date);
      return '${parsed.year}-${parsed.month.toString().padLeft(2, '0')}-${parsed.day.toString().padLeft(2, '0')}';
    } catch (_) {
      return date;
    }
  }
}
