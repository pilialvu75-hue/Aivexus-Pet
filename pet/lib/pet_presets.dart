import 'package:flutter/material.dart';
import 'photo_avatar.dart';
import 'pet_motion.dart';

/// Original procedural character presets; roles are independent of appearance.
class PetPreset {
  const PetPreset(this.id,this.names,this.avatar);
  final String id;
  final List<String> names;
  final PhotoAvatar avatar;
  String name(String language) {
    final i=['it','fr','en','es'].indexOf(language);
    return names[i<0?2:i];
  }
}
const petPresets=[
  PetPreset('fox',['Volpe delle fiabe','Renard des contes','Fairytale fox','Zorro de cuento'],
    PhotoAvatar(Color(0xffffecd5),Color(0xffcf682e),Color(0xffb94c29),kind:AvatarKind.fox)),
  PetPreset('scientist',['Scienziato','Scientifique','Scientist','Científico'],
    PhotoAvatar(Color(0xffedc4a0),Color(0xffdedede),Color(0xff785c43),faceWidth:18,eyeSpacing:10,hairLength:1,kind:AvatarKind.scientist)),
  PetPreset('explorer',['Esploratrice','Exploratrice','Explorer','Exploradora'],
    PhotoAvatar(Color(0xffbc8b66),Color(0xff503125),Color(0xff54785b),faceWidth:15,eyeSpacing:8,hairLength:2)),
  PetPreset('teacher',['Insegnante','Professeur','Teacher','Docente'],
    PhotoAvatar(Color(0xff946145),Color(0xff292329),Color(0xff536c9c),faceWidth:17,eyeSpacing:10,hairLength:0)),
];
class PresetPicker extends StatelessWidget {
  const PresetPicker({super.key,required this.style});
  final AvatarStyle style;
  @override Widget build(BuildContext context) {
    final lang=Localizations.localeOf(context).languageCode;
    final title=switch(lang){'it'=>'Personaggi predefiniti','fr'=>'Personnages prédéfinis','es'=>'Personajes predefinidos',_=>'Preset characters'};
    return Scaffold(appBar:AppBar(title:Text(title)),body:ListView(
      padding:const EdgeInsets.all(12),
      children:[for(final preset in petPresets) Card(child:ListTile(
        leading:CustomPaint(size:const Size(56,56),painter:AvatarPainter(preset.avatar,style,700,PetAction.walk)),
        title:Text(preset.name(lang)),
        trailing:const Icon(Icons.chevron_right),
        onTap:()=>Navigator.pop(context,preset.avatar),
      ))],
    ));
  }
}
