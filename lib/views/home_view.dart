import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import '../utils/constants.dart';
import '../controllers/home_controller.dart';

class HomeView extends StatelessWidget {
  final RefreshController _refreshController = RefreshController(
    initialRefresh: false,
  );

  HomeView({super.key});

  void _onRefresh(HomeController controller) async {
    final userId = GetStorage().read('user_id')?.toString();
    if (userId != null) {
      await controller.fetchCustomerAccounts(userId);
    }
    _refreshController.refreshCompleted();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(HomeController());

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.secondaryColor,
        drawer: Drawer(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              DrawerHeader(
                decoration: BoxDecoration(color: AppColors.secondaryColor),
                child: const Text(
                  'القائمة',
                  style: TextStyle(color: Colors.white, fontSize: 24),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('تسجيل الخروج'),
                onTap: () {
                  final box = GetStorage();
                  box.erase();
                  Get.offAllNamed('/login');
                },
              ),
            ],
          ),
        ),
        appBar: AppBar(
          backgroundColor: AppColors.secondaryColor,
          elevation: 0,
          title: AppTitle.styledTitle(),
          leading: Builder(
            builder:
                (context) => IconButton(
                  icon: const Icon(Icons.menu),
                  onPressed: () {
                    Scaffold.of(context).openDrawer();
                  },
                ),
          ),
        ),
        body: SmartRefresher(
          controller: _refreshController,
          onRefresh: () => _onRefresh(controller),
          header: const ClassicHeader(
            refreshingText: 'جاري التحديث...',
            releaseText: 'حرر للتحديث',
            completeText: 'تم التحديث',
            idleText: 'اسحب لأسفل للتحديث',
            textStyle: TextStyle(color: Colors.white),
          ),
          child: Obx(() {
            if (controller.isLoading.value) {
              return const Center(child: CircularProgressIndicator());
            }

            return Column(
              children: [
                // Dropdown للعملات
                if (controller.currencies.length > 1)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: DropdownButtonFormField<String>(
                      value: controller.selectedCurrency.value,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items:
                          controller.currencies.map((currency) {
                            return DropdownMenuItem(
                              value: currency,
                              child: Text(currency),
                            );
                          }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          controller.selectedCurrency.value = value;
                          controller.filterAccountsByCurrency(value);
                        }
                      },
                    ),
                  ),

                if (controller.filteredAccounts.isEmpty)
                  const Expanded(
                    child: Center(child: Text("لا توجد حسابات متاحة.")),
                  )
                else
                  SizedBox(
                    height: 180,
                    child: PageView.builder(
                      itemCount: controller.filteredAccounts.length,
                      onPageChanged:
                          (index) => controller.currentIndex.value = index,
                      itemBuilder: (context, index) {
                        final account = controller.filteredAccounts[index];
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                          margin: const EdgeInsets.all(16),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 10,
                                spreadRadius: 2,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'الاسم: ${account['name']}',
                                style: const TextStyle(fontSize: 16),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'رقم الحساب: ${account['account_number']}',
                                style: const TextStyle(fontSize: 16),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'العملة: ${account['currency']}',
                                style: const TextStyle(fontSize: 16),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'الرصيد: ${account['balance']}',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primaryColor,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: const BoxDecoration(
                    color: Color(0xFFEDEDED),
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    'القائمة',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),

                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(
                        bottom: Radius.circular(20),
                      ),
                    ),
                    child: GridView.count(
                      crossAxisCount: 3,
                      crossAxisSpacing: 15,
                      mainAxisSpacing: 15,
                      children: [
                        _buildMenuButton(
                          icon: Icons.account_balance,
                          label: 'الحسابات',
                          onPressed: () => Get.toNamed('/account'),
                        ),
                        _buildMenuButton(
                          icon: Icons.compare_arrows,
                          label: 'المصارفة',
                          onPressed: () => Get.toNamed('/home'),
                        ),
                        _buildMenuButton(
                          icon: Icons.payment,
                          label: 'الدفع',
                          onPressed: () => Get.toNamed('/payment'),
                        ),
                        _buildMenuButton(
                          icon: Icons.history,
                          label: 'السجل',
                          onPressed: () => Get.toNamed('/transaction-history'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _buildMenuButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.primaryColor,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 30),
            const SizedBox(height: 6),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
