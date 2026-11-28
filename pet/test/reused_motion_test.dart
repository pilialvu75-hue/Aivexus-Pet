import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:aivexus_pet/reused_motion.dart';
import 'package:aivexus_pet/reused_layout.dart';

void main() {
  test('eSheep interpolation clamps and retargets continuously', () {
    final t=MotionTrack()..reset(Offset.zero,0)..moveTo(const Offset(100,50),0,100);
    expect(t.sample(50),const Offset(50,25));
    t.moveTo(const Offset(200,100),50,100);
    expect(t.sample(50),const Offset(50,25));
    expect(t.sample(200),const Offset(200,100));
    expect(t.isMoving(200),false);
  });
  test('eSheep drag ignores stale samples', () {
    final d=DragVelocity()..reset(Offset.zero,0)..add(const Offset(20,0),20);
    expect(d.tossForce(20),const Offset(10,0));
    expect(d.tossForce(101),Offset.zero);
  });
  test('OpenPets mirrored state and finite clip', () {
    expect(mirrorDirectional(SpriteState.runningLeft),SpriteState.runningRight);
    expect(clips[SpriteState.jumping]!.frameAt(2000),4);
    expect(const SpriteLayout(2).sourceRect(SpriteState.idle,0,neutral:true).left,1152);
  });
  test('OpenPets anchor fits carrier and rejects invalid inputs', () {
    final r=calculateMotionBounds(geometry:const Size(96,96),anchor:const Offset(48,96),
      carrier:const Size(96,96),padding:0);
    expect(r,const Rect.fromLTWH(0,0,96,96));
    expect(()=>calculateMotionBounds(geometry:Size.zero,anchor:Offset.zero,
      carrier:const Size(96,96)),throwsArgumentError);
  });
}
