import 'package:flutter/foundation.dart';

class ApiConfig {
  const ApiConfig._();

  static const _baseUrlOverride = String.fromEnvironment('API_BASE_URL');

  static Uri get baseUri {
    if (_baseUrlOverride.trim().isNotEmpty) {
      return Uri.parse(_baseUrlOverride.trim());
    }
    if (kIsWeb) {
      return Uri.parse('http://127.0.0.1:8000');
    }
    if (defaultTargetPlatform == TargetPlatform.android) {
      return Uri.parse('http://10.0.2.2:8000');
    }
    return Uri.parse('http://127.0.0.1:8000');
  }

  static Uri get predictUri => baseUri.resolve('/predict');
}
