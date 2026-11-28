import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aivexus_pet/pet_export.dart';
import 'package:aivexus_pet/photo_avatar.dart';
import 'package:aivexus_pet/pet_motion.dart';
void main(){
 TestWidgetsFlutterBinding.ensureInitialized();
 test('export renders PNG with requested dimensions and background alpha',() async {
  final painter=AvatarPainter(const PhotoAvatar(Colors.orange,Colors.brown,Colors.blue),AvatarStyle.amigurumi,500,PetAction.walk);
  for(final transparent in [true,false]){
   final bytes=await renderPetPng(painter,transparent:transparent);
   expect(bytes.take(8),[137,80,78,71,13,10,26,10]);
   final codec=await ui.instantiateImageCodec(bytes);
   final frame=await codec.getNextFrame();
   expect(frame.image.width,512);
   expect(frame.image.height,512);
   final rgba=await frame.image.toByteData(format:ui.ImageByteFormat.rawRgba);
   expect(rgba!.getUint8(3),transparent?0:255);
   frame.image.dispose();codec.dispose();
  }
 });
}
