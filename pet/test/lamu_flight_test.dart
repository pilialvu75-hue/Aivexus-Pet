import 'package:aivexus_pet/sprite_preset_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the short lightning effect stays inside the sprite window', () {
    expect(lamuSparkTicks * 40, 480);
    expect(lamuSparkBolts, hasLength(2));
    for (final ray in lamuSparkBolts) {
      expect(ray, hasLength(8));
      expect(ray.every((coordinate) => coordinate>=4 && coordinate<=92), isTrue);
    }
  });

  test('Lamù flight starts at release height, cruises and lands on both platforms', () {
    expect(lamuFlightTrack, hasLength(113));
    expect(lamuFlightTrack.first, [0, 1000, 4]);
    expect(lamuFlightTrack.last, [0, 0, 13]);
    expect(lamuFlightTrack[18][0], 1000);
    expect(lamuFlightTrack[90][0], 1000);
    expect(lamuFlightTrack.sublist(18, 90).map((row) => row[2]).toSet(), hasLength(6));
    for (final (floor, released) in [(500, 500), (500, 340), (500, 30), (0, 0)]) {
      final cruise = floor < 160 ? floor : 160;
      final releaseHeight = floor - released;
      final y = lamuFlightTrack.map((frame) => floor - (cruise * frame[0] + releaseHeight * frame[1]) ~/ 1000).toList();
      expect(y.first, released);
      expect(y.last, floor);
      expect(y.every((v) => v>=0 && v<=floor), isTrue);
      if (floor>0) expect(y[18], lessThan(floor));
    }
  });
}
