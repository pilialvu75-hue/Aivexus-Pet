import 'package:flutter_test/flutter_test.dart';
import 'package:aivexus_pet/pet_presets.dart';
import 'package:aivexus_pet/photo_avatar.dart';
void main(){
 test('presets have distinct IDs and valid persistent rigs',(){
   expect(petPresets.map((p)=>p.id).toSet().length,petPresets.length);
   for(final p in petPresets){
     expect(PhotoAvatar.fromStorage(p.avatar.toStorage()),isNotNull);
     expect(p.names.length,4);
     expect(p.name('unknown'),p.name('en'));
   }
 });
}
