import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:plastic_waste_app/app/plastic_scan_app.dart';
import 'package:plastic_waste_app/data/plastic_types.dart';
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

  testWidgets('desktop top navigation and page layouts do not overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 832);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const PlasticScanApp());
    await tester.pumpAndSettle();

    expect(find.text('Plastik Scan'), findsOneWidget);
    expect(find.text('Yuk kenali sampah plastikmu'), findsOneWidget);
    expect(find.byKey(const ValueKey('nav-learn')), findsOneWidget);
    final desktopNavigation = find.byKey(const ValueKey('desktop-navigation'));
    expect(desktopNavigation, findsOneWidget);
    expect(tester.getTopLeft(desktopNavigation).dy, lessThan(100));
    final navigationPosition = tester.getTopLeft(desktopNavigation);
    expect(
      tester.getSize(find.text('Yuk kenali sampah plastikmu')).height,
      greaterThan(0),
    );
    expect(tester.takeException(), isNull);
    await tester.tap(find.byKey(const ValueKey('nav-learn')));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(desktopNavigation), navigationPosition);
    expect(find.text('Kenalan sama 4 jenis plastik yuk!'), findsOneWidget);
    final learnBanner = tester.getRect(
      find.byKey(const ValueKey('learn-banner')),
    );
    final learnMascot = tester.getRect(find.byType(BottleMascot));
    expect(learnMascot.top, greaterThanOrEqualTo(learnBanner.top));
    expect(learnMascot.bottom, lessThanOrEqualTo(learnBanner.bottom));
    expect(tester.takeException(), isNull);
    for (final plasticType in PlasticTypes.all) {
      expect(find.text(plasticType.description), findsOneWidget);
    }

    await tester.tap(find.byKey(const ValueKey('nav-scan')));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(desktopNavigation), navigationPosition);
    expect(find.text('Sudah pas?'), findsOneWidget);
    expect(find.text('Cahaya terang'), findsOneWidget);
    expect(find.text('Foto di tempat yang cukup cahaya'), findsOneWidget);
    expect(find.text('Satu sampah per foto'), findsOneWidget);
    expect(find.text('Tahan kamera sebentar'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('nav-result')));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(desktopNavigation), navigationPosition);
    expect(find.text('Belum ada hasil'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
