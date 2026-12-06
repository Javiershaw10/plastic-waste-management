import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:plastic_waste_app/data/prediction_result.dart';
import 'package:plastic_waste_app/pages/result_page.dart';
import 'package:plastic_waste_app/services/prediction_api.dart';
import 'package:plastic_waste_app/widgets/app_components.dart';

const _recognizedResponse = {
  'status': 'recognized',
  'predicted_class': 'HDPE',
  'confidence': 0.81,
  'margin': 0.71,
  'class_probabilities': {'HDPE': 0.81, 'PET': 0.1, 'PP': 0.06, 'PS': 0.03},
  'message': 'Jenis plastik berhasil diprediksi.',
};

const _unknownResponse = {
  'status': 'unknown',
  'predicted_class': null,
  'confidence': 0.42,
  'margin': 0.06,
  'class_probabilities': {'HDPE': 0.42, 'PET': 0.36, 'PP': 0.14, 'PS': 0.08},
  'message': 'Objek belum dapat dikenali. Coba foto ulang.',
};

const _nonPlasticResponse = {
  'status': 'non_plastic',
  'predicted_class': null,
  'confidence': 0.71,
  'margin': 0.61,
  'class_probabilities': {
    'HDPE': 0.06,
    'PET': 0.10,
    'PP': 0.08,
    'PS': 0.05,
    'NON_PLASTIC': 0.71,
  },
  'message': 'Objek ini tidak dikenali sebagai salah satu jenis plastik.',
};

class _FakeHttpClient extends http.BaseClient {
  _FakeHttpClient(this.handler);

  final Future<http.StreamedResponse> Function(http.BaseRequest request)
  handler;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) =>
      handler(request);
}

http.StreamedResponse _jsonResponse(
  Map<String, Object?> body, {
  int statusCode = 200,
}) {
  return http.StreamedResponse(
    Stream.value(utf8.encode(jsonEncode(body))),
    statusCode,
    headers: const {'content-type': 'application/json'},
  );
}

void main() {
  test(
    'uploads image as multipart field file and parses backend response',
    () async {
      final client = _FakeHttpClient((request) async {
        expect(request, isA<http.MultipartRequest>());
        final multipart = request as http.MultipartRequest;
        expect(multipart.method, 'POST');
        expect(multipart.url, Uri.parse('http://localhost:8000/predict'));
        expect(multipart.files, hasLength(1));
        expect(multipart.files.single.field, 'file');
        return _jsonResponse(_recognizedResponse);
      });
      final api = PredictionApi(
        client: client,
        predictUri: Uri.parse('http://localhost:8000/predict'),
      );
      addTearDown(api.close);

      final result = await api.classify(Uint8List.fromList([1, 2, 3]));

      expect(result.status, PredictionStatus.recognized);
      expect(result.plasticType?.code, 'HDPE');
      expect(result.confidence, 0.81);
    },
  );

  testWidgets('parses backend unknown status and message', (tester) async {
    final api = PredictionApi(
      client: _FakeHttpClient((_) async => _jsonResponse(_unknownResponse)),
      predictUri: Uri.parse('http://localhost:8000/predict'),
    );
    addTearDown(api.close);

    final result = await api.classify(Uint8List.fromList([1, 2, 3]));

    expect(result.status, PredictionStatus.unknown);
    expect(result.plasticType, isNull);
    expect(result.message, 'Objek belum dapat dikenali. Coba foto ulang.');

    await tester.pumpWidget(
      MaterialApp(
        home: ResultPage(
          prediction: result,
          imageBytes: null,
          onScanAgain: () {},
        ),
      ),
    );
    expect(find.text('Objek belum dikenali'), findsOneWidget);
    expect(find.text(result.message), findsOneWidget);
  });

  testWidgets('shows non-plastic classification distinctly', (tester) async {
    final result = PredictionResult.fromJson(_nonPlasticResponse);

    expect(result.status, PredictionStatus.nonPlastic);
    expect(result.plasticType, isNull);
    expect(result.classProbabilities['NON_PLASTIC'], 0.71);

    await tester.pumpWidget(
      MaterialApp(
        home: ResultPage(
          prediction: result,
          imageBytes: null,
          onScanAgain: () {},
        ),
      ),
    );

    expect(find.text('Bukan sampah plastik'), findsOneWidget);
    expect(find.text(result.message), findsOneWidget);
    expect(find.text('Keyakinan non-plastik 71%'), findsOneWidget);
  });

  testWidgets('shows actual mapped plastic details and confidence', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final result = PredictionResult.fromJson(_recognizedResponse);

    await tester.pumpWidget(
      MaterialApp(
        home: ResultPage(
          prediction: result,
          imageBytes: null,
          onScanAgain: () {},
        ),
      ),
    );

    expect(find.text('HDPE  2'), findsOneWidget);
    expect(find.text('High-Density Polyethylene'), findsOneWidget);
    expect(find.text('Tingkat keyakinan 81%'), findsOneWidget);
    expect(
      find.text(
        'HDPE adalah plastik yang cukup kuat dan sering dijumpai pada botol '
        'sabun, sampo, serta wadah rumah tangga.',
      ),
      findsOneWidget,
    );
    expect(find.text('Tahan lembap'), findsOneWidget);
    expect(find.textContaining('Wadah HDPE dapat diterima'), findsOneWidget);
  });

  testWidgets('shows a larger image in the desktop result card', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 832);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: ResultPage(
          prediction: PredictionResult.fromJson(_recognizedResponse),
          imageBytes: null,
          onScanAgain: () {},
        ),
      ),
    );

    final imagePreview = find.byType(ImagePreview);
    expect(imagePreview, findsOneWidget);
    expect(tester.getSize(imagePreview).width, greaterThan(200));
    expect(tester.getSize(imagePreview).height, greaterThan(230));
  });

  test('surfaces backend validation errors', () async {
    final api = PredictionApi(
      client: _FakeHttpClient(
        (_) async => _jsonResponse({
          'detail': 'Format gambar tidak didukung.',
        }, statusCode: 400),
      ),
      predictUri: Uri.parse('http://localhost:8000/predict'),
    );
    addTearDown(api.close);

    await expectLater(
      api.classify(Uint8List.fromList([1])),
      throwsA(
        isA<PredictionApiException>().having(
          (error) => error.message,
          'message',
          'Format gambar tidak didukung.',
        ),
      ),
    );
  });

  test('returns a friendly error when the backend cannot be reached', () async {
    final api = PredictionApi(
      client: _FakeHttpClient(
        (_) => Future.error(http.ClientException('Connection refused')),
      ),
      predictUri: Uri.parse('http://localhost:8000/predict'),
    );
    addTearDown(api.close);

    await expectLater(
      api.classify(Uint8List.fromList([1])),
      throwsA(isA<PredictionApiException>()),
    );
  });
}
