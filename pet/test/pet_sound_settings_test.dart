import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:aivexus_pet/pet_sound_settings.dart';
void main(){
 TestWidgetsFlutterBinding.ensureInitialized();
 test('silent defaults and independent saved settings',()async{
  SharedPreferences.setMockInitialValues({});
  expect(await PetSoundSettings.loadMode(),DialogueMode.bubble);
  expect(await PetSoundSettings.loadEffects(),false);
  await PetSoundSettings.saveMode(DialogueMode.voice);
  await PetSoundSettings.saveEffects(false);
  expect((await PetSoundSettings.loadMode()).speaks,true);
  expect(await PetSoundSettings.loadEffects(),false);
  await PetSoundSettings.saveMode(DialogueMode.bubble);
  await PetSoundSettings.saveEffects(true);
  expect((await PetSoundSettings.loadMode()).speaks,false);
  expect(await PetSoundSettings.loadEffects(),true);
  expect(DialogueMode.both.showsBubble,true);
  expect(DialogueMode.both.speaks,true);
  expect(DialogueMode.parse('unknown'),DialogueMode.bubble);
 });
}
