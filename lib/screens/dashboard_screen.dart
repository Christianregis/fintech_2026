import 'package:fintech_prenium/services/api_service.dart';
import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'send_money_screen.dart';
import 'receive_money_screen.dart';
import 'recharge_screen.dart';
import 'history_screen.dart';
import 'profile_screen.dart';
import 'notifications_screen.dart';

class DashboardScreen extends StatefulWidget {
  final Map<String, dynamic> userData;
  // Recuperation des informations utilisateurs pour la page de Dashboard
  const DashboardScreen({super.key, required this.userData});

  @override
  DashboardScreenState createState() => DashboardScreenState();
}

class DashboardScreenState extends State<DashboardScreen> {
  bool isLoadingTx = true;
  List transactions = [];

  Future<void> fetchTransactions() async {
    final token = widget.userData['token'];

    try {
      final result = await ApiService.getTransactions(token);

      setState(() {
        transactions = result;
        isLoadingTx = false;
      });
    } catch (e) {
      setState(() => isLoadingTx = false);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  void fetchUserInformation() async{
    final user = await ApiService.getUserData(widget.userData['token']);
    if(user['user'] != null){
      widget.userData['user'] = user['user'];
    }
  }

  Widget buildDetailRow(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey)),
          Flexible(
            child: Text(
              value.toString(),
              style: TextStyle(fontWeight: FontWeight.bold),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
  void _showTransactionDetails(Map<String, dynamic> tx) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // petit trait en haut (design moderne)
              Container(
                width: 50,
                height: 5,
                margin: EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),

              Text(
                "Détails de la transaction",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),

              SizedBox(height: 20),

              buildDetailRow(tx['receiver_id'] != widget.userData['id'] ? "Récepteur" : "Emetteur", tx['receiver_id'] == widget.userData['user']['id'] ? tx['sender_name'] : tx['receiver_name']),
              buildDetailRow("Numero de telephone", tx['receiver_phone'] == widget.userData['user']['phone'] ? "${widget.userData['user']['phone']} (Vous)" : tx['receiver_phone']),
              buildDetailRow("Reference", tx['reference']),
              buildDetailRow("Description", tx['description']),
              buildDetailRow("Montant",
                  "${tx['amount']} CFA"),
              buildDetailRow("Date", tx['created_at']),
              buildDetailRow("Type",
                  tx['receiver_id'] == widget.userData['user']['id'] ? "Crédit" : "Débit"),

              SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text("Fermer"),
                ),
              )
            ],
          ),
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    fetchTransactions();
    fetchUserInformation();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: isLoadingTx
          ? Center(child: CircularProgressIndicator())
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),
                    SizedBox(height: 32),
                    _buildBalanceCard(),
                    SizedBox(height: 32),
                    _buildQuickActions(),
                    SizedBox(height: 32),
                    _buildSpendingChart(),
                    SizedBox(height: 32),
                    _buildRecentTransactions(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bonjour,',
              style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
            ),
            Text(
              '${widget.userData['user']['name']}',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        Row(
          children: [
            IconButton(
              icon: Icon(Icons.notifications_none_rounded, size: 28),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => NotificationsScreen()),
              ),
            ),
            SizedBox(width: 8),
            GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ProfileScreen(user: widget.userData),
                ),
              ),
              child: CircleAvatar(
                radius: 24,
                backgroundImage: NetworkImage(
                  '${widget.userData['user']['avatar_url'] == '' ? 'https://w7.pngwing.com/pngs/831/88/png-transparent-user-profile-computer-icons-user-interface-mystique-miscellaneous-user-interface-design-smile.png' : widget.userData['user']['avatar_url']}',
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBalanceCard() {
    return FadeInDown(
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF6C63FF), Color(0xFF3F3D56)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Color(0xFF6C63FF).withOpacity(0.3),
              blurRadius: 20,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Solde total',
              style: TextStyle(
                color: Colors.white.withOpacity(0.8),
                fontSize: 16,
              ),
            ),
            SizedBox(height: 8),
            Text(
              NumberFormat.currency(
                locale: 'fr_FR',
                symbol: 'CFA',
              ).format(widget.userData['user']['balance']),
              style: TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${widget.userData['user']['phone']}',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 16,
                    letterSpacing: 2,
                  ),
                ),
                Icon(Icons.credit_card, color: Colors.white.withOpacity(0.8)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildActionButton(
          Icons.send_rounded,
          'Envoyer',
          () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => SendMoneyScreen(userData: widget.userData,)),
          ),
        ),
        _buildActionButton(
          Icons.qr_code_scanner_rounded,
          'Recevoir',
          () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => ReceiveMoneyScreen(userData: widget.userData)),
          ),
        ),
        _buildActionButton(
          Icons.add_rounded,
          'Recharger',
          () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => RechargeScreen(userData: widget.userData)),
          ),
        ),
        _buildActionButton(
          Icons.history_rounded,
          'Historique',
          () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => HistoryScreen(userData: widget.userData)),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton(IconData icon, String label, VoidCallback onTap) {
    return Column(
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: Icon(icon, color: Color(0xFF6C63FF), size: 28),
          ),
        ),
        SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  Widget _buildSpendingChart() {
    return Container(
      height: 200,
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Dépenses hebdomadaires',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 16),
          Expanded(
            child: LineChart(
              LineChartData(
                gridData: FlGridData(show: false),
                titlesData: FlTitlesData(show: false),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: [
                      FlSpot(0, 3),
                      FlSpot(1, 1),
                      FlSpot(2, 4),
                      FlSpot(3, 2),
                      FlSpot(4, 5),
                      FlSpot(5, 3),
                      FlSpot(6, 4),
                    ],
                    isCurved: true,
                    color: Color(0xFF6C63FF),
                    barWidth: 4,
                    isStrokeCapRound: true,
                    dotData: FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: Color(0xFF6C63FF).withOpacity(0.1),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentTransactions() {
    if (isLoadingTx) {
      return Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Transactions récentes',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => HistoryScreen(userData: widget.userData,)),
              ),
              child: Text('Voir tout'),
            ),
          ],
        ),
        ListView.builder(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          itemCount: transactions.length > 3 ? 3 : transactions.length,
          itemBuilder: (context, index) {
            final tx = transactions[index];

            final amount = tx['amount'] ?? 0;

            return GestureDetector(
              onTap: ()=>_showTransactionDetails(tx),
              child: Container(
                margin: EdgeInsets.only(bottom: 16),
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Container(
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: tx['receiver_id'] == widget.userData['user']['id']
                              ? Colors.green.shade50 : Colors.red.shade50,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          tx['receiver_id'] == widget.userData['user']['id']
                              ? Icons.arrow_downward : Icons.arrow_upward,
                          color: tx['receiver_id'] == widget.userData['user']['id']
                              ? Colors.green : Colors.red,
                        ),
                      ),

                    SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tx['reference'] ?? 'Transaction',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            tx['description'] ?? '',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${tx['receiver_id'] == widget.userData['user']['id'] ? '+' : '-'}${NumberFormat.currency(locale: 'fr_FR', symbol: 'CFA').format(amount)}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: tx['receiver_id'] == widget.userData['user']['id']
                            ? Colors.green : Colors.red.shade400,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
