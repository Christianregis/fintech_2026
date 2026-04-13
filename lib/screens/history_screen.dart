import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';

class HistoryScreen extends StatefulWidget {
  final Map<String, dynamic> userData;

  const HistoryScreen({super.key, required this.userData});

  @override
  _HistoryScreenState createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _selectedFilter = 'Tous';
  final List<String> _filters = ['Tous', 'Envoyé', 'Reçu'];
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
  @override
  void initState() {
    super.initState();
    fetchTransactions();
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
  Widget build(BuildContext context) {
    final filteredTransactions = transactions.where((tx){
      if (_selectedFilter == 'Tous') return true;
      if (_selectedFilter == 'Envoyé') return tx['sender_id'] == widget.userData['user']['id'];
      if (_selectedFilter == 'Reçu') return tx['receiver_id'] == widget.userData['user']['id'];
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('Historique', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          SizedBox(height: 16),
          _buildFilterList(),
          SizedBox(height: 24),
          Expanded(
            child: filteredTransactions.isEmpty
                ? Center(child: Text('Aucune transaction trouvée.'))
                : ListView.builder(
                    padding: EdgeInsets.symmetric(horizontal: 24),
                    itemCount: filteredTransactions.length,
                    itemBuilder: (context, index) {
                      final tx = filteredTransactions[index];
                      final amount = tx['amount'] ?? 0;

                      return FadeInUp(
                        delay: Duration(milliseconds: index * 100),
                        child: GestureDetector(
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
                        )
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterList() {
    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 24),
        itemCount: _filters.length,
        itemBuilder: (context, index) {
          final filter = _filters[index];
          final isSelected = _selectedFilter == filter;
          return GestureDetector(
            onTap: () => setState(() => _selectedFilter = filter),
            child: Container(
              margin: EdgeInsets.only(right: 12),
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? Color(0xFF6C63FF) : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: isSelected ? Color(0xFF6C63FF) : Colors.grey.shade300),
              ),
              child: Text(
                filter,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.grey.shade600,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
