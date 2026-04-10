import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../models/transaction_model.dart';
import '../services/fake_api_service.dart';

class UserProvider with ChangeNotifier {
  UserModel? _user;
  List<TransactionModel> _transactions = [];
  bool _isLoading = false;

  UserModel? get user => _user;
  List<TransactionModel> get transactions => _transactions;
  bool get isLoading => _isLoading;

  Future<void> fetchUserData() async {
    _isLoading = true;
    notifyListeners();

    _user = await FakeApiService.getUser();
    _transactions = await FakeApiService.getTransactions();

    _isLoading = false;
    notifyListeners();
  }

  void addTransaction(TransactionModel transaction) {
    _transactions.insert(0, transaction);
    if (transaction.type == TransactionType.send) {
      _user = _user?.copyWith(balance: _user!.balance + transaction.amount);
    } else {
      _user = _user?.copyWith(balance: _user!.balance + transaction.amount);
    }
    notifyListeners();
  }

  void recharge(double amount) {
    final transaction = TransactionModel(
      id: DateTime.now().toString(),
      title: 'Rechargement',
      subtitle: 'Via Simulation',
      amount: amount,
      date: DateTime.now(),
      type: TransactionType.recharge,
      status: TransactionStatus.success,
    );
    addTransaction(transaction);
  }
}
