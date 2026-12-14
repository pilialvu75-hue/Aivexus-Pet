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
  PetPreset('elfWoman',["Elfa","Elfe","Elf woman","Elfa"],PhotoAvatar(Color(0xffffecd5),Color(0xffa8c88c),Color(0xff4f875b),kind:AvatarKind.elfWoman)),
  PetPreset('elfMan',["Elfo","Elfe homme","Elf man","Elfo"],PhotoAvatar(Color(0xffffecd5),Color(0xffb7c9a1),Color(0xff3e785e),kind:AvatarKind.elfMan)),
  PetPreset('fantasyWoman',["Maga","Magicienne","Sorceress","Maga"],PhotoAvatar(Color(0xffffecd5),Color(0xff9769b7),Color(0xff7952ac),kind:AvatarKind.fantasyWoman)),
  PetPreset('fantasyMan',["Mago","Magicien","Wizard","Mago"],PhotoAvatar(Color(0xffffecd5),Color(0xff7d83b6),Color(0xff445a87),kind:AvatarKind.fantasyMan)),
  PetPreset('fantasyDog',["Cane magico","Chien magique","Magic dog","Perro mágico"],PhotoAvatar(Color(0xffffecd5),Color(0xffa87955),Color(0xffd6b466),kind:AvatarKind.fantasyDog)),
  PetPreset('fantasyCat',["Gatto magico","Chat magique","Magic cat","Gato mágico"],PhotoAvatar(Color(0xffffecd5),Color(0xffa7a5d6),Color(0xffb57edc),kind:AvatarKind.fantasyCat)),
  PetPreset('fantasyRabbit',["Coniglio magico","Lapin magique","Magic rabbit","Conejo mágico"],PhotoAvatar(Color(0xffffecd5),Color(0xffe6d5bd),Color(0xffb7a3dc),kind:AvatarKind.fantasyRabbit)),
  PetPreset('animeGirl',["Ragazza castana","Fille brune","Brown-haired girl","Chica castaña"],PhotoAvatar(Color(0xffffecd5),Color(0xff75472f),Color(0xff526c98),kind:AvatarKind.animeGirl)),
  PetPreset('animeWarrior',["Guerriero Chibi","Guerrier Chibi","Chibi warrior","Guerrero Chibi"],PhotoAvatar(Color(0xffffecd5),Color(0xff28232a),Color(0xffda802c),kind:AvatarKind.animeWarrior)),
  PetPreset('animeRival',["Rivale Chibi","Rival Chibi","Chibi rival","Rival Chibi"],PhotoAvatar(Color(0xffffecd5),Color(0xff363149),Color(0xff4969aa),kind:AvatarKind.animeRival)),
  PetPreset('animeIdol',["Idol Chibi","Idole Chibi","Chibi idol","Idol Chibi"],PhotoAvatar(Color(0xffffecd5),Color(0xffc078b8),Color(0xffe474a5),kind:AvatarKind.animeIdol)),
  PetPreset('animeDetective',["Detective Chibi","Détective Chibi","Chibi detective","Detective Chibi"],PhotoAvatar(Color(0xffffecd5),Color(0xff262831),Color(0xff353b4d),kind:AvatarKind.animeDetective)),
  PetPreset('animeSwordsman',["Spadaccino Chibi","Épéiste Chibi","Chibi swordsman","Espadachín Chibi"],PhotoAvatar(Color(0xffffecd5),Color(0xff8a9eae),Color(0xff3c746e),kind:AvatarKind.animeSwordsman)),
  PetPreset('wolf',["Lupo","Loup","Wolf","Lobo"],PhotoAvatar(Color(0xffffecd5),Color(0xff687384),Color(0xffa7c7a2),kind:AvatarKind.wolf)),
  PetPreset('lamu',['Lamù','Lamù','Lamù','Lamù'],PhotoAvatar(Color(0xffffecd5),Color(0xff45a8a3),Color(0xffcfa60c),kind:AvatarKind.lamu)),
  PetPreset('ataru',['Ataru','Ataru','Ataru','Ataru'],PhotoAvatar(Color(0xffffecd5),Color(0xff795142),Color(0xffeeeee8),kind:AvatarKind.ataru)),
  PetPreset('miku',['Miku','Miku','Miku','Miku'],PhotoAvatar(Color(0xffffecd5),Color(0xff27afa7),Color(0xff36414d),kind:AvatarKind.miku)),
  PetPreset('luffy',['Luffy (One Piece)','Luffy (One Piece)','Luffy (One Piece)','Luffy (One Piece)'],PhotoAvatar(Color(0xffffecd5),Color(0xff251d26),Color(0xffcf402d),kind:AvatarKind.luffy)),
  PetPreset('chopper',['Tony Tony Chopper','Tony Tony Chopper','Tony Tony Chopper','Tony Tony Chopper'],PhotoAvatar(Color(0xfff7c88c),Color(0xff714831),Color(0xffe85f7a),kind:AvatarKind.chopper)),
  PetPreset('zoro',['Roronoa Zoro','Roronoa Zoro','Roronoa Zoro','Roronoa Zoro'],PhotoAvatar(Color(0xfff8c892),Color(0xff76a15b),Color(0xff292d25),kind:AvatarKind.zoro)),
  PetPreset('ranma',['Ranma Saotome','Ranma Saotome','Ranma Saotome','Ranma Saotome'],PhotoAvatar(Color(0xffffd7a5),Color(0xff37354f),Color(0xffbe374b),kind:AvatarKind.ranma)),
  PetPreset('gorjuss',['Gorjuss','Gorjuss','Gorjuss','Gorjuss'],PhotoAvatar(Color(0xffefc9ae),Color(0xff28202e),Color(0xff813f65),kind:AvatarKind.gorjuss)),
  PetPreset('akane',['Akane Tendo','Akane Tendô','Akane Tendo','Akane Tendo'],PhotoAvatar(Color(0xffffd7a5),Color(0xff243f63),Color(0xff416793),kind:AvatarKind.akane)),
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
