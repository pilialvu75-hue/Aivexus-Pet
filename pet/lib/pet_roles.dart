import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum PetRole { companion, presenter, teacher, comedian, motivation, fantasy }

String roleLabel(PetRole role,String lang){
 final labels=const [
 ['Compagno','Compagnon','Companion','Compañero'],
 ['Presentatore','Présentateur','Presenter','Presentador'],
 ['Insegnante','Professeur','Teacher','Profesor'],
 ['Comico','Comique','Comedian','Cómico'],
 ['Motivatore','Motivateur','Motivator','Motivador'],
 ['Fantasy','Fantaisie','Fantasy','Fantasía']
 ];
 final i=['it','fr','en','es'].indexOf(lang);
 return labels[role.index][i<0?2:i];
}

Set<PetRole> decodeRoles(List<String>? values){
 if(values==null)return {PetRole.companion};
 return PetRole.values.where((r)=>values.contains(r.name)).toSet();
}

class PetRolesPage extends StatefulWidget {
 const PetRolesPage({super.key});
 @override State<PetRolesPage> createState()=>_PetRolesPageState();
}
class _PetRolesPageState extends State<PetRolesPage>{
 Set<PetRole>? roles;
 @override void initState(){super.initState();load();}
 Future<void> load() async {
  final p=await SharedPreferences.getInstance();
  if(mounted)setState(()=>roles=decodeRoles(p.getStringList('pet.roles')));
 }
 @override Widget build(BuildContext context){
  final lang=Localizations.localeOf(context).languageCode;
  final title=switch(lang){'it'=>'Ruoli del personaggio','fr'=>'Rôles du personnage','es'=>'Funciones del personaje',_=>'Character roles'};
  final note=switch(lang){'it'=>'Preferenze salvate. Le attività interattive saranno aggiunte progressivamente.','fr'=>'Préférences enregistrées. Les activités interactives seront ajoutées progressivement.','es'=>'Preferencias guardadas. Las actividades interactivas se añadirán progresivamente.',_=>'Saved preferences. Interactive activities will be added progressively.'};
  return Scaffold(appBar:AppBar(title:Text(title)),body:roles==null?const Center(child:CircularProgressIndicator()):ListView(children:[
   Padding(padding:const EdgeInsets.all(16),child:Text(note)),
   for(final role in PetRole.values) CheckboxListTile(title:Text(roleLabel(role,lang)),value:roles!.contains(role),onChanged:(v){setState((){if(v==true){roles!.add(role);}else{roles!.remove(role);}});}),
   Padding(padding:const EdgeInsets.all(16),child:FilledButton(onPressed:() async {
    final p=await SharedPreferences.getInstance();
    await p.setStringList('pet.roles',roles!.map((r)=>r.name).toList());
    if(context.mounted)Navigator.pop(context);
   },child:Text(MaterialLocalizations.of(context).okButtonLabel))),
  ]));
 }
}
