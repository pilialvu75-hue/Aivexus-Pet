import 'package:aivexus_pet/sprite_preset_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Zoro puts on the bandana, draws three blades and the crown falls afterwards', () {
    expect(zoroTreeTrack,hasLength(40));
    expect(zoroTreeTrack.first,zoroTreeTrack.last);
    Iterable<int> colors(List<int> row,int start,int end) sync* {
      for(var i=start;i<end;i+=6) { yield row[i+5]; }
    }
    List<int> props(int beat)=>zoroTreeTrack[beat];
    final bandana=props(9);
    expect(colors(bandana,4+bandana[3]*6,bandana.length),contains(0x1C1A24));
    final ready=props(19);
    expect(colors(ready,4+ready[3]*6,ready.length).where((rgb)=>rgb==0xEBF0F7),hasLength(3));
    expect(props(23)[0],greaterThan(props(21)[0]));
    final standing=props(24);
    final falling=props(30);
    expect(standing.sublist(4,4+standing[3]*6),isNot(falling.sublist(4,4+falling[3]*6)));
    expect(props(33)[0],props(25)[0]); // Zoro stays put while the tree falls.
    expect(zoroTreeTrack.every((r)=>(r.length-4)%6==0&&4+r[3]*6<=r.length),isTrue);
  });
}
