import 'package:aivexus_pet/main.dart';
import 'package:aivexus_pet/pet_presets.dart';
import 'package:aivexus_pet/photo_avatar.dart';
import 'package:aivexus_pet/sprite_preset_data.dart';
import 'package:aivexus_pet/sprite_preset_painter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('the original pair has stable IDs and an independent two-form stage', () {
    expect(AvatarKind.wolf.index,3);
    expect(AvatarKind.luffy.index,33);
    expect(AvatarKind.zoro.index,35);
    expect(AvatarKind.ranma.index,36);
    expect(AvatarKind.akane.index,37);
    final pair = petPresets.where((p)=>['ranma','akane'].contains(p.id)).toList();
    expect(pair.map((p)=>p.avatar.spritePresetSlot),[12,13]);
    expect(spritePresetFrames[12],hasLength(22));
    expect(spritePresetFrames[13],hasLength(22));
    expect(spritePresetFrames[14],hasLength(22));
    expect(spritePresetFrames[15],hasLength(22));
    expect(spritePresetSourceSizes.take(12),everyElement(64));
    expect(spritePresetSourceSizes.skip(12).take(5),[128,128,128,128,64]);
    for(final frames in spritePresetFrames.skip(12).take(4)) {
      expect(frames.map((frame)=>frame.length),everyElement(128*128));
    }
    expect(spritePresetFrames[13].first,isNot(spritePresetFrames[15].first));
    expect(spritePresetFrames[12].first,isNot(spritePresetFrames[14].first));


    expect(ranmaAkaneTrack,hasLength(46));
    expect(ranmaAkaneTrack.map((r)=>r[3]).toSet(),{12,14});
    expect(ranmaAkaneTrack.where((r)=>r[3]==14),hasLength(13));
    expect(ranmaAkaneTrack.first, [0,0,0,12,96,0,0]);
    expect(ranmaAkaneTrack.last, [0,0,0,12,96,0,0]);
    for(final row in ranmaAkaneTrack){
      expect(row[0],inInclusiveRange(0,96));
      expect(row[4],inInclusiveRange(0,96));
      expect(row[2],inInclusiveRange(0,21));
      expect(row[6],inInclusiveRange(0,21));
      expect((row.length-7)%5,0);
      for(var i=7;i<row.length;i+=5){
        expect(row[i],greaterThanOrEqualTo(0));
        expect(row[i]+row[i+2],lessThanOrEqualTo(192));
        expect(row[i+1],greaterThanOrEqualTo(0));
        expect(row[i+1]+row[i+3],lessThanOrEqualTo(96));
      }
    }
  });

  test('Shampoo is only a cameo and the catch and turn retain stage bounds', () {
    expect(petPresets.any((p) => p.id.toLowerCase().contains('shampoo')),isFalse);
    expect(shampooRamenTrack,hasLength(53));
    expect(spritePresetFrames[16],hasLength(22));
    expect(spritePresetFrames[16].first,hasLength(64*64));
    expect(shampooRamenTrack[18][5],greaterThanOrEqualTo(0));
    expect(shampooRamenTrack[22][3],14); // catches the bowl
    expect(shampooRamenTrack[28][1],14); // Ranma reaches with the sticks
    expect(shampooRamenTrack[38][4],0); // Akane turns to eat
    expect(shampooRamenTrack.last[5],-1);
    for (final row in shampooRamenTrack) {
      expect((row.length-7)%5,0);
      for (var i=7;i<row.length;i+=5) {
        expect(row[i]+row[i+2],lessThanOrEqualTo(192));
        expect(row[i+1]+row[i+3],lessThanOrEqualTo(96));
      }
    }
  });

  for(final id in ['ranma','akane']){
    testWidgets('$id shows the same shared scene and restores the selected sprite', (tester) async {
      final preset=petPresets.firstWhere((p)=>p.id==id);
      SharedPreferences.setMockInitialValues({'pet.avatar.colors':preset.avatar.toStorage()});
      await tester.pumpWidget(const PetApp());
      await tester.pump(const Duration(milliseconds:150));
      await tester.tap(find.text('Ranma and Akane: the dojo bucket'));
      await tester.pump(const Duration(milliseconds:2100));
      final stage=find.byWidgetPredicate((w)=>w is CustomPaint && w.painter is RanmaAkanePainter);
      expect(stage,findsOneWidget);
      expect(tester.widget<CustomPaint>(stage).size,const Size(192,96));
      expect(ranmaAkaneTrack[(tester.widget<CustomPaint>(stage).painter as RanmaAkanePainter).beat][3],14);
      await tester.pump(const Duration(milliseconds:3800));
      expect(stage,findsNothing);
      final prefs=await SharedPreferences.getInstance();
      expect(prefs.getStringList('pet.avatar.colors'),preset.avatar.toStorage());
    });
  }
}
