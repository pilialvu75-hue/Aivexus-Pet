import 'dart:math';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'pet_roles.dart';
import 'pet_sound_settings.dart';
import 'photo_avatar.dart';
import 'pet_motion.dart';

enum MathOperation { add, subtract, multiply, divide;
 String get symbol=>switch(this){add=>'+',subtract=>'−',multiply=>'×',divide=>'÷'};
}

class MathQuestion {
 const MathQuestion(this.a,this.b,{this.operation=MathOperation.add});
 final int a,b;
 final MathOperation operation;
 int get answer=>switch(operation){MathOperation.add=>a+b,MathOperation.subtract=>a-b,MathOperation.multiply=>a*b,MathOperation.divide=>a~/b};
 String get expression=>'$a ${operation.symbol} $b';
 List<int> options(Random random)=>[answer==0?1:answer-1,answer,answer+2]..shuffle(random);
 static MathQuestion next(Random random,{MathOperation operation=MathOperation.add}){
  final a=1+random.nextInt(20),b=1+random.nextInt(20);
  return switch(operation){
   MathOperation.add=>MathQuestion(a,b),
   MathOperation.subtract=>MathQuestion(max(a,b),min(a,b),operation:operation),
   MathOperation.multiply=>MathQuestion(1+random.nextInt(10),1+random.nextInt(10),operation:operation),
   MathOperation.divide=>MathQuestion(a*b,b,operation:operation),
  };
 }
}

class PetActivities extends StatefulWidget {
 const PetActivities({super.key,this.avatar,this.style=AvatarStyle.chibi});
 final PhotoAvatar? avatar;
 final AvatarStyle style;
 @override State<PetActivities> createState()=>_PetActivitiesState();
}
class _PetActivitiesState extends State<PetActivities> with SingleTickerProviderStateMixin {
 late final AnimationController mouth=AnimationController(vsync:this,duration:const Duration(milliseconds:1200));
 void setSpeaking(bool value){
  if(!mounted)return;
  if(value){mouth.repeat();}else{mouth.stop();mouth.reset();}
  setState(()=>speaking=value);
 }
 final random=Random();
 final tts=FlutterTts();
 DialogueMode mode=DialogueMode.bubble;
 bool voiceUnavailable=false;
 bool speaking=false;
 bool voiceBusy=false;
 Future<void> speak(String text) async {
  if(!mode.speaks||voiceBusy||text.isEmpty)return;
  setState((){voiceBusy=true;voiceUnavailable=false;});
  try {
   final lang=Localizations.localeOf(context).languageCode;
   final locale=const {'it':'it-IT','fr':'fr-FR','en':'en-US','es':'es-ES'}[lang]??'en-US';
   await tts.setLanguage(locale);
   await tts.setSpeechRate(.45);
   await tts.awaitSpeakCompletion(true);
   if(!mounted)return;
   setSpeaking(true);
   final result=await tts.speak(text);
   if(result==0)throw StateError('Speech unavailable');
  } catch (_) {
   if(mounted)setState(()=>voiceUnavailable=true);
   if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(tr(['Voce non disponibile','Voix indisponible','Voice unavailable','Voz no disponible']))));
  } finally {if(mounted){setSpeaking(false);setState(()=>voiceBusy=false);}}
 }
 @override void dispose(){mouth.dispose();tts.stop();super.dispose();}
 MathOperation operation=MathOperation.add;
 late MathQuestion question=MathQuestion.next(random,operation:operation);
 late List<int> options=question.options(random);
 Set<PetRole>? roles;
 PetRole? active;
 String message='';
 int attempts=0,correct=0;
 int? selected;
 @override void initState(){super.initState();load();}
 Future<void> load() async {
  final p=await SharedPreferences.getInstance();
  if(mounted)setState((){roles=decodeRoles(p.getStringList('pet.roles'));mode=DialogueMode.parse(p.getString(PetSoundSettings.modeKey));});
 }
 String tr(List<String> strings){
  final i=['it','fr','en','es'].indexOf(Localizations.localeOf(context).languageCode);
  return strings[i<0?2:i];
 }
 String speech(PetRole role)=>switch(role){
  PetRole.companion=>tr(['Ciao! Ti faccio compagnia.','Salut ! Je te tiens compagnie.','Hi! I will keep you company.','¡Hola! Te haré compañía.']),
  PetRole.presenter=>tr(['Benvenuto in AIVEXUS Pet! Scegli un personaggio, importa una foto e personalizza il tuo compagno. Avvia la sovrapposizione per vederlo sullo schermo.','Bienvenue dans AIVEXUS Pet ! Choisis un personnage, importe une photo et personnalise ton compagnon. Lance la superposition pour le voir à l’écran.','Welcome to AIVEXUS Pet! Choose a character, import a photo and customize your companion. Start the overlay to see it on your screen.','¡Bienvenido a AIVEXUS Pet! Elige un personaje, importa una foto y personaliza tu compañero. Inicia la superposición para verlo en pantalla.']),
  PetRole.comedian=>tr(['Perché il computer aveva freddo? Aveva lasciato aperte tutte le finestre!','Pourquoi l’ordinateur avait-il froid ? Toutes ses fenêtres étaient ouvertes !','Why was the computer cold? It left all its windows open!','¿Por qué tenía frío el ordenador? ¡Dejó todas las ventanas abiertas!']),
  PetRole.motivation=>tr(['Anche un piccolo progresso conta. Scegli un obiettivo raggiungibile per oggi.','Même un petit progrès compte. Choisis un objectif réalisable aujourd’hui.','Even small progress counts. Choose an achievable goal for today.','Cada pequeño avance cuenta. Elige un objetivo alcanzable para hoy.']),
  PetRole.teacher=>'',
 };
 Future<void> changeMode(DialogueMode value) async {
  if(voiceBusy)return;
  setState((){mode=value;voiceUnavailable=false;});
  await PetSoundSettings.saveMode(value);
 }
 void start(PetRole role){setState((){active=role;message=speech(role);selected=null;question=MathQuestion.next(random,operation:operation);options=question.options(random);voiceUnavailable=false;});if(mode.speaks){speak(role==PetRole.teacher?'\u0024{question.expression} ?':message);}}
 void answer(int value){if(selected!=null)return;setState((){selected=value;attempts++;if(value==question.answer)correct++;});}
 @override Widget build(BuildContext context){
  final lang=Localizations.localeOf(context).languageCode;
  final a=question.answer;
  return Scaffold(appBar:AppBar(title:Text(tr(['Attività','Activités','Activities','Actividades']))),body:roles==null?const Center(child:CircularProgressIndicator()):ListView(padding:const EdgeInsets.all(16),children:[
   if(roles!.isEmpty) Text(tr(['Attiva un ruolo nelle impostazioni.','Active un rôle dans les réglages.','Enable a role in settings.','Activa una función en ajustes.'])),
   Wrap(spacing:8,runSpacing:8,children:[for(final value in DialogueMode.values) ChoiceChip(label:Text(dialogueLabel(value,lang)),selected:mode==value,onSelected:voiceBusy?null:(_)=>changeMode(value))]),
   const SizedBox(height:12),
   Wrap(spacing:8,runSpacing:8,children:[for(final role in roles!) ChoiceChip(label:Text(roleLabel(role,lang)),selected:active==role,onSelected:voiceBusy?null:(_)=>start(role))]),
   const SizedBox(height:20),
   if(widget.avatar!=null) Center(child:AnimatedBuilder(animation:mouth,builder:(_,__)=>CustomPaint(size:const Size(144,144),painter:AvatarPainter(widget.avatar!,widget.style,mouth.value*1200,PetAction.walk,speaking:speaking)))),
   if(speaking && active==PetRole.teacher) TextButton(onPressed:()=>tts.stop(),child:Text(tr(['Ferma','Arrêter','Stop','Detener']))),
   if(active!=null&&active!=PetRole.teacher)...[
    if(mode.showsBubble||voiceUnavailable) SpeechBubble(message:message),
    if(mode.speaks) IconButton(tooltip:tr(['Ascolta','Écouter','Listen','Escuchar']),onPressed:voiceBusy?null:()=>speak(message),icon:const Icon(Icons.volume_up)),
    if(speaking)TextButton(onPressed:()=>tts.stop(),child:Text(tr(['Ferma','Arrêter','Stop','Detener']))),
   ],
   if(active==PetRole.teacher)...[
    Wrap(spacing:8,children:[for(final op in MathOperation.values) ChoiceChip(label:Text(op.symbol),selected:op==operation,onSelected:voiceBusy?null:(_)=>setState((){operation=op;question=MathQuestion.next(random,operation:op);options=question.options(random);selected=null;}))]),
    if(mode.showsBubble||voiceUnavailable) SpeechBubble(message:'${question.expression} = ?'),
    if(!mode.showsBubble&&!voiceUnavailable) Text('${question.expression} = ?',style:Theme.of(context).textTheme.headlineMedium),
    if(mode.speaks) IconButton(tooltip:tr(['Ascolta','Écouter','Listen','Escuchar']),onPressed:voiceBusy?null:()=>speak('${question.expression} ?'),icon:const Icon(Icons.volume_up)),
    for(final n in options) OutlinedButton(onPressed:selected==null?()=>answer(n):null,child:Text('$n')),
    if(selected!=null)...[
      Text(selected==a?tr(['Bravo!','Bravo !','Correct!','¡Bien!']):tr(['Risposta corretta: $a','Bonne réponse : $a','Correct answer: $a','Respuesta correcta: $a'])),
      FilledButton(onPressed:voiceBusy?null:()=>setState((){question=MathQuestion.next(random,operation:operation);options=question.options(random);selected=null;}),child:Text(tr(['Prossima','Suivante','Next','Siguiente']))),
    ],
    Text('$correct / $attempts'),
   ]
  ]));
 }
}
