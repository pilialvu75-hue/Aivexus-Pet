import 'package:flutter_test/flutter_test.dart';
import 'package:aivexus_pet/pet_roles.dart';
void main(){
 test('roles are independent and unknown stored values are ignored',(){
 expect(decodeRoles(null),{PetRole.companion});
 expect(decodeRoles(['teacher','comedian','unknown']),{PetRole.teacher,PetRole.comedian});
 expect(decodeRoles([]),isEmpty);
 expect(roleLabel(PetRole.teacher,'it'),'Insegnante');
 });
}
