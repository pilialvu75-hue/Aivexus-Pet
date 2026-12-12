import 'package:aivexus_pet/main.dart';
import 'package:aivexus_pet/pet_presets.dart';
import 'package:aivexus_pet/sprite_preset_data.dart';
import 'package:aivexus_pet/sprite_preset_painter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('the runaway note plays in the full-size stage then disappears', () {
    expect(mikuNoteTrack, hasLength(125));
    expect(mikuNoteTrack.first[4],1);
    expect(mikuNoteTrack.last[4],0);
    expect(mikuNoteTrack[64][1],15);
    expect(mikuNoteTrack[104][2],126);
    for(final frame in mikuNoteTrack){
      expect(frame[0]+96, inInclusiveRange(96,192));
      expect(frame[2], inInclusiveRange(4,180));
      expect(frame[3], inInclusiveRange(10,85));
    }
  });

  testWidgets('Miku launches a live note scene and returns to the same selection', (tester) async {
    final preset=petPresets.firstWhere((p)=>p.id=='miku');
    SharedPreferences.setMockInitialValues({'pet.avatar.colors':preset.avatar.toStorage()});
    await tester.pumpWidget(const PetApp());
    await tester.pump(const Duration(milliseconds:150));
    await tester.tap(find.text('The runaway note'));
    await tester.pump(const Duration(milliseconds:240));
    final stage=find.byWidgetPredicate((w)=>w is CustomPaint && w.painter is MikuNotePainter);
    expect(stage,findsOneWidget);
    expect(tester.widget<CustomPaint>(stage).size,const Size(192,96));
    await tester.pump(const Duration(milliseconds:5200));
    expect(stage,findsNothing);
    final prefs=await SharedPreferences.getInstance();
    expect(prefs.getStringList('pet.avatar.colors'),preset.avatar.toStorage());
  });
}
