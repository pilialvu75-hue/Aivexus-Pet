import 'package:aivexus_pet/pet_presets.dart';
import 'package:aivexus_pet/sprite_preset_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('two cameos follow the bucket and Shampoo without new roster IDs', () {
    expect(ranmaAmbientOrder, [0, 1, 2, 3]);
    expect(petPresets.any((p) => ['genma', 'happosai'].any(p.id.toLowerCase().contains)), isFalse);
    expect(spritePresetSourceSizes.skip(17).take(2), [64, 64]);
    expect(spritePresetFrames[17], hasLength(22));
    expect(spritePresetFrames[18], hasLength(22));
    expect(spritePresetFrames[17].toSet().length, greaterThan(5));
    expect(spritePresetFrames[18].toSet().length, greaterThan(5));
  });

  test('Genma sleeps on Ranma and raises a sign before both leave the stage', () {
    expect(genmaPillowTrack, hasLength(54));
    expect(genmaPillowTrack.first.sublist(0, 10), [0,0,0,96,0,0,-1,0,0,1]);
    expect(genmaPillowTrack.last.sublist(0, 10), genmaPillowTrack.first);
    expect(genmaPillowTrack[26][8], isIn([3,4]));
    expect(genmaPillowTrack[26][2], 1); // Ranma changes to his eyes-closed pose.
    expect(genmaPillowTrack[26][0], greaterThan(0));
    expect(genmaPillowTrack[26][6], lessThan(58)); // Genma has moved close enough to lean.
    expect(genmaPillowTrack[34][8], 6);
    expect(genmaPillowTrack[34].length, greaterThan(50)); // The visible ZZZ sign.
  });

  test('Happosai disappears behind the sock diversion and is later seen sipping tea', () {
    expect(happosaiTeaTrack, hasLength(59));
    expect(happosaiTeaTrack[18][6], greaterThanOrEqualTo(0));
    expect(happosaiTeaTrack[18].length, greaterThan(10)); // Colored socks.
    expect(happosaiTeaTrack[25][6], -1);
    expect(happosaiTeaTrack[25].length, greaterThan(10)); // Empty sack remains.
    expect(happosaiTeaTrack[43][6], 22);
    expect(happosaiTeaTrack[43][8], isIn([5,6,7]));
    expect(happosaiTeaTrack[43].length, greaterThan(10)); // Tea and steam.
    expect(happosaiTeaTrack.last, happosaiTeaTrack.first);
  });

  test('every cameo pose, prop and coordinate fits the common stage', () {
    for (final rows in [genmaPillowTrack, happosaiTeaTrack]) {
      for (final r in rows) {
        expect((r.length - 10) % 5, 0);
        expect(r[0], inInclusiveRange(0, 96));
        expect(r[3], inInclusiveRange(0, 96));
        expect(r[6], inInclusiveRange(-1, 96));
        for (final i in [2, 5, 8]) {
          expect(r[i], inInclusiveRange(0, 21));
        }
        for (var i = 10; i < r.length; i += 5) {
          expect(r[i], greaterThanOrEqualTo(0));
          expect(r[i]+r[i+2], lessThanOrEqualTo(192));
          expect(r[i+1], greaterThanOrEqualTo(0));
          expect(r[i+1]+r[i+3], lessThanOrEqualTo(96));
        }
      }
    }
  });
}
