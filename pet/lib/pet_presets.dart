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
  PetPreset('wolf',["Lupo","Loup","Wolf","Lobo"],PhotoAvatar(Color(0xffffecd5),Color(0xff687384),Color(0xffa7c7a2),kind:AvatarKind.wolf)),
  PetPreset('cat',["Gatto","Chat","Cat","Gato"],PhotoAvatar(Color(0xffffecd5),Color(0xffdf9147),Color(0xffa7c7a2),kind:AvatarKind.cat)),
  PetPreset('dog',["Cane","Chien","Dog","Perro"],PhotoAvatar(Color(0xffffecd5),Color(0xffa87852),Color(0xffa7c7a2),kind:AvatarKind.dog)),
  PetPreset('spider',["Ragno","Araignée","Spider","Araña"],PhotoAvatar(Color(0xffffecd5),Color(0xff635267),Color(0xffa7c7a2),kind:AvatarKind.spider)),
  PetPreset('butterfly',["Farfalla","Papillon","Butterfly","Mariposa"],PhotoAvatar(Color(0xffffecd5),Color(0xffbd79e0),Color(0xffe89e62),kind:AvatarKind.butterfly)),
  PetPreset('snail',["Lumaca","Escargot","Snail","Caracol"],PhotoAvatar(Color(0xffffecd5),Color(0xff87b66b),Color(0xffb48a56),kind:AvatarKind.snail)),
  PetPreset('ants',["Formiche","Fourmis","Ants","Hormigas"],PhotoAvatar(Color(0xffffecd5),Color(0xff754c39),Color(0xffa7c7a2),kind:AvatarKind.ants)),
  PetPreset('crocodile',["Coccodrillo","Crocodile","Crocodile","Cocodrilo"],PhotoAvatar(Color(0xffffecd5),Color(0xff609751),Color(0xffa7c7a2),kind:AvatarKind.crocodile)),
  PetPreset('cockroach',["Blatta","Cafard","Cockroach","Cucaracha"],PhotoAvatar(Color(0xffffecd5),Color(0xff95603d),Color(0xffa7c7a2),kind:AvatarKind.cockroach)),
  PetPreset('dragon',["Draghetto","Petit dragon","Little dragon","Dragoncito"],PhotoAvatar(Color(0xffffecd5),Color(0xff55a99a),Color(0xffa7c7a2),kind:AvatarKind.dragon)),
  PetPreset('chameleon',["Camaleonte","Caméléon","Chameleon","Camaleón"],PhotoAvatar(Color(0xffffecd5),Color(0xff75a94e),Color(0xffa7c7a2),kind:AvatarKind.chameleon)),
  PetPreset('penguin',["Pinguino","Manchot","Penguin","Pingüino"],PhotoAvatar(Color(0xffffecd5),Color(0xff354552),Color(0xffe3a343),kind:AvatarKind.penguin)),
  PetPreset('squirrel',["Scoiattolo","Écureuil","Squirrel","Ardilla"],PhotoAvatar(Color(0xffffecd5),Color(0xffb66e3c),Color(0xffa7c7a2),kind:AvatarKind.squirrel)),
  PetPreset('hamster',["Criceto","Hamster","Hamster","Hámster"],PhotoAvatar(Color(0xffffecd5),Color(0xffd7ae77),Color(0xffa7c7a2),kind:AvatarKind.hamster)),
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
