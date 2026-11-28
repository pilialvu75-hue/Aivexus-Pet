import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:aivexus_pet/photo_avatar.dart';
void main(){
 test('avatar rig round trip and legacy migration',(){
  const a=PhotoAvatar(Colors.red,Colors.black,Colors.blue,faceWidth:19,eyeSpacing:11,hairLength:2);
  final restored=PhotoAvatar.fromStorage(a.toStorage())!;
  expect(restored.toStorage(),a.toStorage());
  const fox=PhotoAvatar(Colors.orange,Colors.brown,Colors.red,kind:AvatarKind.fox);
  expect(PhotoAvatar.fromStorage(fox.toStorage())!.kind,AvatarKind.fox);
  expect(PhotoAvatar.fromStorage(fox.toStorage().take(6).toList())!.kind,AvatarKind.human);
  expect(PhotoAvatar.fromStorage([...fox.toStorage().take(6),'99']),isNull);
  expect(PhotoAvatar.fromStorage(a.toStorage().take(3).toList())!.faceWidth,16);
  expect(PhotoAvatar.fromStorage(['-1','0','0']),isNull);
  expect(PhotoAvatar.fromStorage(['0','0','0','99','9','0']),isNull);
 });
}
