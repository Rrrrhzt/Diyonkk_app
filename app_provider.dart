import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/database_helper.dart';

class AppProvider with ChangeNotifier {
  List<Customer> _customers = [];
  List<Debt> _currentCustomerDebts = [];
  double _globalTotalDebit = 0.0;
  double _globalTotalCredit = 0.0;
  bool _isDarkMode = false;
  AppUser? _currentUser;

  List<Customer> get customers => _customers;
  List<Debt> get currentCustomerDebts => _currentCustomerDebts;
  double get globalTotalDebit => _globalTotalDebit;
  double get globalTotalCredit => _globalTotalCredit;
  bool get isDarkMode => _isDarkMode;
  AppUser? get currentUser => _currentUser;

  // إدارة المستخدم
  void setCurrentUser(AppUser user) {
    _currentUser = user;
    notifyListeners();
  }

  // تبديل الوضع الليلي
  void toggleDarkMode() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  // تحميل البيانات
  Future<void> loadInitialData() async {
    _customers = await DatabaseHelper.instance.getAllCustomers();
    final totals = await DatabaseHelper.instance.getGlobalTotals();
    _globalTotalDebit = totals['total_debit']!;
    _globalTotalCredit = totals['total_credit']!;
    notifyListeners();
  }

  // إدارة العملاء
  Future<void> addCustomer(String name) async {
    await DatabaseHelper.instance.addCustomer(Customer(name: name));
    await loadInitialData();
  }

  Future<void> deleteCustomer(int id) async {
    await DatabaseHelper.instance.deleteCustomer(id);
    await loadInitialData();
  }

  // إدارة الديون
  Future<void> loadDebts(int customerId) async {
    _currentCustomerDebts = await DatabaseHelper.instance.getDebtsByCustomer(customerId);
    notifyListeners();
  }

  Future<void> addDebt(Debt debt) async {
    await DatabaseHelper.instance.addDebt(debt);
    await loadDebts(debt.customerId);
    await loadInitialData();
  }

  Future<void> deleteDebt(int debtId, int customerId) async {
    await DatabaseHelper.instance.deleteDebt(debtId, customerId);
    await loadDebts(customerId);
    await loadInitialData();
  }

  Future<void> updateDebt(Debt debt) async {
    await DatabaseHelper.instance.updateDebt(debt);
    await loadDebts(debt.customerId);
    await loadInitialData();
  }

  // البحث عن العملاء
  void searchCustomers(String query) async {
    if (query.isEmpty) {
      await loadInitialData();
    } else {
      _customers = _customers.where((c) => c.name.contains(query)).toList();
      notifyListeners();
    }
  }
}
