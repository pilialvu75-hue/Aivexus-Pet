import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:aivexus_pet/pet_motion.dart';

void main() {
  test('movement stays within screen bounds', () {
    final pet = PetMotion(random: Random(1));
    for (var i=0; i<2000; i++) {
      pet.tick(.04, 100);
      expect(pet.x, inInclusiveRange(0,100));
      expect(pet.y, greaterThanOrEqualTo(0));
    }
  });
  test('jump returns to ground', () {
    final pet = PetMotion();
    pet.jump();
    pet.tick(.04,100);
    expect(pet.y, greaterThan(0));
    for(var i=0;i<30;i++) {pet.tick(.04,100);}
    expect(pet.y,0);
  });
  test('pause freezes movement', () {
    final pet=PetMotion()..paused=true;
    pet.tick(.1,100);
    expect(pet.x,0);
  });
}
