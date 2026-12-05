import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../data/prediction_result.dart';
import 'api_config.dart';

class PredictionApiException implements Exception {
  const PredictionApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class PredictionApi {
  PredictionApi({http.Client? client, Uri? predictUri})
    : _client = client ?? http.Client(),
      _predictUri = predictUri ?? ApiConfig.predictUri;

  final http.Client _client;
  final Uri _predictUri;

  Future<PredictionResult> classify(Uint8List imageBytes) async {
    if (imageBytes.isEmpty) {
      throw const PredictionApiException('Gambar kosong. Pilih foto lain.');
    }

    final request = http.MultipartRequest('POST', _predictUri)
      ..files.add(
        http.MultipartFile.fromBytes(
          'file',
          imageBytes,
          filename: 'plastic-image',
        ),
      );

    try {
      final streamedResponse = await _client
          .send(request)
          .timeout(const Duration(seconds: 60));
      final response = await http.Response.fromStream(streamedResponse)
          .timeout(const Duration(seconds: 60));

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw PredictionApiException(_errorMessage(response));
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Format respons tidak valid.');
      }
      return PredictionResult.fromJson(decoded);
    } on PredictionApiException {
      rethrow;
    } on TimeoutException {
      throw const PredictionApiException(
        'Waktu koneksi ke backend habis. Coba lagi sebentar.',
      );
    } on http.ClientException {
      throw const PredictionApiException(
        'Backend tidak dapat dihubungi. Pastikan server API sedang berjalan.',
      );
    } on FormatException {
      throw const PredictionApiException(
        'Respons backend tidak dapat dibaca. Coba lagi nanti.',
      );
    }
  }

  void close() => _client.close();

  String _errorMessage(http.Response response) {
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic> && decoded['detail'] is String) {
        return decoded['detail'] as String;
      }
    } on FormatException {
      // Use a friendly fallback for non-JSON error responses.
    }
    return 'Backend mengembalikan kesalahan (${response.statusCode}).';
  }
}
