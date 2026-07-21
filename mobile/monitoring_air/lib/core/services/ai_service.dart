import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:hydrosmart_iot/core/config/api_config.dart';

class AIResult {
  final double probability;
  final bool recommend;

  AIResult({
    required this.probability,
    required this.recommend,
  });

  factory AIResult.fromJson(Map<String, dynamic> json) {
    return AIResult(
      probability: (json["probability"] as num).toDouble(),
      recommend: json["recommend"] as bool,
    );
  }
}

class AIService {
  Future<AIResult> predict({
    required double turbidity,
    required double ph,
    required double tds,
    required double temperature,
  }) async {
    final uri = Uri.parse("${ApiConfig.baseUrl}/predict");

    final response = await http.post(
      uri,
      headers: {
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "turbidity": turbidity,
        "ph": ph,
        "tds": tds,
        "temperature": temperature,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception(
        "Gagal mengambil prediksi AI (status ${response.statusCode}): ${response.body}",
      );
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return AIResult.fromJson(json);
  }
}