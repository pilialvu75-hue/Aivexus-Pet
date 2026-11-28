import 'package:flutter_test/flutter_test.dart';
import 'package:aivexus_pet/pet_roles.dart';
void main(){
 test('roles are independent and unknown stored values are ignored',(){
 expect(decodeRoles(null),{PetRole.companion});
 expect(decodeRoles(['teacher','comedian','unknown']),{PetRole.teacher,PetRole.comedian});
 expect(decodeRoles([]),isEmpty);
 expect(decodeRoles(['fantasy','teacher']),{PetRole.fantasy,PetRole.teacher});
 for(final lang in ['it','fr','en','es']){expect(roleLabel(PetRole.fantasy,lang),isNotEmpty);}
 expect(roleLabel(PetRole.teacher,'it'),'Insegnante');
 });
}
