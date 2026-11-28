import 'package:flutter/material.dart';
import 'photo_avatar.dart';
import 'pet_motion.dart';

/// Manual correction of approximate photo estimates; all data stays local.
class AvatarEditor extends StatefulWidget {
  const AvatarEditor({super.key,required this.initial,required this.style});
  final PhotoAvatar initial;
  final AvatarStyle style;
  @override State<AvatarEditor> createState()=>_AvatarEditorState();
}
class _AvatarEditorState extends State<AvatarEditor> {
  late PhotoAvatar a=widget.initial;
  void adjust({int? width,int? spacing,int? length,Color? skin,Color? hair,Color? outfit,bool clearPortrait=false}) {
    setState(()=>a=PhotoAvatar(skin??a.skin,hair??a.hair,outfit??a.outfit,
      faceWidth:width??a.faceWidth,eyeSpacing:spacing??a.eyeSpacing,hairLength:length??a.hairLength,kind:a.kind,portrait:clearPortrait?const []:a.portrait));
  }
  String label(String key) {
    final lang=Localizations.localeOf(context).languageCode;
    const labels={
      'title':['Personalizza personaggio','Personnaliser le personnage','Customize avatar','Personalizar personaje'],
      'face':['Larghezza viso','Largeur du visage','Face width','Anchura facial'],
      'eyes':['Distanza occhi','Écart des yeux','Eye spacing','Distancia entre ojos'],
      'hair':['Lunghezza capelli','Longueur des cheveux','Hair length','Longitud del cabello'],
      'skin':['Carnagione','Teint','Skin','Piel'],
      'hairColor':['Colore capelli','Couleur des cheveux','Hair color','Color del cabello'],
      'outfit':['Abbigliamento','Vêtements','Outfit','Ropa'],
      'save':['Salva','Enregistrer','Save','Guardar'],
      'removePortrait':['Rimuovi i dettagli fotografici','Supprimer les détails photographiques','Remove photographic details','Eliminar detalles fotográficos'],
      'preview':['Anteprima del personaggio','Aperçu du personnage','Character preview','Vista previa del personaje'],
    };
    final i=['it','fr','en','es'].indexOf(lang);
    return labels[key]![i<0?2:i];
  }
  Widget control(String key,int v,int min,int max,ValueChanged<int> change)=>Column(
    crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text('${label(key)}: $v'),
      Slider(value:v.toDouble(),min:min.toDouble(),max:max.toDouble(),divisions:max-min,onChanged:(n)=>change(n.round())),
    ]);
  Widget palette(String key,Color current,List<Color> colors,ValueChanged<Color> change)=>Column(
    crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(label(key)),const SizedBox(height:8),
      Wrap(spacing:8,runSpacing:8,children:[
        for(final color in {current,...colors}) ChoiceChip(
          label:Container(width:22,height:22,decoration:BoxDecoration(color:color,shape:BoxShape.circle)),
          selected:color==current,onSelected:(_)=>change(color)),
      ]),const SizedBox(height:12),
    ]);
  @override Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:Text(label('title'))),
    body:ListView(padding:const EdgeInsets.all(16),children:[
      Center(child:Text(label('preview'))),
      Center(child:CustomPaint(size:const Size(192,192),painter:AvatarPainter(a,widget.style,500,PetAction.walk))),
      if(a.portrait.isNotEmpty) OutlinedButton.icon(onPressed:()=>adjust(clearPortrait:true),icon:const Icon(Icons.hide_image),label:Text(label('removePortrait'))),
      control('face',a.faceWidth,13,20,(v)=>adjust(width:v)),
      control('eyes',a.eyeSpacing,7,12,(v)=>adjust(spacing:v)),
      control('hair',a.hairLength,0,2,(v)=>adjust(length:v)),
      palette('skin',a.skin,const [Color(0xfff5d0b1),Color(0xffdca582),Color(0xffae7751),Color(0xff78452c),Color(0xff4c3025)],(v)=>adjust(skin:v)),
      palette('hairColor',a.hair,const [Colors.black,Color(0xff523526),Color(0xffa45a39),Color(0xffd6b96e),Colors.grey,Colors.white],(v)=>adjust(hair:v)),
      palette('outfit',a.outfit,const [Colors.blue,Colors.green,Colors.red,Colors.purple,Colors.black,Colors.white],(v)=>adjust(outfit:v)),
      FilledButton(onPressed:()=>Navigator.pop(context,a),child:Text(label('save'))),
    ]),
  );
}
