import 'package:get/get.dart';
import '../views/login_view.dart';
import '../views/home_view.dart';
import '../views/create_account.dart';
import '../views/account.dart';
import '../views/deposit.dart';
import '../views/add_account_to_customer.dart';
import '../views/deposit_type.dart';
import '../views/deposit_one_bank.dart';
import '../views/payment.dart';
import '../views/transaction_history_view.dart';

class AppPages {
  static const login = '/login';
  static const home = '/home';
  static const create = '/create-account';
  static const account = '/account';
  static const deposit = '/deposit';
  static const add = '/add-customer-account';
  static const exchange = '/exchange';
  static const depositType = '/deposit-type';
  static const depositOneBank = '/deposit-one-bank';
  static const payment = '/payment';
  static const transactionHistory = '/transaction-history';

  static final routes = [
    GetPage(name: login, page: () => LoginPage()),
    GetPage(name: home, page: () => HomeView()),
    GetPage(name: create, page: () => OpenAccountPage()),
    GetPage(name: account, page: () => const accountsPage()),
    GetPage(name: deposit, page: () => const DepositPage()),
    GetPage(name: add, page: () => const AddAccountToCustomer()),
    // GetPage(name: exchange, page: () => ExchangePage()),
    GetPage(name: depositType, page: () => DepositType()),
    GetPage(name: depositOneBank, page: () => const DepositOneBank()),
    GetPage(name: payment, page: () => PaymentPage()),
    GetPage(name: transactionHistory, page: () => const BclsTransactionHistoryView()),
  ];
}
