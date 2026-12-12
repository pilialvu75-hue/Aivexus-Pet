import 'dart:convert';
import 'dart:io';
import 'package:aivexus_pet/private_pet_gallery.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('only two pets are selectable and all four scenes can be opened', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: PrivatePetGallery()));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Lamù'), findsOneWidget);
    expect(find.text('Ataru'), findsOneWidget);
    expect(find.text('Ten'), findsNothing);
    expect(find.text('Shinobu'), findsNothing);
    await tester.tap(find.text('Ataru'));
    await tester.pump(const Duration(milliseconds: 250));
    final ataru = tester.widget<SegmentedButton<int>>(find.byType(SegmentedButton<int>));
    expect(ataru.selected, {1});
    await tester.tap(find.text('Teatrini'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(privatePetScenes, hasLength(4));
    for (final entry in privatePetScenes.entries) {
      expect(find.text(entry.key), findsOneWidget);
      await tester.tap(find.text(entry.key));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      final image = tester.widget<Image>(find.byType(Image));
      expect((image.image as AssetImage).assetName, 'assets/private_pet/${entry.value}');
      expect(find.text('Ripeti'), findsOneWidget);
      await tester.pageBack();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    }
  });

  test('private payload contains both approved atlases and each animated WebP', () {
    for (final id in ['lamu', 'ataru']) {
      final manifest = jsonDecode(File('assets/private_pet/$id/manifest.json').readAsStringSync()) as Map<String, dynamic>;
      expect(manifest['frameCount'], 22);
      expect(manifest['frameWidth'], 64);
      expect(File('assets/private_pet/$id/$id-atlas-64.png').lengthSync(), greaterThan(100));
    }
    for (final file in privatePetScenes.values) {
      final asset = File('assets/private_pet/$file').readAsBytesSync();
      expect(asset.length, greaterThan(1000));
      expect(ascii.decode(asset.sublist(0, 4)), 'RIFF');
      expect(ascii.decode(asset.sublist(8, 12)), 'WEBP');
    }
  });
}
