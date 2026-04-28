import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = "http://backendfintech.ct.ws//api/v1";

  static Future<Map<String, dynamic>> register(
    String name,
    String email,
    String phone,
    String password,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/register'),
      headers: {
        "Content-Type": "application/json",
        "Accept": "application/json",
      },
      body: jsonEncode({
        "name": name,
        "email": email,
        "phone": phone,
        "password": password,
      }),
    );

    final data = jsonDecode(response.body);
    if (data != null) {
      return data;
    } else {
      throw Exception("Une erreur c'est produite");
    }
  }

  static Future<Map<String, dynamic>> login(
    String email,
    String password,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': "application/json",
      },
      body: jsonEncode({"email": email, "password": password}),
    );

    final data = jsonDecode(response.body);

    if (data != null) {
      return data;
    } else {
      throw Exception("Une erreur s'est produite");
    }
  }

  static Future<Map<String, dynamic>> getUserData(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/me'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    final data = jsonDecode(response.body);
    if (data != null) {
      return data;
    } else {
      throw Exception('Une erreur s\'est produite');
    }
  }

  static Future<List> getTransactions(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/transactions/history'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    final data = jsonDecode(response.body);
    if (data['transactions'] != null) {
      return data['transactions'];
    } else {
      throw Exception('Une erreur s\'est produite');
    }
  }

  static Future<Map<String, dynamic>> sendMoney(
    String phoneNumber,
    String reference,
    String amount,
    String? description,
    String token,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/transactions/send'),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'receiver_phone': phoneNumber,
        'reference': reference,
        'amount': amount,
        'description': description,
      }),
    );
    final data = jsonDecode(response.body);
    if (data != null) {
      return data;
    } else {
      throw Exception(
        "Une erreur s'est produite : ${jsonDecode(response.body)['messages'] == null ? '' : jsonDecode(response.body)['message'] == null}",
      );
    }
  }

  static Future<Map<String, dynamic>> rechargeAccount(
    String amount,
    String $token,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/transactions/add'),
      headers: {
        'Content-Type': "application/json",
        'Accept': "application/json",
        'Authorization': 'Bearer ${$token}',
      },
      body: jsonEncode({'amount': amount}),
    );

    final data  = jsonDecode(response.body);
    if(data != null){
      return data;
    }
    else{
      throw Exception("Une erreur dans la recharge du compte s'est produite");
    }
  }
}
