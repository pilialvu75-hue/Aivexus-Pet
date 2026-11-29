import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aivexus_pet/main.dart';
import 'package:aivexus_pet/pet_motion.dart';
import 'package:aivexus_pet/photo_avatar.dart';
import 'package:aivexus_pet/sheep_scenes.dart';

void main() {
  test('play-all visits all scenes exactly once and then stops', () {
    final visited=<int>[];
    int? id=sheepScenes.keys.first;
    while(id!=null && visited.length<=32){
      visited.add(id);
      id=nextSheepScene(id);
    }
    expect(visited,sheepScenes.keys.toList());
    expect(id,isNull);
    expect(nextSheepScene(20),isNull);
  });
  test('stable sheep catalog contains 32 translated scenes', () {
    expect(sheepScenes.keys, [...List.generate(20, (i)=>i), ...List.generate(12, (i)=>i+23)]);
    for (final labels in sheepScenes.values) {
      expect(labels.length, 4);
      expect(labels.every((label)=>label.trim().isNotEmpty), isTrue);
    }
    for (final id in [-1,20,21,22,35]) {
      expect(isSheepScene(id), isFalse);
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
