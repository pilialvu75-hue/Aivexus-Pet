import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum DialogueMode { bubble, voice, both;
 bool get showsBubble=>this!=voice;
 bool get speaks=>this!=bubble;
 static DialogueMode parse(String? value)=>values.firstWhere((m)=>m.name==value,orElse:()=>bubble);
}
String dialogueLabel(DialogueMode mode,String lang){
 const labels=[['Fumetto','Bulle','Speech bubble','Bocadillo'],['Parlato','Voix','Voice','Voz'],['Fumetto e parlato','Bulle et voix','Bubble and voice','Bocadillo y voz']];
 final i=['it','fr','en','es'].indexOf(lang);
 return labels[mode.index][i<0?2:i];
}
String effectsLabel(String lang){
 const labels=['Effetti sonori','Effets sonores','Sound effects','Efectos de sonido'];
 final i=['it','fr','en','es'].indexOf(lang);
 return labels[i<0?2:i];
}
class PetSoundSettings {
 static const modeKey='pet.dialogue.mode';
 static const effectsKey='pet.sound.effects';
 static Future<DialogueMode> loadMode() async =>DialogueMode.parse((await SharedPreferences.getInstance()).getString(modeKey));
 static Future<void> syncNativeMode(DialogueMode mode) async {
  if(Platform.isAndroid){try{await const MethodChannel('aivexus/pet').invokeMethod<bool>('dialogue',{'mode':mode.name});}on PlatformException{ /* Local preference remains saved. */ }on MissingPluginException{ /* Unsupported host. */ }}
  else if(Platform.isWindows){try{final root=Platform.environment['LOCALAPPDATA'];if(root==null)return;final dir=Directory('$root\\AIVEXUS Pet');await dir.create(recursive:true);await File('${dir.path}\\dialogue.txt').writeAsString(mode.name,flush:true);}on FileSystemException{ /* Local preference remains saved. */ }}
 }
 static Future<void> saveMode(DialogueMode mode) async {await (await SharedPreferences.getInstance()).setString(modeKey,mode.name);await syncNativeMode(mode);}
 static Future<bool> loadEffects() async =>(await SharedPreferences.getInstance()).getBool(effectsKey)??false;
 static Future<void> saveEffects(bool value) async {await (await SharedPreferences.getInstance()).setBool(effectsKey,value);}
}
class SpeechBubble extends StatelessWidget{
 const SpeechBubble({super.key,required this.message});
 final String message;
 @override Widget build(BuildContext context)=>Column(children:[
  CustomPaint(size:const Size(20,10),painter:_BubbleTail(Theme.of(context).colorScheme.surfaceContainerHighest)),
  Container(width:double.infinity,padding:const EdgeInsets.all(16),decoration:BoxDecoration(
   color:Theme.of(context).colorScheme.surfaceContainerHighest,borderRadius:BorderRadius.circular(20)),
   child:Text(message)),
 ]);
}
class _BubbleTail extends CustomPainter{
 _BubbleTail(this.color);
 final Color color;
 @override void paint(Canvas canvas,Size size)=>canvas.drawPath(Path()..moveTo(0,size.height)..lineTo(size.width/2,0)..lineTo(size.width,size.height)..close(),Paint()..color=color);
 @override bool shouldRepaint(covariant _BubbleTail oldDelegate)=>oldDelegate.color!=color;
}
