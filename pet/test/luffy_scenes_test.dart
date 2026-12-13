import 'package:aivexus_pet/main.dart';
import 'package:aivexus_pet/photo_avatar.dart';
import 'package:aivexus_pet/sprite_preset_data.dart';
import 'package:aivexus_pet/sprite_preset_painter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('Luffy reuses the native preset catalog without renumbering existing pets', () {
    expect(AvatarKind.wolf.index,3);
    expect(AvatarKind.miku.index,32);
    expect(AvatarKind.luffy.index,33);
    final frames=spritePresetFrames[33-30];
    expect(frames.toSet(),hasLength(22));
    expect(spritePresetMoves[33-30][1].toSet(),hasLength(4));
    expect(luffySceneFrames,hasLength(10));
    for(final scene in luffySceneFrames.take(3)){
      expect(scene,hasLength(15));
      expect(scene.first,0);
      expect(scene.last,0);
      expect(scene.toSet().length,greaterThanOrEqualTo(5));
      expect(scene.every((i)=>i>=0 && i<frames.length),isTrue);
    }
    expect(luffySceneFrames[0],contains(7));
    expect(luffySceneFrames[1],contains(10));
    expect(luffySceneFrames[2],contains(11));
  });
  test('the arm crosses the stage and the treasure has no stretch', () {
    final arm = luffyStages[0];
    final chest = luffyStages[2];
    expect(luffyStages[1], isEmpty); // Hat choreography stays as before.
    expect(arm.length, chest.length);
    expect(arm.first, [0,0,64]);
    expect(arm.last, [0,0,64]);
    expect(chest.last, [0,0,64]);
    expect(arm.where((row)=>row.length>3 && row[3]+row[5]>=180).length, greaterThanOrEqualTo(5));
    expect(arm.every((row)=>row[0]==0), isTrue);
    expect(chest.map((row)=>row[0]), contains(70)); // Run to the chest.
    expect(chest.every((row)=>row[2]==64), isTrue);
    expect(chest[18].length, greaterThan(chest[12].length)); // Coins erupt after opening.
    for (final row in [...arm,...chest]) {
      expect((row.length-3)%5,0);
      for (var i=3;i<row.length;i+=5) {
        expect(row[i],greaterThanOrEqualTo(0));
        expect(row[i]+row[i+2],lessThanOrEqualTo(192));
        expect(row[i+1],greaterThanOrEqualTo(0));
        expect(row[i+1]+row[i+3],lessThanOrEqualTo(96));
      }
    }
  });

  test('the four approved Gear 5 skits retain their original choreography', () {
    expect(luffyAmbientOrder.where((i)=>i<7), [3,0,4,1,5,2,6]);
    final motion = <String>{};
    for(final scene in [3,4,5,6]){
      final stages=luffyStages[scene];
      expect(stages.first,[0,0,64]);
      expect(stages.last,[0,0,64]);
      final transformed=stages.where((r)=>r[2]==0).toList();
      expect(transformed,hasLength(22));
      expect(transformed.map((r)=>r[1]).toSet().length,greaterThanOrEqualTo(4));
      for(final r in transformed){
        expect(r[1],inInclusiveRange(0,spritePresetFrames[luffyGear5Slot].length-1));
        expect(r[0]+r[4],lessThanOrEqualTo(192));
        expect(r[3]+r[5],lessThanOrEqualTo(96));
        expect((r.length-6)%5,0);
      }
      motion.add(transformed.map((r)=>r.sublist(0,6).join(',')).join(';'));
    }
    expect(motion,hasLength(4));
    expect(luffyStages[3].where((r)=>r[2]==0&&r[3]<18),hasLength(greaterThan(6)));
    expect(luffyStages[5].where((r)=>r[2]==0&&r[4]<=12),isNotEmpty);
  });

  test('each new gear gets a turn, has its own art, and restores normal Luffy', () {
    expect(luffyAmbientOrder.toSet(), {0,1,2,3,4,5,6,7,8,9});
    expect(luffyAmbientOrder.length,10);
    final slots = <int>{};
    for (final scene in [7,8,9]) {
      final rows = luffyStages[scene];
      expect(rows.first,[0,0,64]);
      expect(rows.last,[0,0,64]);
      expect(slots.add(luffyStageSlots[scene]),isTrue);
      for (final row in rows.where((r)=>r[2]==0)) {
        expect(row[1],inInclusiveRange(0,21));
        expect(row[0]+row[4],lessThanOrEqualTo(192));
        expect(row[3]+row[5],lessThanOrEqualTo(96));
        expect((row.length-6)%5,0);
      }
    }
    final heat = luffyStages[7].skip(3).take(26).toList();
    expect(heat.every((r)=>r[0]==0&&r[3]==10),isTrue);
    expect(heat.map((r)=>r[1]).toSet().length,greaterThan(6));
    expect(luffyStages[7].any((r)=>r[0]>=100),isTrue);
    expect(luffyStages[8].where((r)=>r[2]==0).every((r)=>r[0]==0),isTrue);
    expect(luffyStages[9].where((r)=>r[2]==0).map((r)=>r[3]),containsAll([15,9,0]));
  });

  testWidgets('Luffy can be selected in the regular picker and finish a scene', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const PetApp());
    await tester.pump(const Duration(milliseconds:100));
    await tester.tap(find.byTooltip('Preset characters'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds:400));
    await tester.scrollUntilVisible(find.text('Luffy (One Piece)'),260);
    await tester.tap(find.text('Luffy (One Piece)'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds:400));
    final pix = find.byWidgetPredicate((w) =>
      w is CustomPaint && w.painter is AvatarPainter &&
        (w.painter as AvatarPainter).avatar.kind==AvatarKind.luffy);
    int? frame() => (tester.widget<CustomPaint>(pix).painter as AvatarPainter).spriteFrame;
    expect(pix,findsOneWidget);
    expect(frame(),isNull);
    await tester.tap(find.text('Luffy scenes'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds:400));
    expect(find.text('Gum-Gum reach'),findsOneWidget);
    expect(find.text('Hat in the wind'),findsOneWidget);
    expect(find.text('Pirate’s prize'),findsOneWidget);
    await tester.tap(find.text('Gum-Gum reach'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds:520));
    final stage = find.byWidgetPredicate((w) => w is CustomPaint && w.painter is LuffyStagePainter);
    expect((tester.widget<CustomPaint>(stage).painter as LuffyStagePainter).scene,0);
    expect(tester.getSize(stage).width,192);
    await tester.pump(const Duration(milliseconds:3500));
    expect(stage,findsNothing);
    expect(frame(),isNull);

    await tester.tap(find.text('Luffy scenes'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds:400));
    await tester.tap(find.text('Pirate’s prize'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds:1900));
    expect((tester.widget<CustomPaint>(stage).painter as LuffyStagePainter).scene,2);
    await tester.pump(const Duration(milliseconds:1700));
    expect(stage,findsNothing);
    expect(frame(),isNull);
  });
}
