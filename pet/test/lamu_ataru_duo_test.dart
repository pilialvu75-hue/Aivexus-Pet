import 'package:aivexus_pet/main.dart';
import 'package:aivexus_pet/pet_presets.dart';
import 'package:aivexus_pet/sprite_preset_data.dart';
import 'package:aivexus_pet/sprite_preset_painter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('the duo keeps both full-size characters and bounds the shock', () {
    expect(lamuAtaruDuoTrack,hasLength(75));
    expect(lamuAtaruDuoTrack.where((row)=>row[6]==1),hasLength(7));
    expect(lamuAtaruDuoTrack.first[0],0);
    expect(lamuAtaruDuoTrack.first[3],96);
    expect(lamuAtaruDuoTrack.last[2],0);
    expect(lamuAtaruDuoTrack.last[5],0);
    for(final row in lamuAtaruDuoTrack){
      expect(row[0]+96, inInclusiveRange(96,192));
      expect(row[3]+96, inInclusiveRange(96,192));
      expect(row[2], inInclusiveRange(0,21));
      expect(row[5], inInclusiveRange(0,21));
    }
  });

  for(final id in ['lamu','ataru']){
    testWidgets('$id starts the same full-width live duo', (tester) async {
      final preset=petPresets.firstWhere((p)=>p.id==id);
      SharedPreferences.setMockInitialValues({'pet.avatar.colors':preset.avatar.toStorage()});
      await tester.pumpWidget(const PetApp());
      await tester.pump(const Duration(milliseconds:150));
      await tester.tap(find.text('Lamù and Ataru: the zap'));
      await tester.pump(const Duration(milliseconds:240));
      final stage=find.byWidgetPredicate((w)=>w is CustomPaint && w.painter is LamuAtaruDuoPainter);
      expect(stage,findsOneWidget);
      expect(tester.widget<CustomPaint>(stage).size,const Size(192,96));
      await tester.pump(const Duration(milliseconds:3200));
      expect(stage,findsNothing);
      final prefs=await SharedPreferences.getInstance();
      expect(prefs.getStringList('pet.avatar.colors'),preset.avatar.toStorage());
    });
  }
}
