import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../providers/user_provider.dart';

class ReceiveMoneyScreen extends StatelessWidget {
  final Map<String, dynamic> userData;

  const ReceiveMoneyScreen({super.key, required this.userData});

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserProvider>(context).user;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Recevoir de l\'argent',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FadeInDown(
                child: Text(
                  'Scannez pour me payer',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
              ),
              SizedBox(height: 8),
              FadeInDown(
                delay: Duration(milliseconds: 200),
                child: Text(
                  'Partagez ce QR code pour recevoir un paiement instantané.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ),
              SizedBox(height: 48),
              FadeIn(
                delay: Duration(milliseconds: 400),
                child: Container(
                  padding: EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 20,
                        offset: Offset(0, 10),
                      ),
                    ],
                  ),
                  child: QrImageView(
                    data: userData['user']['phone'] != null
                        ? "tel:${userData['user']['phone']}"
                        : 'Aucun Numero',
                    version: QrVersions.auto,
                    size: 250.0,
                    foregroundColor: Color(0xFF6C63FF),
                  ),
                ),
              ),
              SizedBox(height: 48),
              FadeInUp(
                delay: Duration(milliseconds: 600),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.phone_android_rounded,
                        color: Colors.grey.shade700,
                      ),
                      SizedBox(width: 12),
                      Text(
                        userData['user']['phone'] != null
                            ? "tel:${userData['user']['phone']}"
                            : 'Aucun Numero',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 32),
              FadeInUp(
                delay: Duration(milliseconds: 800),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {},
                    icon: Icon(Icons.share_rounded),
                    label: Text('Partager mon lien de paiement'),
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      side: BorderSide(color: Color(0xFF6C63FF)),
                      foregroundColor: Color(0xFF6C63FF),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
