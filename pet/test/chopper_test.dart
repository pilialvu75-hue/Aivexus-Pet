import 'package:aivexus_pet/main.dart';
import 'package:aivexus_pet/photo_avatar.dart';
import 'package:aivexus_pet/sprite_preset_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('Chopper is appended to the sprite protocol and has cotton candy frames', () {
    expect(AvatarKind.luffy.index, 33);
    expect(AvatarKind.chopper.index, 34);
    final slot=AvatarKind.chopper.index-AvatarKind.lamu.index;
    final frames=spritePresetFrames[slot];
    expect(frames,hasLength(22));
    expect(spritePresetMoves[slot][1].map((i)=>frames[i]).toSet().length,greaterThanOrEqualTo(4));
    expect(chopperSceneFrames.first,0);
    expect(chopperSceneFrames.last,0);
    expect(chopperSceneFrames.toSet().containsAll([16,17,18,19,20,21]),isTrue);
  });

  test('Each transformation has its own action then returns to small', () {
    expect(chopperTransformBeats,hasLength(3));
    for (var i=0;i<chopperTransformBeats.length;i++) {
      final scene=chopperTransformBeats[i];
      expect(scene.first,[0,0,0,0]);
      expect(scene.last,[0,0,0,0]);
      expect(scene.map((row)=>row[0]).toSet(),{0,i+1});
      final action=scene.where((row)=>row[0]!=0);
      expect(action.map((row)=>row[3]).toSet().length,greaterThanOrEqualTo(4));
      expect(action.every((row)=>row[1]>0&&row[1]<=1000&&row[2].abs()<=1000),isTrue);
    }
    final stride=chopperTransformBeats[0].where((row)=>row[0]==1);
    expect(stride.any((row)=>row[2]<-600),isTrue);
    expect(stride.any((row)=>row[2]>600),isTrue);
    final stomp=chopperTransformBeats[2].where((row)=>row[1]==1000);
    expect(stomp.map((row)=>row[3]).toSet(),{9,10,11,12});
  });

  testWidgets('Chopper is selectable in the same character picker as Luffy', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const PetApp());
    await tester.pump(const Duration(milliseconds:100));
    await tester.tap(find.byTooltip('Preset characters'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds:400));
    await tester.scrollUntilVisible(find.text('Tony Tony Chopper'),260);
    await tester.tap(find.text('Tony Tony Chopper'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds:400));
    expect(find.byWidgetPredicate((w)=>w is CustomPaint && w.painter is AvatarPainter &&
      (w.painter as AvatarPainter).avatar.kind==AvatarKind.chopper),findsOneWidget);
  });
}
