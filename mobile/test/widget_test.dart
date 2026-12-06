import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:plastic_waste_app/app/plastic_scan_app.dart';
import 'package:plastic_waste_app/data/plastic_types.dart';
import 'package:plastic_waste_app/data/prediction_result.dart';
import 'package:plastic_waste_app/pages/result_page.dart';
import 'package:plastic_waste_app/pages/scan_page.dart';
import 'package:plastic_waste_app/widgets/app_components.dart';

void main() {
  testWidgets('mobile navigation opens all four pages', (tester) async {
    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const PlasticScanApp());
    await tester.pumpAndSettle();

    expect(find.text('Yuk kenali sampah plastikmu'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('nav-scan')));
    await tester.pumpAndSettle();
    expect(find.text('Scan Plastik'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('nav-result')));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada hasil'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('nav-learn')));
    await tester.pumpAndSettle();
    expect(find.text('Kenalan sama 4 jenis plastik yuk!'), findsOneWidget);
    for (final plasticType in PlasticTypes.all) {
      expect(find.text(plasticType.description), findsOneWidget);
    }

    await tester.tap(find.byKey(const ValueKey('nav-home')));
    await tester.pumpAndSettle();
    expect(find.text('Jenis yang bisa dikenali'), findsOneWidget);
  });

  testWidgets('tablet navigation is shown above the page', (tester) async {
    tester.view.physicalSize = const Size(800, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const PlasticScanApp());
    await tester.pumpAndSettle();

    expect(find.text('Plastik Scan'), findsOneWidget);
    expect(find.byKey(const ValueKey('nav-home')), findsOneWidget);
  });

  testWidgets('desktop sidebar and page layouts do not overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 832);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const PlasticScanApp());
    await tester.pumpAndSettle();

    expect(find.text('PlastikScan'), findsOneWidget);
    expect(find.text('Yuk kenali sampah plastikmu'), findsOneWidget);
    expect(find.byKey(const ValueKey('nav-learn')), findsOneWidget);
    final desktopSidebar = find.byKey(const ValueKey('desktop-sidebar'));
    expect(desktopSidebar, findsOneWidget);
    expect(tester.getTopLeft(desktopSidebar).dx, 16);
    expect(
      tester.getSize(find.text('Yuk kenali sampah plastikmu')).height,
      greaterThan(0),
    );
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('nav-learn')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('desktop-sidebar')), findsOneWidget);
    expect(find.text('Kenalan sama 4 jenis plastik yuk!'), findsOneWidget);
    final learnBanner = tester.getRect(
      find.byKey(const ValueKey('learn-banner')),
    );
    final learnMascot = tester.getRect(
      find.descendant(
        of: find.byKey(const ValueKey('learn-banner')),
        matching: find.byType(BottleMascot),
      ),
    );
    expect(learnMascot.top, greaterThanOrEqualTo(learnBanner.top));
    expect(learnMascot.bottom, lessThanOrEqualTo(learnBanner.bottom));
    expect(tester.takeException(), isNull);
    for (final plasticType in PlasticTypes.all) {
      expect(find.text(plasticType.description), findsOneWidget);
    }

    await tester.tap(find.byKey(const ValueKey('nav-scan')));
    await tester.pumpAndSettle();
    expect(find.text('Sudah pas?'), findsOneWidget);
    expect(find.text('Cahaya terang'), findsOneWidget);
    expect(find.text('Satu objek'), findsOneWidget);
    expect(find.text('Tidak buram'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('nav-result')));
    await tester.pumpAndSettle();
    expect(find.text('Hasil Scan'), findsOneWidget);
    expect(find.text('Belum ada hasil'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('desktop, tablet, and mobile layouts fit each page', (
    tester,
  ) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final size in [
      const Size(1440, 900),
      const Size(1025, 620),
      const Size(1024, 768),
      const Size(800, 900),
      const Size(601, 800),
      const Size(600, 800),
      const Size(390, 844),
      const Size(320, 640),
    ]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(const PlasticScanApp());
      await tester.pumpAndSettle();

      expect(find.text('Yuk kenali sampah plastikmu'), findsOneWidget);
      final expectedNavKey = size.width > 1024
          ? 'desktop-sidebar'
          : size.width > 600
          ? 'tablet-navigation'
          : 'mobile-navigation';
      expect(find.byKey(ValueKey(expectedNavKey)), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'Home at $size');

      for (final page in [
        (index: 'scan', heading: 'Scan Plastik'),
        (index: 'result', heading: 'Hasil Scan'),
        (index: 'learn', heading: 'Belajar'),
        (index: 'home', heading: 'Yuk kenali sampah plastikmu'),
      ]) {
        await tester.tap(find.byKey(ValueKey('nav-${page.index}')));
        await tester.pumpAndSettle();
        expect(find.text(page.heading), findsOneWidget);
        expect(tester.takeException(), isNull, reason: '${page.index} at $size');
      }
    }
  });

  testWidgets('recognized ResultPage and loading ScanPage fit all viewports', (
    tester,
  ) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final recognized = PredictionResult.fromJson(const {
      'status': 'recognized',
      'predicted_class': 'PET',
      'confidence': 0.92,
      'margin': 0.88,
      'class_probabilities': {'PET': 0.92, 'HDPE': 0.04, 'PP': 0.02, 'PS': 0.02},
      'message': 'Jenis plastik berhasil diprediksi.',
    });

    final samplePng = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
    );

    for (final size in [
      const Size(1280, 832),
      const Size(800, 900),
      const Size(360, 760),
    ]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ResultPage(
              prediction: recognized,
              imageBytes: samplePng,
              onScanAgain: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('PET  1'), findsOneWidget);
      expect(find.text('Tingkat keyakinan 92%'), findsOneWidget);
      expect(find.text('Scan Lagi'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ScanPage(
              imageBytes: samplePng,
              isClassifying: true,
              onOpenCamera: () {},
              onPickGallery: () {},
              onClassify: () {},
              onClearImage: () {},
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Lagi mengenali plastikmu...'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });
}
