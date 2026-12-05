import 'package:plastic_waste_app/data/plastic_types.dart';

enum PredictionStatus { recognized, unknown, nonPlastic }

class PredictionResult {
  const PredictionResult({
    required this.status,
    required this.plasticType,
    required this.confidence,
    required this.margin,
    required this.classProbabilities,
    required this.message,
  });

  final PredictionStatus status;
  final PlasticType? plasticType;
  final double confidence;
  final double margin;
  final Map<String, double> classProbabilities;
  final String message;

  factory PredictionResult.fromJson(Map<String, dynamic> json) {
    final status = switch (json['status']) {
      'recognized' => PredictionStatus.recognized,
      'unknown' => PredictionStatus.unknown,
      'non_plastic' => PredictionStatus.nonPlastic,
      _ => throw const FormatException('Status prediksi tidak dikenali.'),
    };

    final rawClass = json['predicted_class'];
    final PlasticType? plasticType;
    if (status == PredictionStatus.recognized) {
      if (rawClass is! String) {
        throw const FormatException('Kelas prediksi tidak tersedia.');
      }
      plasticType = PlasticTypes.byCode(rawClass);
      if (plasticType == null) {
        throw const FormatException('Kelas prediksi tidak didukung aplikasi.');
      }
    } else {
      if (rawClass != null) {
        throw const FormatException(
          'Respons tanpa kelas plastik memiliki kelas prediksi.',
        );
      }
      plasticType = null;
    }

    final confidence = _readScore(json['confidence'], 'confidence');
    final margin = _readScore(json['margin'], 'margin');
    final rawProbabilities = json['class_probabilities'];
    if (rawProbabilities is! Map<String, dynamic>) {
      throw const FormatException('Probabilitas kelas tidak valid.');
    }
    final hasNonPlasticClass = rawProbabilities.containsKey('NON_PLASTIC');
    final expectedClassCount =
        PlasticTypes.all.length + (hasNonPlasticClass ? 1 : 0);
    if (rawProbabilities.length != expectedClassCount ||
        (status == PredictionStatus.nonPlastic && !hasNonPlasticClass)) {
      throw const FormatException('Probabilitas kelas tidak valid.');
    }

    final classProbabilities = <String, double>{};
    for (final type in PlasticTypes.all) {
      final score = rawProbabilities[type.code];
      if (score is! num) {
        throw const FormatException('Probabilitas kelas tidak lengkap.');
      }
      classProbabilities[type.code] = _readScore(score, type.code);
    }
    if (hasNonPlasticClass) {
      classProbabilities['NON_PLASTIC'] = _readScore(
        rawProbabilities['NON_PLASTIC'],
        'NON_PLASTIC',
      );
    }

    final rankedProbabilities = classProbabilities.entries.toList()
      ..sort((first, second) => second.value.compareTo(first.value));
    if ((rankedProbabilities[0].value - confidence).abs() > 0.00001 ||
        ((rankedProbabilities[0].value - rankedProbabilities[1].value) - margin)
                .abs() >
            0.00001) {
      throw const FormatException(
        'Confidence atau margin tidak sesuai probabilitas kelas.',
      );
    }
    if (status == PredictionStatus.recognized &&
        rankedProbabilities.first.key != plasticType!.code) {
      throw const FormatException(
        'Kelas plastik bukan probabilitas tertinggi.',
      );
    }
    if (status == PredictionStatus.nonPlastic &&
        rankedProbabilities.first.key != 'NON_PLASTIC') {
      throw const FormatException(
        'Status non-plastik tidak sesuai probabilitas kelas.',
      );
    }

    final message = json['message'];
    if (message is! String || message.isEmpty) {
      throw const FormatException('Pesan hasil prediksi tidak tersedia.');
    }

    return PredictionResult(
      status: status,
      plasticType: plasticType,
      confidence: confidence,
      margin: margin,
      classProbabilities: classProbabilities,
      message: message,
    );
  }

  static double _readScore(Object? value, String name) {
    if (value is! num || value < 0 || value > 1) {
      throw FormatException('Nilai $name tidak valid.');
    }
    return value.toDouble();
  }
}
