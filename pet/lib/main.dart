import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:file_picker/file_picker.dart';
import 'pet_motion.dart';
import 'reused_motion.dart';
import 'reused_layout.dart';
import 'photo_avatar.dart';
import 'avatar_editor.dart';
import 'portrait_crop.dart';
import 'pet_export.dart';
import 'pet_presets.dart';
import 'pet_roles.dart';
import 'pet_activities.dart';
import 'pet_sound_settings.dart';
import 'package:aivexus_original_diagnostics/aivexus_original_diagnostics.dart';
import 'pet_updater.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:aivexus_original_updater/aivexus_original_updater.dart';
import 'package:package_info_plus/package_info_plus.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {await DiagnosticSession.instance.start();} catch (_) { /* Local companion remains available. */ }
  runApp(const PetApp());
}

class PetApp extends StatelessWidget {
  const PetApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'AIVEXUS Pet',
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    supportedLocales: const [Locale('it'),Locale('fr'),Locale('en'),Locale('es')],
    theme: ThemeData.light(), darkTheme: ThemeData.dark(),
    home: const PetHome(),
  );
}
class PetHome extends StatefulWidget {
  const PetHome({super.key});
  @override
  State<PetHome> createState() => _PetHomeState();
}
class _PetHomeState extends State<PetHome> with WidgetsBindingObserver {
  final motion = PetMotion();
  PetUpdater? updater;
  String installedVersion='';
  void record(DiagnosticComponent component,DiagnosticEvent event){
    AivexusDiagnostics.instance.record(component,event);
  }
  bool updateNoticeShown=false;
  void updateChanged(){
    final s=updater?.manager.state.value;
    if(!mounted||s==null||!s.hasUpdate||s.usedCachedManifest||updateNoticeShown)return;
    updateNoticeShown=true;
    WidgetsBinding.instance.addPostFrameCallback((_){
      if(!mounted)return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Update available: ${s.latestManifest?.version ?? ""}'),action:SnackBarAction(label:'Update',onPressed:()=>updater?.open(context))));
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }
  Future<void> initUpdater() async {
    try {
      final info=await PackageInfo.fromPlatform();
      if(mounted)setState(()=>installedVersion=info.version);
      final value=await PetUpdater.initialize();
      if(!mounted){value?.dispose();return;}
      setState(()=>updater=value);
      value?.manager.state.addListener(updateChanged);
      updateChanged();
    } catch (_) { record(DiagnosticComponent.updater,DiagnosticEvent.failed); }
  }
  final track = MotionTrack();
  final drag = DragVelocity();
  final clock = Stopwatch()..start();
  bool dragging = false;
  double get now => clock.elapsedMicroseconds / 1000;
  double toss = 0;
  Timer? timer;
  bool foreground=true;
  @override
  void didChangeAppLifecycleState(AppLifecycleState state){
    foreground=state==AppLifecycleState.resumed;
    if(!foreground){dragging=false;toss=0;final player=previewAudio;if(player!=null)unawaited(player.stop().catchError((Object _){}));}
  }
  PhotoAvatar? photo;
  AvatarStyle style = AvatarStyle.chibi;
  bool sound = false;
  AudioPlayer? previewAudio;
  Future<void> playPreviewEffect() async {
    if(!sound)return;
    try {
      if(photo!=null){await SystemSound.play(SystemSoundType.click);return;}
      final player=previewAudio??=AudioPlayer();
      await player.stop();
      if(!mounted||!sound||!foreground)return;
      await player.play(AssetSource('audio/pet_bleat.wav'),volume:1);
    } catch (_) {
      record(DiagnosticComponent.runtime,DiagnosticEvent.failed);
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(exportLabel(['Audio non disponibile','Audio indisponible','Audio unavailable','Audio no disponible']))));
    }
  }
  Future<void> toggleEffects() async {
    setState(()=>sound=!sound);
    await PetSoundSettings.saveEffects(sound);
    await syncNativeEffects();
    if(!sound){await previewAudio?.stop();}else{await playPreviewEffect();}
  }
  Future<void> syncNativeEffects() async {
    try {
      if(Platform.isAndroid){
        await const MethodChannel('aivexus/pet').invokeMethod<bool>('effects',{'enabled':sound});
      }else if(Platform.isWindows){
        final root=Platform.environment['LOCALAPPDATA'];
        if(root==null)return;
        final dir=Directory('$root\\AIVEXUS Pet');
        await dir.create(recursive:true);
        await File('${dir.path}\\effects.txt').writeAsString(sound?'1':'0',flush:true);
      }
    } catch (_) {record(DiagnosticComponent.storage,DiagnosticEvent.failed);}
  }
  bool avatarReady = false;
  Future<void> restoreAvatar() async {
    try {
      final p=await SharedPreferences.getInstance();
      final colors=p.getStringList('pet.avatar.colors');
      final savedStyle=p.getString('pet.avatar.style');
      if(!mounted) return;
      setState(() {
        sound=p.getBool(PetSoundSettings.effectsKey)??false;
        photo=PhotoAvatar.fromStorage(colors);
        style=AvatarStyle.values.firstWhere((s)=>s.name==savedStyle,orElse:()=>AvatarStyle.chibi);
        avatarReady=true;
      });
      await syncWindowsAvatar();
      await syncNativeEffects();
      await PetSoundSettings.syncNativeMode(DialogueMode.parse(p.getString(PetSoundSettings.modeKey)));
      record(DiagnosticComponent.storage,DiagnosticEvent.completed);
    } catch (_) {record(DiagnosticComponent.storage,DiagnosticEvent.failed);if(mounted)setState(()=>avatarReady=true);}
  }
  Future<void> avatarWrites=Future<void>.value();
  Future<void> syncWindowsAvatar() {
    final next=avatarWrites.then((_)=>writeWindowsAvatar());
    avatarWrites=next.catchError((Object error){record(DiagnosticComponent.storage,DiagnosticEvent.failed);});
    return next;
  }
  Future<void> writeWindowsAvatar() async {
    if(!Platform.isWindows) return;
    final root=Platform.environment['LOCALAPPDATA'];
    if(root==null) return;
    final dir=Directory('$root\\AIVEXUS Pet');
    await dir.create(recursive:true);
    final f=File('${dir.path}\\avatar-rig.txt');
    final a=photo;
    if(a==null){if(await f.exists()) await f.delete();await File('${dir.path}\\sheep-style.txt').writeAsString(style.index.toString(),flush:true);return;}
    final tmp=File('${f.path}.tmp');
    await tmp.writeAsString('${a.skin.toARGB32()} ${a.hair.toARGB32()} ${a.outfit.toARGB32()} ${style.index} ${a.faceWidth} ${a.eyeSpacing} ${a.hairLength} ${a.kind.index} ${a.portrait.join(' ')}',flush:true);
    await tmp.rename(f.path);
  }
  Future<void> saveAvatar() async {
    final avatar=photo;
    final selected=style.name;
    try {
      final p=await SharedPreferences.getInstance();
      if(avatar==null) {await p.remove('pet.avatar.colors');}
      else {await p.setStringList('pet.avatar.colors',avatar.toStorage());}
      await p.setString('pet.avatar.style',selected);
      await syncWindowsAvatar();
    } catch (_) {if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Unable to save avatar')));}
  }
  Future<void> importPhoto() async {
    try {
      final picked = await FilePicker.platform.pickFiles(type: FileType.image);
      final path = picked?.files.single.path;
      if (path == null) return;
      final file=File(path);
      if(await file.length()>20*1024*1024) throw const FormatException('Image too large');
      final bytes=await file.readAsBytes();
      if(!mounted)return;
      final avatar=await Navigator.of(context).push<PhotoAvatar>(MaterialPageRoute(builder:(_)=>PortraitCropPage(bytes:bytes)));
      if(avatar==null||!mounted)return;
      final confirmed=await Navigator.of(context).push<PhotoAvatar>(MaterialPageRoute(builder:(_)=>AvatarEditor(initial:avatar,style:style)));
      if(confirmed==null||!mounted)return;
      setState(()=>photo=confirmed);await saveAvatar();record(DiagnosticComponent.runtime,DiagnosticEvent.completed);
    } catch (_) {
      record(DiagnosticComponent.runtime,DiagnosticEvent.failed);
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(exportLabel(['Impossibile aprire la foto. Prova JPG o PNG.','Impossible d’ouvrir la photo. Essayez JPG ou PNG.','Unable to open photo. Try JPG or PNG.','No se puede abrir la foto. Prueba JPG o PNG.']))));
    }
  }
  Future<void> choosePreset() async {
    final selected=await Navigator.of(context).push<PhotoAvatar>(MaterialPageRoute(
      builder:(_)=>PresetPicker(style:style)));
    if(selected!=null&&mounted){setState(()=>photo=selected);await saveAvatar();}
  }
  Future<void> editAvatar() async {
    final current=photo;
    if(current==null)return;
    final edited=await Navigator.of(context).push<PhotoAvatar>(MaterialPageRoute(
      builder:(_)=>AvatarEditor(initial:current,style:style)));
    if(edited!=null&&mounted){setState(()=>photo=edited);await saveAvatar();}
  }
  bool exporting=false;
  String exportLabel(List<String> labels){
    final i=['it','fr','en','es'].indexOf(Localizations.localeOf(context).languageCode);
    return labels[i<0?2:i];
  }
  Future<void> exportCharacter() async {
    if(exporting)return;
    final avatar=photo;
    final selectedStyle=style;
    final options=await showDialog<(int,bool)>(context:context,builder:(dialogContext){
      int pixels=512;
      bool transparent=true;
      return StatefulBuilder(builder:(context,change)=>AlertDialog(
        title:Text(exportLabel(['Esporta PNG','Exporter PNG','Export PNG','Exportar PNG'])),
        content:Column(mainAxisSize:MainAxisSize.min,children:[
          DropdownButton<int>(value:pixels,items:[for(final n in [512,1024,2048])DropdownMenuItem(value:n,child:Text('$n × $n'))],onChanged:(v){if(v!=null)change(()=>pixels=v);}),
          SwitchListTile(contentPadding:EdgeInsets.zero,title:Text(exportLabel(['Sfondo trasparente','Fond transparent','Transparent background','Fondo transparente'])),value:transparent,onChanged:(v)=>change(()=>transparent=v)),
        ]),
        actions:[TextButton(onPressed:()=>Navigator.pop(dialogContext),child:Text(MaterialLocalizations.of(context).cancelButtonLabel)),FilledButton(onPressed:()=>Navigator.pop(dialogContext,(pixels,transparent)),child:Text(exportLabel(['Esporta','Exporter','Export','Exportar'])))],
      ));
    });
    if(options==null||!mounted)return;
    setState(()=>exporting=true);
    try{
      final painter=avatar==null?SheepPainter(500,PetAction.walk,style:selectedStyle):AvatarPainter(avatar,selectedStyle,500,PetAction.walk);
      final bytes=await renderPetPng(painter,pixels:options.$1,transparent:options.$2);
      final path=await FilePicker.platform.saveFile(dialogTitle:exportLabel(['Salva personaggio','Enregistrer le personnage','Save character','Guardar personaje']),fileName:'AIVEXUS-Pet-${options.$1}.png',type:FileType.custom,allowedExtensions:['png'],bytes:bytes);
      if(path!=null&&mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(exportLabel(['PNG esportato','PNG exporté','PNG exported','PNG exportado']))));
    }catch(_){
      if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(exportLabel(['Esportazione non riuscita','Échec de l’exportation','Export failed','Error de exportación']))));
    }finally{if(mounted)setState(()=>exporting=false);}
  }
  double width = 0, phase = 0;
  static const sheepScenes=<int,List<String>>{0:["Riposo","Repos","Rest","Descanso"],1:["Danza e salto","Danse et saut","Dance and jump","Baile y salto"],2:["Staccionata","Clôture","Fence","Valla"],3:["Pascolo","Pâturage","Grazing","Pastoreo"],4:["Pozzanghera","Flaque","Puddle","Charco"],5:["Bere","Boire","Drink","Beber"],6:["Fiore","Fleur","Flower","Flor"],7:["Sorpresa","Surprise","Surprise","Sorpresa"],8:["Bagnetto","Bain","Bath","Baño"],9:["Capriola","Roulade","Roll","Voltereta"],10:["Guarda giù","Regarder en bas","Look down","Mirar abajo"],11:["Corsa","Course","Run","Carrera"],12:["Saltelli","Petits sauts","Bouncing","Saltitos"],13:["Inseguimento lupo","Poursuite du loup","Wolf chase","Persecución del lobo"],14:["Amicizia col lupo","Amitié avec le loup","Wolf friendship","Amistad con el lobo"],15:["Grattatina","Grattage","Scratch","Rascarse"],16:["Starnuto","Éternuement","Sneeze","Estornudo"],17:["Sbadiglio","Bâillement","Yawn","Bostezo"],18:["Sogno","Rêve","Dream","Sueño"],19:["Farfalla","Papillon","Butterfly","Mariposa"],23:["Pallina","Balle","Ball","Pelota"],24:["Nascondino","Cache-cache","Hide and seek","Escondite"],25:["Pulizia","Nettoyage","Wash","Limpieza"],26:["Affetto","Affection","Affection","Cariño"],27:["Festa","Fête","Celebration","Fiesta"],28:["Luna","Lune","Moon","Luna"]};
  Future<void> chooseSheepScene() async {
    final id=await showDialog<int>(context:context,builder:(ctx)=>SimpleDialog(title:Text(exportLabel(['Teatrini della pecora','Scènes du mouton','Sheep scenes','Escenas de la oveja'])),children:[for(final entry in sheepScenes.entries) SimpleDialogOption(onPressed:()=>Navigator.pop(ctx,entry.key),child:Text(exportLabel(entry.value)))]));
    if(id==null||!mounted||photo!=null)return;
    try{
      await overlay('start');
      if(!mounted)return;
      await const MethodChannel('aivexus/pet').invokeMethod<bool>('sheepScene',{'scene':id});
    }on PlatformException catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(e.message??e.code)));}
  }
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(initUpdater());
    unawaited(restoreAvatar());
    track.reset(Offset.zero, now);
    timer = Timer.periodic(const Duration(milliseconds: 40), (_) {
      if (!mounted || !foreground || motion.paused || dragging || ModalRoute.of(context)?.isCurrent==false) return;
      setState(() {
        motion.tick(.04, width);
        motion.x = (motion.x + toss).clamp(0.0,width).toDouble();
        toss *= .82;
        track.moveTo(Offset(motion.x,motion.y),now,40);
        phase = now;
      });
    });
  }
  @override
  void dispose() {WidgetsBinding.instance.removeObserver(this);timer?.cancel(); final player=previewAudio;if(player!=null)unawaited(player.dispose()); updater?.manager.state.removeListener(updateChanged); updater?.dispose(); super.dispose();}
  Future<void> overlay(String method) async {
    try {
      final ok = await const MethodChannel('aivexus/pet').invokeMethod<bool>(method, photo==null ? <String,Object>{'style':style.name} : <String,Object>{'skin':photo!.skin.toARGB32().toSigned(32),'hair':photo!.hair.toARGB32().toSigned(32),'outfit':photo!.outfit.toARGB32().toSigned(32),'style':style.name,'faceWidth':photo!.faceWidth,'eyeSpacing':photo!.eyeSpacing,'hairLength':photo!.hairLength,'kind':photo!.kind.index,'portrait':Int32List.fromList(photo!.portrait)});
      if (!mounted) return;
      if (ok == false) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(exportLabel(['Autorizza la visualizzazione sopra le app, torna qui e premi Mostra sullo schermo.','Autorisez la superposition, revenez et appuyez sur Afficher.','Allow display over other apps, return and press Show on screen.','Autoriza la superposición, vuelve y pulsa Mostrar en pantalla.']))));
    } on PlatformException catch (e) {
      record(DiagnosticComponent.runtime,DiagnosticEvent.failed);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message ?? e.code)));
    }
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const HiddenDiagnosticsEntry(child:Text('AIVEXUS Pet · beta')),actions:[IconButton(tooltip:'Activities',icon:const Icon(Icons.chat_bubble_outline),onPressed:()=>Navigator.of(context).push<void>(MaterialPageRoute(builder:(_)=>PetActivities(avatar:photo,style:style)))),IconButton(tooltip:'Roles',icon:const Icon(Icons.psychology),onPressed:()=>Navigator.of(context).push<void>(MaterialPageRoute(builder:(_)=>const PetRolesPage()))),if(updater!=null) ValueListenableBuilder<UpdateState>(valueListenable:updater!.manager.state,builder:(_,state,__)=>IconButton(tooltip:'Updates',icon:Icon(state.hasUpdate?Icons.system_update:Icons.update),onPressed:()=>updater!.open(context)))]),
    body: Column(children: [
      Expanded(child: LayoutBuilder(builder: (context, c) {
        width = max(0.0, c.maxWidth - 96);
        return Stack(clipBehavior: Clip.hardEdge, children: [
          Positioned(left: track.sample(now).dx.clamp(0.0,width).toDouble(), bottom: max(0.0,track.sample(now).dy) + 12,
            child: GestureDetector(onTap: () { if(sound) unawaited(playPreviewEffect()); setState(motion.jump); },
              onPanStart: (_) { dragging=true; toss=0; drag.reset(Offset(motion.x,motion.y),now); },
              onPanUpdate: (d) => setState(() {motion.x = (motion.x+d.delta.dx).clamp(0.0,width).toDouble(); track.reset(Offset(motion.x,motion.y),now); drag.add(Offset(motion.x,motion.y),now);}),
              onPanEnd: (_) { toss=drag.tossForce(now).dx.clamp(-18.0,18.0).toDouble(); dragging=false; },
              onPanCancel: () { dragging=false; toss=0; },
              child: Transform.flip(flipX: motion.direction < 0,
                child: photo == null ? CustomPaint(size: const Size(96,96), painter: SheepPainter(phase, motion.action,style:style)) : CustomPaint(size:const Size(96,96),painter:AvatarPainter(photo!,style,phase,motion.action)))),
          ),
        ]);
      })),
      Text(motion.action.name),
      DropdownButton<AvatarStyle>(value:style,items:AvatarStyle.values.map((s)=>DropdownMenuItem(value:s,child:Text(s.name))).toList(),onChanged:(s){if(s!=null){setState(()=>style=s);unawaited(saveAvatar());}}),
      Row(mainAxisAlignment: MainAxisAlignment.center,children:[
        IconButton(tooltip:exportLabel(['Esporta PNG','Exporter PNG','Export PNG','Exportar PNG']),onPressed:avatarReady&&!exporting?exportCharacter:null,icon:const Icon(Icons.download)),
        if(photo!=null) IconButton(tooltip:'Customize avatar',onPressed:editAvatar,icon:const Icon(Icons.tune)),
        IconButton(tooltip:'Preset characters',onPressed:avatarReady?choosePreset:null,icon:const Icon(Icons.groups)),
        IconButton(tooltip:'Import photo',onPressed:avatarReady?importPhoto:null,icon:const Icon(Icons.add_photo_alternate)),
        IconButton(tooltip:'Restore sheep',onPressed:avatarReady?(){setState(()=>photo=null);unawaited(saveAvatar());}:null,icon:const Icon(Icons.pets)),
        IconButton(tooltip:effectsLabel(Localizations.localeOf(context).languageCode),onPressed:avatarReady?toggleEffects:null,icon:Icon(sound?Icons.volume_up:Icons.volume_off)),
      ]),
      if (Platform.isAndroid&&photo==null) TextButton.icon(onPressed:avatarReady?chooseSheepScene:null,icon:const Icon(Icons.theater_comedy),label:Text(exportLabel(['Prova teatrino','Tester une scène','Test scene','Probar escena']))),
      if (Platform.isAndroid) Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        FilledButton.icon(onPressed: () => overlay('start'), icon:const Icon(Icons.pets),label:Text(exportLabel(['Mostra sullo schermo','Afficher à l’écran','Show on screen','Mostrar en pantalla']))),
        TextButton(onPressed: () => overlay('stop'), child: Text(exportLabel(['Nascondi','Masquer','Hide','Ocultar']))),
      ]),
      Row(mainAxisAlignment: MainAxisAlignment.center,children:[
        IconButton(tooltip:'Pause / Resume', onPressed:()=>setState(()=>motion.paused=!motion.paused),
          icon:Icon(motion.paused?Icons.play_arrow:Icons.pause)),
        IconButton(tooltip:'Jump',onPressed:()=>setState(motion.jump),icon:const Icon(Icons.arrow_upward)),
      ]),
      Slider(min:20,max:150,value:motion.speed,onChanged:(v)=>setState(()=>motion.speed=v)),
      SafeArea(child: Text('AIVEXUS Pet • $installedVersion')),
    ]),
  );
}
class SheepPainter extends CustomPainter {
  SheepPainter(this.phase,this.action,{this.style=AvatarStyle.chibi});
  final AvatarStyle style;
  final double phase;
  final PetAction action;
  @override
  void paint(Canvas canvas, Size size) {
    final wool=Paint()..color=(style==AvatarStyle.cartoon?const Color(0xfffff8ee):const Color(0xfff5ead5));
    final dark=Paint()..color=const Color(0xff453c48);
    final sleeping=action==PetAction.sleep;
    final state = switch(action) {
      PetAction.sleep => SpriteState.idle, PetAction.jump => SpriteState.jumping,
      PetAction.stumble => SpriteState.failed, PetAction.dance => SpriteState.waving,
      _ => SpriteState.runningRight,
    };
    final clip = clips[state]!;
    final frame = clip.frameAt(phase);
    final step=sleeping?0.0:sin(frame * 2 * pi / clip.frames)*5;
    final bounds = calculateMotionBounds(geometry:const Size(96,96),anchor:const Offset(48,96),carrier:size,padding:0);
    canvas.save();
    canvas.translate(bounds.left,bounds.top);
    canvas.scale(bounds.width/96,bounds.height/96);
    canvas.drawOval(Rect.fromLTWH(1,43+sin(phase/125)*2,19,15),wool);
    for (var i=0;i<4;i++) {
      final x=22.0+i*13;
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x,60,8,22+(i.isEven?step:-step)),const Radius.circular(4)),dark);
    }
    for(final p in const [Offset(22,48),Offset(39,36),Offset(58,38),Offset(66,51),Offset(40,56),Offset(23,58)]) {
      canvas.drawCircle(p,19,wool);
    }
    if(style==AvatarStyle.amigurumi){
      final stitch=Paint()..color=const Color(0xffb6a48a)..strokeWidth=1.3..style=PaintingStyle.stroke;
      for(var y=28.0;y<72;y+=5){for(var x=14.0;x<70;x+=6){if((Offset(x,y)-const Offset(42,49)).distance<24)canvas.drawArc(Rect.fromLTWH(x,y,5,4),0,pi,false,stitch);}}
    }
    canvas.drawOval(const Rect.fromLTWH(60,40,30,34),dark);
    canvas.drawOval(const Rect.fromLTWH(55,36,19,9),dark);
    canvas.drawOval(Rect.fromLTWH(64,40,17,sleeping?7:10),dark);
    if(sleeping) {
      canvas.drawLine(const Offset(75,53),const Offset(83,53),Paint()..color=Colors.white..strokeWidth=2);
    } else {
      canvas.drawCircle(const Offset(79,53),5,Paint()..color=Colors.white);
      canvas.drawCircle(const Offset(81,53),2,dark);
    }
    canvas.restore();
  }
  @override
  bool shouldRepaint(covariant SheepPainter oldDelegate)=>oldDelegate.phase!=phase||oldDelegate.action!=action||oldDelegate.style!=style;
}
