import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import '../providers/user_provider.dart';
import '../models/transaction_model.dart';

class SendMoneyScreen extends StatefulWidget {
  @override
  _SendMoneyScreenState createState() => _SendMoneyScreenState();
}

class _SendMoneyScreenState extends State<SendMoneyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _amountController = TextEditingController();
  final _messageController = TextEditingController();

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FadeInDown(
                child: Container(
                  padding: EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.check_circle_rounded, color: Colors.green, size: 80),
                ),
              ),
              SizedBox(height: 24),
              FadeInUp(
                child: Text(
                  'Envoi réussi !',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
              ),
              SizedBox(height: 8),
              FadeInUp(
                delay: Duration(milliseconds: 200),
                child: Text(
                  'Votre argent a été envoyé avec succès.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ),
              SizedBox(height: 32),
              FadeInUp(
                delay: Duration(milliseconds: 400),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.pop(context);
                    },
                    child: Text('Retour au Dashboard'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Envoyer de l\'argent', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FadeInDown(
                child: Text(
                  'À qui souhaitez-vous envoyer de l\'argent ?',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: Colors.grey.shade700),
                ),
              ),
              SizedBox(height: 32),
              FadeInUp(
                delay: Duration(milliseconds: 200),
                child: TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: 'Numéro de téléphone',
                    prefixIcon: Icon(Icons.phone_outlined),
                    hintText: '+33 6 00 00 00 00',
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Veuillez entrer un numéro';
                    return null;
                  },
                ),
              ),
              SizedBox(height: 20),
              FadeInUp(
                delay: Duration(milliseconds: 400),
                child: TextFormField(
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Montant',
                    prefixIcon: Icon(Icons.euro_rounded),
                    hintText: '0.00',
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Veuillez entrer un montant';
                    if (double.tryParse(value) == null) return 'Veuillez entrer un nombre valide';
                    return null;
                  },
                ),
              ),
              SizedBox(height: 20),
              FadeInUp(
                delay: Duration(milliseconds: 600),
                child: TextFormField(
                  controller: _messageController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: 'Message (optionnel)',
                    prefixIcon: Icon(Icons.message_outlined),
                    hintText: 'Ex: Remboursement dîner',
                  ),
                ),
              ),
              SizedBox(height: 48),
              FadeInUp(
                delay: Duration(milliseconds: 800),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        final amount = double.parse(_amountController.text);
                        final tx = TransactionModel(
                          id: DateTime.now().toString(),
                          title: _phoneController.text,
                          subtitle: 'Envoi d\'argent',
                          amount: -amount,
                          date: DateTime.now(),
                          type: TransactionType.send,
                          status: TransactionStatus.success,
                        );
                        Provider.of<UserProvider>(context, listen: false).addTransaction(tx);
                        _showSuccessDialog();
                      }
                    },
                    child: Text('Envoyer maintenant'),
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
