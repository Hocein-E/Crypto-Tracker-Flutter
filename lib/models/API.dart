import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:developer';
import 'package:flutter/foundation.dart' show kIsWeb;

class API {
  static const String _apiKey = "2815d2a17e2d28f338779d43bc6c4723aefd87bcce27074e72b65944d2634295";
  
  static const String _baseUrlV2 = "https://api.coincap.io/v2";
  static const String _baseUrlV3 = "https://rest.coincap.io/v3";

  static Map<String, String> get _headers => {
    "Authorization": "Bearer $_apiKey",
    "Accept": "application/json",
  };

  static Future<List<dynamic>> getMarkets() async {
    try {
      // Use V2 for markets - it's public and works best on Web/CORS
      Uri uri = Uri.parse("$_baseUrlV2/assets?limit=100");
      log("API: Fetching Markets from $uri");
      
      // On web, avoid headers if possible for public endpoints to prevent CORS preflight issues
      var response = await http.get(uri).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data is Map && data['data'] is List) {
          return data['data'];
        }
      }
      log("API Markets Error: ${response.statusCode}");
      return [];
    } catch (e) {
      log("API Markets Exception: $e");
      return [];
    }
  }

  static Future<List<dynamic>> getNews() async {
    try {
      Uri uri = Uri.parse("$_baseUrlV3/agentFriendly/news_top");
      log("API: Fetching News from $uri");
      
      var response = await http.get(uri, headers: _headers).timeout(const Duration(seconds: 10));
      
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        return data['data'] ?? [];
      }
      log("API News Error: ${response.statusCode}");
      return [];
    } catch (e) {
      log("API News Exception: $e");
      return [];
    }
  }

  static Future<List<dynamic>> fetchGraphData(String id, int days) async {
    try {
      String interval = days <= 1 ? "m15" : (days <= 7 ? "h1" : "d1");
      Uri uri = Uri.parse("$_baseUrlV2/assets/$id/history?interval=$interval");
      var response = await http.get(uri).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        return data["data"] ?? [];
      }
      return [];
    } catch (_) {
      return [];
    }
  }
}
