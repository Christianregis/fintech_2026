import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';

class NotificationsScreen extends StatelessWidget {
  NotificationsScreen({super.key});

  final List<Map<String, String>> _notifications = [
    {
      'title': 'Paiement reçu',
      'description': 'Vous avez reçu 150€ de Marie Curie.',
      'time': 'Il y a 2 heures',
      'type': 'payment',
    },
    {
      'title': 'Sécurité',
      'description': 'Nouvelle connexion détectée sur un iPhone 13.',
      'time': 'Il y a 5 heures',
      'type': 'security',
    },
    {
      'title': 'Offre spéciale',
      'description': 'Profitez de 5% de cashback sur vos achats ce weekend.',
      'time': 'Hier',
      'type': 'promo',
    },
    {
      'title': 'Mise à jour',
      'description': 'Une nouvelle version de l\'application est disponible.',
      'time': 'Il y a 2 jours',
      'type': 'system',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Notifications', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton(
            onPressed: () {},
            child: Text('Tout lire'),
          ),
        ],
      ),
      body: ListView.builder(
        padding: EdgeInsets.all(24),
        itemCount: _notifications.length,
        itemBuilder: (context, index) {
          final notification = _notifications[index];
          return FadeInUp(
            delay: Duration(milliseconds: index * 100),
            child: Container(
              margin: EdgeInsets.only(bottom: 16),
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: Offset(0, 5)),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _getIconColor(notification['type']!).withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _getIcon(notification['type']!),
                      color: _getIconColor(notification['type']!),
                      size: 24,
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          notification['title']!,
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        SizedBox(height: 4),
                        Text(
                          notification['description']!,
                          style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                        ),
                        SizedBox(height: 8),
                        Text(
                          notification['time']!,
                          style: TextStyle(color: Colors.grey.shade400, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  IconData _getIcon(String type) {
    switch (type) {
      case 'payment': return Icons.account_balance_wallet_rounded;
      case 'security': return Icons.security_rounded;
      case 'promo': return Icons.local_offer_rounded;
      case 'system': return Icons.system_update_rounded;
      default: return Icons.notifications_rounded;
    }
  }

  Color _getIconColor(String type) {
    switch (type) {
      case 'payment': return Colors.green;
      case 'security': return Colors.red;
      case 'promo': return Colors.orange;
      case 'system': return Colors.blue;
      default: return Color(0xFF6C63FF);
    }
  }
}
