import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

class MpesaService {
  final String consumerKey;
  final String consumerSecret;
  final String shortcode;
  final String passkey;
  final String callbackUrl;
  String? _accessToken;

  MpesaService({
    required this.consumerKey,
    required this.consumerSecret,
    required this.shortcode,
    required this.passkey,
    required this.callbackUrl,
  });

  // Get access token
  Future<String> _getAccessToken() async {
    if (_accessToken != null) return _accessToken!;

    try {
      final response = await http.get(
        Uri.parse('https://sandbox.safaricom.co.ke/oauth/v1/generate?grant_type=client_credentials'),
        headers: {
          'Authorization': 'Basic ${base64Encode(utf8.encode('$consumerKey:$consumerSecret'))}',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _accessToken = data['access_token'];
        return _accessToken!;
      }
    } catch (e) {
      debugPrint('M-PESA Token Error: $e');
    }
    throw Exception('Failed to get M-PESA token');
  }

  // STK Push
  Future<bool> stkPush(String phoneNumber, int amount, String accountReference) async {
    try {
      final token = await _getAccessToken();
      final timestamp = DateTime.now().toString().replaceAll(RegExp(r'[^0-9]'), '');
      final password = base64Encode(utf8.encode('$shortcode$passkey$timestamp'));

      final response = await http.post(
        Uri.parse('https://sandbox.safaricom.co.ke/mpesa/stkpush/v1/processrequest'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'BusinessShortCode': shortcode,
          'Password': password,
          'Timestamp': timestamp,
          'TransactionType': 'CustomerPayBillOnline',
          'Amount': amount,
          'PartyA': phoneNumber,
          'PartyB': shortcode,
          'PhoneNumber': phoneNumber,
          'CallBackURL': callbackUrl,
          'AccountReference': accountReference,
          'TransactionDesc': 'KOLEKTA Collectible',
        }),
      );

      return response.statusCode == 200;
    } catch (e) {
      debugPrint('M-PESA STK Error: $e');
      return false;
    }
  }
}