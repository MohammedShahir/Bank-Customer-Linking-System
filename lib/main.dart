import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get_storage/get_storage.dart';
import 'utils/constants.dart';
import 'package:get/get.dart';
import 'views/login_view.dart';
import 'views/home_view.dart';
import 'views/create_account.dart';
import 'views/account.dart';
import 'views/deposit.dart';
import 'views/add_account_to_customer.dart';
import 'views/deposit_type.dart';
import 'views/deposit_one_bank.dart';
import 'views/payment.dart';
import 'views/transaction_history_view.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'One Bank',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: AppColors.primaryColor,
        scaffoldBackgroundColor: AppColors.secondaryColor,
      ),

      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('ar'), // العربية
        Locale('en'), // الإنجليزية (افتراضي)
      ],
      locale: const Locale('ar'), // اجعل العربية هي اللغة الأساسية

      initialRoute: '/login',
      getPages: [
        GetPage(name: '/login', page: () => LoginPage()),
        GetPage(name: '/home', page: () => HomeView()),
        GetPage(name: '/create-account', page: () => OpenAccountPage()),
        GetPage(name: '/account', page: () => const accountsPage()),
        GetPage(name: '/deposit', page: () => const DepositPage()),
        GetPage(
          name: '/add-customer-account',
          page: () => const AddAccountToCustomer(),
        ),
        // GetPage(name: '/exchange', page: () => ExchangePage()),
        GetPage(name: '/deposit-type', page: () => DepositType()),
        GetPage(name: '/deposit-one-bank', page: () => const DepositOneBank()),
        GetPage(name: '/payment', page: () => PaymentPage()),
        GetPage(
          name: '/transaction-history',
          page: () => const BclsTransactionHistoryView(),
        ),
      ],
    );
  }
}
