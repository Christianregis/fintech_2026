
import 'package:fintech_prenium/screens/dashboard_screen.dart';
import 'package:fintech_prenium/services/api_service.dart';
import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';

class SendMoneyScreen extends StatefulWidget {
  final Map<String, dynamic> userData;

  const SendMoneyScreen({super.key, required this.userData});

  @override
  SendMoneyScreenState createState() => SendMoneyScreenState();
}

class SendMoneyScreenState extends State<SendMoneyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _referenceController = TextEditingController();
  final _phoneController = TextEditingController();
  final _amountController = TextEditingController();
  final _messageController = TextEditingController();

  void send() async {
    if (_phoneController.text.isEmpty ||
        _referenceController.text.isEmpty ||
        int.parse(_amountController.text).isNaN) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Veuillez remplir tous les champs !")),
      );
    } else {
      try {
        final result = await ApiService.sendMoney(
          _phoneController.text,
          _referenceController.text,
          _amountController.text,
          _messageController.text.isEmpty ? null : _messageController.text,
          widget.userData['token'],
        );
        if(result['transaction'] != null) {
          _showSuccessDialog();
        }else {
          ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(result['message']))
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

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
                  child: Icon(
                    Icons.check_circle_rounded,
                    color: Colors.green,
                    size: 80,
                  ),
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
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              DashboardScreen(userData: widget.userData),
                        ),
                      );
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
        title: Text(
          'Envoyer de l\'argent',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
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
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade700,
                  ),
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
                    if (value == null || value.isEmpty) {
                      return 'Veuillez entrer un numéro';
                    }
                    return null;
                  },
                ),
              ),
              SizedBox(height: 20),
              FadeInUp(
                delay: Duration(milliseconds: 200),
                child: TextFormField(
                  controller: _referenceController,
                  keyboardType: TextInputType.text,
                  decoration: InputDecoration(
                    labelText: 'Reference',
                    prefixIcon: Icon(Icons.help_outline_rounded),
                    hintText: 'Ex: Soutien Familiale',
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Veuillez entrer une reference';
                    }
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
                    if (value == null || value.isEmpty) {
                      return 'Veuillez entrer un montant';
                    }
                    if (double.tryParse(value) == null) {
                      return 'Veuillez entrer un nombre valide';
                    }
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
                    onPressed: () => _formKey.currentState!.validate() ? send() : null,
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
