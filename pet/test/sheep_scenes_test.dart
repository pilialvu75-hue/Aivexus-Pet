import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aivexus_pet/main.dart';
import 'package:aivexus_pet/pet_motion.dart';
import 'package:aivexus_pet/photo_avatar.dart';
import 'package:aivexus_pet/sheep_scenes.dart';
import 'package:aivexus_pet/sheep_master_frames.dart';

void main() {
  test('play-all visits all scenes exactly once and then stops', () {
    final visited=<int>[];
    int? id=sheepScenes.keys.first;
    while(id!=null && visited.length<=33){
      visited.add(id);
      id=nextSheepScene(id);
    }
    expect(visited,sheepScenes.keys.toList());
    expect(id,isNull);
    expect(nextSheepScene(20),isNull);
  });
  test('stable sheep catalog contains 33 translated scenes', () {
    expect(sheepScenes.keys, [...List.generate(20, (i)=>i), ...List.generate(13, (i)=>i+23)]);
    for (final labels in sheepScenes.values) {
      expect(labels.length, 4);
      expect(labels.every((label)=>label.trim().isNotEmpty), isTrue);
    }
    for (final id in [-1,20,21,22,36]) {
      expect(isSheepScene(id), isFalse);
    }
  });
  testWidgets('pair scenes paint independent full-size actors', (tester) async {
    for(final id in [13,14,33]){
      for(final tick in [0,30,94,149]){
        final recorder=ui.PictureRecorder();
        final canvas=Canvas(recorder);
        SheepPainter(400+tick*40.0,PetAction.walk,scene:id,elapsed:tick*40.0).paint(canvas,const Size(96,96));
        canvas.save();canvas.translate(96,0);
        PairPreviewPainter(black:id==33,chase:id==13&&tick<95,elapsed:tick*40.0).paint(canvas,const Size(96,96));
        canvas.restore();
        final picture=recorder.endRecording();
        final image=await picture.toImage(192,96);
        expect(image.width,192);expect(image.height,96);
        image.dispose();picture.dispose();
      }
    }
  });
  test('approved wolf atlas and moon timeline are complete', () {
    expect(wolfFrames.length,20);
    expect(wolfFrames.every((f)=>f.length==4096),isTrue);
    expect(wolfColors.length,16);
    expect(moonRevealFrames.length,240);
    expect(SheepPainter.sceneDuration(28),9600);
    expect(moonRevealFrames.first,-5);
    expect(moonRevealFrames[43],8);
    expect(moonRevealFrames[146],16);
    expect(moonRevealFrames.last,-5);
    expect(moonRevealFrames.where((f)=>f>=0).every((f)=>f<20),isTrue);
  });
  testWidgets('moon reveal paints all 240 ticks', (tester) async {
    for(var tick=0;tick<240;tick++){
      final recorder=ui.PictureRecorder();
      SheepPainter(400+tick*40.0,PetAction.walk,scene:28,elapsed:tick*40.0).paint(Canvas(recorder),const Size(96,96));
      recorder.endRecording().dispose();
    }
  });
  test('Chibi reentry timeline preserves water contact, extinction and bath', () {
    expect(SheepPainter.sceneDuration(35),9600);
    expect(reentryFrames.length,240);
    expect(reentryEffects.length,240);
    expect(reentryFrames.every(masterIds.contains),isTrue);
    expect(reentryFrames.sublist(90,96).every((id)=>id==52||id==53),isTrue);
    expect(reentryFrames.sublist(96,128).every((id)=>id==54),isTrue);
    expect(reentryFrames.sublist(128,178).every((id)=>[49,50,51].contains(id)),isTrue);
    expect(reentryFrames.last,31);
    final water=<int>{};
    final flame=<int>{};
    final steam=<int>{};
    for(var tick=0;tick<240;tick++){
      final data=reentryEffects[tick];
      expect(data.length%10,0);
      for(var i=0;i<data.length;i+=10){
        int read(int j)=>int.parse(data.substring(j,j+2),radix:16);
        final x=read(i),y=read(i+2),w=read(i+4),h=read(i+6),c=read(i+8);
        expect(x+w,lessThanOrEqualTo(96));
        expect(y+h,lessThanOrEqualTo(96));
        expect(w,greaterThan(0));expect(h,greaterThan(0));
        expect(c,inInclusiveRange(0,6));
        if(c<=2)water.add(tick);
        if(c==3||c==4)flame.add(tick);
        if(c>=5)steam.add(tick);
      }
    }
    expect(water,containsAll([90,96,110,115]));
    expect(flame,contains(96));
    expect(flame.every((tick)=>tick>=96&&tick<108),isTrue);
    expect(steam,containsAll([101,110,120]));
    expect(reentryEffects.skip(128).every((s)=>s.isEmpty),isTrue);
  });
  testWidgets('Chibi reentry paints all 240 ticks without an exception', (tester) async {
    for(var tick=0;tick<240;tick++){
      final recorder=ui.PictureRecorder();
      SheepPainter(400+tick*40.0,PetAction.walk,style:AvatarStyle.chibi,scene:35,elapsed:tick*40.0)
          .paint(Canvas(recorder),const Size(96,96));
      recorder.endRecording().dispose();
    }
  });
  testWidgets('all sheep scenes paint at every sampled phase in every style', (tester) async {
    for (final id in sheepScenes.keys) {
      final duration=SheepPainter.sceneDuration(id);
      expect(duration, greaterThan(0));
      for (final style in AvatarStyle.values) {
        for (final fraction in [0.0,.2,.5,.8,1.0]) {
          final recorder=ui.PictureRecorder();
          final canvas=Canvas(recorder);
          SheepPainter(400+duration*fraction,PetAction.walk,style:style,scene:id,elapsed:duration*fraction).paint(canvas,const Size(96,96));
          final picture=recorder.endRecording();
          picture.dispose();
        }
      }
    }
  });
}
