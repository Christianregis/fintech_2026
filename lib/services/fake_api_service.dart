import '../models/user_model.dart';
import '../models/transaction_model.dart';

class FakeApiService {
  static final UserModel mockUser = UserModel(
    id: '1',
    name: 'Jean Dupont',
    email: 'jean.dupont@example.com',
    phone: '+33 6 12 34 56 78',
    avatarUrl: 'https://i.pravatar.cc/150?u=jean',
    balance: 2450.75,
  );

  static final List<TransactionModel> mockTransactions = [
    TransactionModel(
      id: 't1',
      title: 'Marie Curie',
      subtitle: 'Envoi d\'argent',
      amount: -150.00,
      date: DateTime.now().subtract(Duration(hours: 2)),
      type: TransactionType.send,
      status: TransactionStatus.success,
    ),
    TransactionModel(
      id: 't2',
      title: 'Salaire Mars',
      subtitle: 'Virement reçu',
      amount: 3200.00,
      date: DateTime.now().subtract(Duration(days: 1)),
      type: TransactionType.receive,
      status: TransactionStatus.success,
    ),
    TransactionModel(
      id: 't3',
      title: 'Netflix',
      subtitle: 'Abonnement mensuel',
      amount: -17.99,
      date: DateTime.now().subtract(Duration(days: 3)),
      type: TransactionType.send,
      status: TransactionStatus.success,
    ),
    TransactionModel(
      id: 't4',
      title: 'Rechargement',
      subtitle: 'Via Carte Bancaire',
      amount: 500.00,
      date: DateTime.now().subtract(Duration(days: 5)),
      type: TransactionType.recharge,
      status: TransactionStatus.success,
    ),
    TransactionModel(
      id: 't5',
      title: 'Thomas Edison',
      subtitle: 'Envoi d\'argent',
      amount: -45.00,
      date: DateTime.now().subtract(Duration(days: 7)),
      type: TransactionType.send,
      status: TransactionStatus.failed,
    ),
  ];

  static Future<UserModel> getUser() async {
    await Future.delayed(Duration(seconds: 1));
    return mockUser;
  }

  static Future<List<TransactionModel>> getTransactions() async {
    await Future.delayed(Duration(seconds: 1));
    return mockTransactions;
  }
}
