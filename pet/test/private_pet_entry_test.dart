import 'package:aivexus_pet/main.dart';
import 'package:aivexus_pet/pet_presets.dart';
import 'package:aivexus_pet/private_pet_gallery.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main(){
  testWidgets('Ranma home has the character picker and photo button but no gallery lightning shortcut', (tester) async {
    final preset=petPresets.singleWhere((p)=>p.id=='ranma');
    SharedPreferences.setMockInitialValues({'pet.avatar.colors':preset.avatar.toStorage()});
    await tester.pumpWidget(const PetApp());
    await tester.pump(const Duration(milliseconds:150));
    expect(find.byTooltip('Preset characters'),findsOneWidget);
    expect(find.byTooltip('Import photo'),findsOneWidget);
    expect(find.byTooltip('Lamù e Ataru'),findsNothing);
    expect(find.byIcon(Icons.bolt),findsNothing);
    expect(find.text('Lamù and Ataru gallery'),findsNothing);
  });

  for(final id in ['lamu','ataru']){
    testWidgets('$id keeps the live zap and opens the gallery from its text action', (tester) async {
      final preset=petPresets.singleWhere((p)=>p.id==id);
      SharedPreferences.setMockInitialValues({'pet.avatar.colors':preset.avatar.toStorage()});
      await tester.pumpWidget(const PetApp());
      await tester.pump(const Duration(milliseconds:150));
      expect(find.byTooltip('Lamù e Ataru'),findsNothing);
      expect(find.byIcon(Icons.bolt),findsOneWidget);
      expect(find.text('Lamù and Ataru: the zap'),findsOneWidget);
      await tester.tap(find.text('Lamù and Ataru gallery'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds:600));
      expect(find.byType(PrivatePetGallery),findsOneWidget);
      expect(find.text('Personaggi'),findsOneWidget);
      expect(find.text('Teatrini'),findsOneWidget);
    });
  }
}
